"""Verify real npm engine enforcement offline, without installing packages."""
import json
import os
from pathlib import Path
import re
import shlex
import shutil
import subprocess
import tempfile
import unittest


class EngineTests(unittest.TestCase):
    def setUp(self):
        node = shutil.which('node')
        self.assertIsNotNone(node)
        if os.name == 'nt':
            cli = Path(node).parent / 'node_modules/npm/bin/npm-cli.js'
            self.command = [node, str(cli)]
        else:
            npm = shutil.which('npm')
            self.assertIsNotNone(npm)
            self.command = [npm]
        temporary = tempfile.TemporaryDirectory(prefix='st-engine-test-')
        self.addCleanup(temporary.cleanup)
        self.root = Path(temporary.name)
        self.version = subprocess.check_output([node, '-p', 'process.versions.node'], text=True).strip()

    def install(self, package, force=False):
        project = Path(__file__).resolve().parent.parent
        # Use the actual installer flags, including --engine-strict and --no-save.
        source = (project / 'Install.sh').read_text(encoding='utf-8').replace('\\\n', ' ')
        args = shlex.split(re.search(r'NODE_ENV=production npm (install [^;]+); then', source).group(1))
        self.assertIn('--engine-strict', args)
        package_path = self.root / 'package.json'
        content = json.dumps(dict(name='sillytavern', version='1.0.0', **package))
        package_path.write_text(content, encoding='utf-8')
        env = dict(os.environ, NODE_ENV='production', NPM_CONFIG_FORCE=str(force).lower(),
                   NPM_CONFIG_USERCONFIG=str(self.root / 'user.npmrc'),
                   NPM_CONFIG_GLOBALCONFIG=str(self.root / 'global.npmrc'),
                   NPM_CONFIG_CACHE=str(self.root / 'cache'))
        result = subprocess.run(self.command + args + ['--offline', '--ignore-scripts'],
                                cwd=self.root, env=env, capture_output=True, text=True, timeout=20)
        self.assertEqual(package_path.read_text(encoding='utf-8'), content)
        return result

    def test_npm_engine_strict(self):
        for engine, expected in [('>=1', True), ('>=999', False)]:
            with self.subTest(engine=engine):
                result = self.install({'engines': {'node': engine}})
                self.assertEqual(result.returncode == 0, expected, result.stderr)
                if not expected:
                    self.assertIn('EBADENGINE', result.stderr)

    def test_engine_range_boundaries_and_force_override(self):
        for engine, expected in [(f'>={self.version} || >=999', True), (f'>{self.version}', False)]:
            with self.subTest(engine=engine):
                result = self.install({'engines': {'node': engine}}, force=True)
                self.assertEqual(result.returncode == 0, expected, result.stderr)
                if not expected:
                    self.assertIn('EBADENGINE', result.stderr)

    def test_no_engine_field_preserves_existing_lockfile(self):
        lockfile = self.root / 'package-lock.json'
        original = '{"name":"sillytavern","lockfileVersion":3,"packages":{}}\n'
        lockfile.write_bytes(original.encode())
        result = self.install({})
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(lockfile.read_bytes(), original.encode())

    def test_incompatible_local_dependency_is_rejected(self):
        dep = self.root / 'vendor'
        dep.mkdir()
        (dep / 'package.json').write_text(json.dumps({
            'name': 'offline-dependency', 'version': '1.0.0', 'engines': {'node': '>=999'}
        }), encoding='utf-8')
        result = self.install({'dependencies': {'offline-dependency': 'file:vendor'}})
        self.assertNotEqual(result.returncode, 0, result.stderr)
        self.assertIn('EBADENGINE', result.stderr)


if __name__ == '__main__':
    unittest.main(verbosity=2)
