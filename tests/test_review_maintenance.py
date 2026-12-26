"""Review fixes exercised with Linux locks, local Git, and real offline npm."""
import fcntl
import json
import os
from pathlib import Path
import shlex
import shutil
import stat
import subprocess
import unittest
import zipfile

import test_safety


class MaintenanceReviewTests(unittest.TestCase):
    def setUp(self):
        self.harness = test_safety.SafetyTests()
        self.harness.setUp()
        self.addCleanup(self.harness.doCleanups)
        self.home = self.harness.home
        self.tavern = self.harness.tavern

    def git(self, *args):
        return subprocess.check_output([
            'git', '-c', 'core.hooksPath=/dev/null', '-c', 'commit.gpgsign=false',
            '-c', 'user.name=Review Fixture', '-c', 'user.email=review@example.invalid',
            *args], cwd=self.tavern, text=True, stderr=subprocess.STDOUT).strip()

    def versions(self, requirement):
        self.git('-c', 'init.templateDir=', 'init', '--initial-branch=release')
        test_safety.put(self.tavern / '.gitignore', 'data/\npublic/\nnode_modules/\n')
        self.git('add', 'package.json', 'server.js', '.gitignore')
        self.git('commit', '-m', 'original')
        original = self.git('rev-parse', 'HEAD')
        test_safety.put(self.tavern / 'package.json', json.dumps({
            'name': 'sillytavern', 'version': '1.0.0', 'engines': {'node': requirement}}))
        self.git('add', 'package.json')
        self.git('commit', '-m', 'target')
        target = self.git('rev-parse', 'HEAD')
        self.git('tag', 'v-target')
        self.git('reset', '--hard', original)
        test_safety.put(self.tavern / 'node_modules/working-dependency/index.js', 'preserve')
        return original, target

    def npm_override(self):
        if test_safety.NODE.endswith('.exe'):
            cli = Path(test_safety.NODE).parent / 'node_modules/npm/bin/npm-cli.js'
            cli_arg = subprocess.check_output(['wslpath', '-w', str(cli)], text=True).strip()
        else:
            cli_arg = str(Path(shutil.which('npm')).resolve())
        return 'review_npm_cli=' + shlex.quote(cli_arg) + r'''
npm() {
    node -e 'const cli=process.argv[1]; process.argv=[process.argv[0],cli,...process.argv.slice(2)]; require(cli)' \
        -- "$review_npm_cli" "$@" --offline --ignore-scripts \
        --package-lock=false --cache "$TEST_HOME/.npm"
}
git() {
    [[ "$1" != fetch ]] || return 0
    command git -c core.hooksPath=/dev/null -c commit.gpgsign=false "$@"
}
'''

    def test_restore_rejects_running_session_and_preserves_open_file(self):
        self.harness.data_archive()
        with (self.home / '.st_run.flock').open('a') as lock, \
                (self.tavern / 'data/old.txt').open('a+') as writer:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
            result = self.harness.run_bash('import_tavern_data', '1\ny')
            self.assertNotEqual(result.returncode, 0)
            self.assertNotIn('恢复成功', result.stdout)
            self.assertFalse(list(self.home.glob('.st_restore.*')))
            self.assertEqual(os.fstat(writer.fileno()).st_nlink, 1)
            writer.write(' still saved')
            writer.flush()
        self.assertEqual((self.tavern / 'data/old.txt').read_text(), 'old data still saved')

    def test_full_restore_and_other_maintenance_reject_running_session(self):
        self.harness.full_archive()
        test_safety.put(self.tavern / 'node_modules/example/index.js', 'keep')
        for body, stdin in [('import_tavern_full', '1\ny'), ('update_tavern', ''),
                            ('export_tavern_data', ''), ('export_tavern_full', ''),
                            ('fix_dependencies', ''), ('switch_tavern_version', ''),
                            ('uninstall_all', 'y')]:
            with self.subTest(operation=body), (self.home / '.st_run.flock').open('a') as lock:
                fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
                result = self.harness.run_bash(body, stdin)
                self.assertNotEqual(result.returncode, 0, result.stdout)
                self.assertEqual((self.tavern / 'node_modules/example/index.js').read_text(), 'keep')
                self.assertFalse((self.home / 'calls').exists())
                self.assertFalse(list(self.home.glob('.st_restore.*')))
                self.assertFalse(list(self.home.glob('.st_source.*')))
                self.assertEqual([p.name for p in self.harness.backup.iterdir()], ['SillyTavern_test.zip'])

    def test_restore_holds_lock_before_extraction_and_releases_afterwards(self):
        self.harness.data_archive()
        self.harness.full_archive()
        for kind in ('data', 'full'):
            with self.subTest(kind=kind):
                result = self.harness.run_bash(r'''
unzip() {
    if [[ "$1" == -o ]] && flock -n "$TEST_HOME/.st_run.flock" true; then
        return 1
    fi
    command unzip "$@"
}
''' + f'import_tavern_{kind}', '1\ny')
                self.assertIn('恢复成功', result.stdout, result.stderr)
                self.assertFalse(list(self.home.glob('.st_restore.*')))
                with (self.home / '.st_run.flock').open('a') as lock:
                    fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)

    def test_legacy_restore_lock_leaves_no_extracted_copy(self):
        self.harness.full_archive()
        existing = self.home / '.st_restore.lock'
        existing.mkdir()
        result = self.harness.run_bash('import_tavern_full', '1\ny')
        self.assertNotEqual(result.returncode, 0)
        self.assertEqual(list(self.home.glob('.st_restore.*')), [existing])
        self.harness.assert_old_data()

    def assert_no_restore_residue(self):
        for pattern in ('.st_source.*', '.st_restore.*', '.st_rollback.*'):
            self.assertFalse(list(self.home.glob(pattern)))
        with (self.home / '.st_run.flock').open('a') as lock:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)

    def test_only_selected_directory_is_replaced_and_backup_label_is_literal(self):
        # The filename includes Info-ZIP wildcard syntax, an ANSI escape, and echo -e escapes.
        name = 'SillyTavern-Data_[1]\\c\x1b[2J\nline.zip'
        test_safety.archive(self.harness.backup / name, {'data/new.txt': 'restored'})
        result = self.harness.run_bash('import_tavern_data', '9' * 50 + '\n1\ny')
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn('序号无效', result.stdout)
        self.assertIn('[1]\\c?[2J?line.zip', result.stdout)
        self.assertNotIn('\x1b[2J', result.stdout)
        self.assertEqual((self.tavern / 'data/new.txt').read_text(), 'restored')
        self.assertEqual((self.tavern / 'public/old.txt').read_text(), 'old public')
        self.assert_no_restore_residue()

    def test_backup_swapped_after_selection_cannot_change_approved_contents(self):
        self.harness.data_archive()
        test_safety.archive(self.home / 'replacement.zip', {'data/new.txt': 'replacement'})
        result = self.harness.run_bash(r'''
unzip() {
    if [[ "$1" == -t ]]; then
        cp "$TEST_HOME/replacement.zip" "$TEST_ROOT/backup/SillyTavern-Data_test.zip" || return 1
    fi
    command unzip "$@"
}
import_tavern_data
''', '1\ny')
        self.assertEqual(result.returncode, 0, result.stdout)
        self.assertEqual((self.harness.backup / 'SillyTavern-Data_test.zip').read_bytes(),
                         (self.home / 'replacement.zip').read_bytes())
        self.assertEqual((self.tavern / 'data/new.txt').read_text(), 'new data')
        self.assertEqual((self.tavern / 'public/new.txt').read_text(), 'new public')
        self.assert_no_restore_residue()

    def test_ambiguous_paths_and_special_files_rejected_before_extraction(self):
        archive = self.harness.backup / 'SillyTavern-Data_test.zip'
        for problem in ('duplicate', 'data/./item', 'data//item', 'data/../other', 'pipe', 'link'):
            with self.subTest(problem=problem):
                with zipfile.ZipFile(archive, 'w') as z:
                    z.writestr('data/item', 'one')
                    if problem == 'duplicate':
                        with self.assertWarns(UserWarning):
                            z.writestr('data/item', 'two')
                    elif problem in ('pipe', 'link'):
                        entry = zipfile.ZipInfo('data/special')
                        entry.create_system = 3
                        mode = stat.S_IFIFO if problem == 'pipe' else stat.S_IFLNK
                        entry.external_attr = (mode | 0o600) << 16
                        z.writestr(entry, 'target')
                    else:
                        z.writestr(problem, 'two')
                result = self.harness.run_bash(r'''
unzip() {
    if [[ "$1" == -o ]]; then touch "$TEST_HOME/extracted"; fi
    command unzip "$@"
}
import_tavern_data
''', '1\ny')
                self.assertNotEqual(result.returncode, 0, result.stdout)
                self.assertFalse((self.home / 'extracted').exists())
                self.harness.assert_old_data()
                self.assert_no_restore_residue()

    def test_restore_rejects_insufficient_space_before_unpacking(self):
        self.harness.data_archive()
        result = self.harness.run_bash(r'''
df() { printf 'Filesystem 1024-blocks Used Available Capacity Mounted\nmock 10 10 0 100%% /\n'; }
import_tavern_data
''', '1\ny')
        self.assertNotEqual(result.returncode, 0)
        self.assertIn('剩余空间', result.stdout)
        self.assertNotIn('正在校验并解压', result.stdout)
        self.harness.assert_old_data()
        self.assert_no_restore_residue()

    def test_interrupted_extraction_cleans_staging_and_releases_lock(self):
        self.harness.data_archive()
        for signal, status in [('INT', 130), ('TERM', 143), ('HUP', 129)]:
            with self.subTest(signal=signal):
                result = self.harness.run_bash(r'''
unzip() {
    if [[ "$1" == -o ]]; then kill -SIGNAL "$BASHPID"; return 1; fi
    command unzip "$@"
}
import_tavern_data
'''.replace('SIGNAL', signal), '1\ny')
                self.assertEqual(result.returncode, status, result.stderr)
                self.harness.assert_old_data()
                self.assert_no_restore_residue()

    def test_cancel_eof_and_back_leave_no_artifacts(self):
        self.harness.data_archive()
        for stdin in ('0\n', '', '1\n', '1\nn'):
            with self.subTest(stdin=stdin):
                result = self.harness.run_bash('import_tavern_data', stdin)
                self.assertEqual(result.returncode, 0, result.stdout)
                self.assertNotIn('恢复成功', result.stdout)
                self.harness.assert_old_data()
                self.assert_no_restore_residue()

    def test_full_restore_rejects_incompatible_node_before_replacement(self):
        test_safety.archive(self.harness.backup / 'SillyTavern_test.zip', {
            'SillyTavern/server.js': '// target\n',
            'SillyTavern/package.json': '{"name":"sillytavern","engines":{"node":">=999"}}',
            'SillyTavern/data/target.txt': 'test'
        })
        result = self.harness.run_bash('import_tavern_full', '1\ny')
        self.assertNotEqual(result.returncode, 0, result.stdout)
        self.assertIn('不满足目标版本要求 >=999', result.stderr)
        self.assertEqual((self.tavern / 'server.js').read_text(), '// original server\n')
        self.harness.assert_old_data()
        self.assert_no_restore_residue()

    def test_restore_rejects_regular_files_and_symlinks_at_destination(self):
        self.harness.full_archive()
        self.harness.data_archive()
        for kind, target in [('data', self.tavern / 'public'), ('data', self.tavern / 'data'),
                             ('full', self.tavern)]:
            original = target.rename(self.home / ('saved-' + target.name))
            for replacement in (None, original, self.home / 'missing'):
                with self.subTest(target=target, replacement=replacement):
                    if replacement is None:
                        test_safety.put(target, 'unrelated file')
                    else:
                        target.symlink_to(replacement, target_is_directory=True)
                    result = self.harness.run_bash(f'import_tavern_{kind}', '1\ny')
                    self.assertNotEqual(result.returncode, 0, result.stdout)
                    self.assertFalse(list(self.home.glob('.st_restore.*')))
                    if replacement is None:
                        self.assertEqual(target.read_text(), 'unrelated file')
                    else:
                        self.assertEqual(target.readlink(), replacement)
                    target.unlink()
            original.rename(target)
            self.harness.assert_old_data()

    def test_export_rejects_links_before_running_zip(self):
        external = self.home / 'outside'
        test_safety.put(external / 'private.txt', 'keep private')
        (self.tavern / 'data/linked').symlink_to(external, target_is_directory=True)
        self.assert_export_rejected_before_zip()

    def test_export_rejects_fifo_before_running_zip(self):
        os.mkfifo(self.tavern / 'public/pipe')
        self.assert_export_rejected_before_zip()

    def assert_export_rejected_before_zip(self):
        for kind in ('data', 'full'):
            with self.subTest(kind=kind):
                result = self.harness.run_bash(
                    'zip() { touch "$TEST_HOME/zip-called"; return 1; }; export_tavern_' + kind)
                self.assertNotEqual(result.returncode, 0)
                self.assertFalse((self.home / 'zip-called').exists())
                self.assertFalse(list(self.harness.backup.iterdir()))

    def test_shared_backup_directory_symlink_is_not_followed(self):
        self.harness.data_archive()
        self.harness.full_archive()
        real = self.harness.backup.rename(self.home / 'outside')
        self.harness.backup.symlink_to(real, target_is_directory=True)
        initial = {file.name: file.read_bytes() for file in real.iterdir()}
        for action in ('export_tavern_data', 'export_tavern_full', 'import_tavern_data', 'import_tavern_full'):
            with self.subTest(action=action):
                result = self.harness.run_bash(action, '1\ny')
                self.assertNotEqual(result.returncode, 0, result.stdout)
                self.assertEqual(initial, {file.name: file.read_bytes() for file in real.iterdir()})
                self.harness.assert_old_data()

    def test_storage_permission_denial_then_retry_and_reuse(self):
        (self.home / 'storage/shared').rmdir()
        source = test_safety.FUNCTIONS.replace('check_storage_permission() {', 'review_storage_access() {')
        result = self.harness.run_bash(r'''
termux-setup-storage() {
    echo request >> "$TEST_HOME/requests"
    if [[ "$grant" == yes ]]; then mkdir "$TEST_HOME/storage/shared"; fi
}
grant=no
review_storage_access && exit 10
grant=yes
review_storage_access || exit 11
review_storage_access
''', source=source)
        self.assertEqual(result.returncode, 0, result.stdout)
        self.assertIn('超时或被拒绝', result.stdout)
        self.assertEqual((self.home / 'requests').read_text().splitlines(), ['request', 'request'])

    def test_export_checks_shared_copy_before_publication(self):
        result = self.harness.run_bash(r'''
cp() { printf 'truncated' > "${@: -1}"; }
export_tavern_data
''')
        self.assertNotEqual(result.returncode, 0, result.stdout)
        self.assertNotIn('导出完成', result.stdout)
        self.assertFalse(list(self.harness.backup.iterdir()))
        with zipfile.ZipFile(next(self.home.glob('.st_backup.*/*.zip'))) as archive:
            self.assertIsNone(archive.testzip())
            self.assertEqual(archive.read('data/old.txt'), b'old data')

    def test_export_will_not_overwrite_a_concurrent_file_with_the_same_name(self):
        result = self.harness.run_bash(r'''
mv() {
    printf 'another backup' > "${@: -1}"
    safe_mv "$@"
}
export_tavern_data
''')
        self.assertNotEqual(result.returncode, 0, result.stdout)
        self.assertNotIn('导出完成', result.stdout)
        self.assertEqual([p.read_text() for p in self.harness.backup.iterdir()], ['another backup'])
        with zipfile.ZipFile(next(self.home.glob('.st_backup.*/*.zip'))) as archive:
            self.assertIsNone(archive.testzip())

    def test_maintenance_lock_released_before_pause(self):
        self.harness.data_archive()
        for operation, stdin in [('import_tavern_data', '1\ny'), ('export_tavern_full', ''),
                                 ('fix_dependencies', '')]:
            with self.subTest(operation=operation):
                result = self.harness.run_bash(r'''
press_any_key() { flock -n "$TEST_HOME/.st_run.flock" true && echo unlocked; }
''' + operation, stdin)
                self.assertEqual(result.returncode, 0, result.stdout)
                self.assertIn('unlocked', result.stdout)

    def test_full_export_skips_dependency_links(self):
        binaries = self.tavern / 'node_modules/.bin'
        binaries.mkdir(parents=True)
        (binaries / 'example').symlink_to(self.tavern / 'server.js')
        result = self.harness.run_bash('export_tavern_full')
        self.assertEqual(result.returncode, 0, result.stdout)
        with zipfile.ZipFile(next(self.harness.backup.glob('*.zip'))) as backup:
            self.assertIn('SillyTavern/server.js', backup.namelist())
            self.assertNotIn('SillyTavern/node_modules/.bin/example', backup.namelist())

    def test_full_export_rejects_incomplete_or_unrelated_installations(self):
        (self.tavern / 'server.js').unlink()
        for problem in ('missing server', 'wrong package'):
            with self.subTest(problem=problem):
                if problem == 'wrong package':
                    test_safety.put(self.tavern / 'server.js', 'code')
                    test_safety.put(self.tavern / 'package.json', '{"name":"other"}')
                result = self.harness.run_bash('export_tavern_full')
                self.assertNotEqual(result.returncode, 0)
                self.assertFalse(list(self.harness.backup.glob('*.zip')))

    def test_maintenance_lock_is_released_after_failure(self):
        result = self.harness.run_bash('pkg() { return 1; }; fix_dependencies')
        self.assertNotEqual(result.returncode, 0)
        with (self.home / '.st_run.flock').open('a') as lock:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)

    def test_dependency_repair_protects_local_npm_and_mirror_configuration(self):
        prefix = self.harness.root / 'prefix'
        selected = prefix / 'etc/termux/chosen_mirrors'
        test_safety.put(selected, 'custom mirror')
        test_safety.put(prefix / 'etc/termux/mirrors/europe/packages.termux.dev', 'mirror')
        test_safety.put(self.home / '.npmrc', 'prefix=/custom\n')
        result = self.harness.run_bash('fix_dependencies')
        self.assertEqual(result.returncode, 0, result.stdout)
        calls = (self.home / 'calls').read_text()
        self.assertNotIn('npm config set', calls)
        self.assertIn('--force-confold', calls)
        self.assertEqual(selected.read_text(), 'custom mirror')
        self.assertEqual((self.home / '.npmrc').read_text(), 'prefix=/custom\n')

    def test_dependency_repair_rejects_symlinked_project_or_modules_before_pkg(self):
        external = self.home / 'outside'
        test_safety.put(external / 'private', 'preserve')
        for target in (self.tavern / 'node_modules', self.tavern):
            with self.subTest(target=target):
                if target == self.tavern:
                    target.rename(self.home / 'saved')
                target.symlink_to(external, target_is_directory=True)
                result = self.harness.run_bash('fix_dependencies')
                self.assertNotEqual(result.returncode, 0)
                self.assertFalse((self.home / 'calls').exists())
                self.assertEqual((external / 'private').read_text(), 'preserve')
                target.unlink()

    def test_incompatible_tag_preserves_head_and_dependencies_with_real_semver(self):
        original, _ = self.versions('>=999')
        result = self.harness.run_bash(self.npm_override() + '\nswitch_tavern_version',
                                       '1\ny', timeout=30)
        self.assertNotEqual(result.returncode, 0, result.stderr)
        self.assertIn('不满足目标版本要求 >=999', result.stderr)
        self.assertEqual(self.git('rev-parse', 'HEAD'), original)
        self.assertEqual((self.tavern / 'node_modules/working-dependency/index.js').read_text(), 'preserve')
        self.assertNotIn('EBADENGINE', result.stderr)

    def test_switch_preserves_custom_changes(self):
        original, _ = self.versions('>=1')
        test_safety.put(self.tavern / 'server.js', '// custom changes\n')
        result = self.harness.run_bash(self.npm_override() + '\nswitch_tavern_version', 'y1\ny')
        self.assertNotEqual(result.returncode, 0)
        self.assertIn('未提交', result.stdout)
        self.assertEqual(self.git('rev-parse', 'HEAD'), original)
        self.assertEqual((self.tavern / 'server.js').read_text(), '// custom changes\n')

    def test_switch_protects_ignored_files_even_when_the_target_tracks_them(self):
        original, target = self.versions('>=1')
        self.git('switch', '--detach', target)
        self.git('add', '-f', 'data/old.txt')
        self.git('commit', '-m', 'tracked file in target')
        self.git('tag', '-f', 'v-target')
        self.git('switch', 'release')
        test_safety.put(self.tavern / 'data/old.txt', 'my private data')
        result = self.harness.run_bash(self.npm_override() + r'''
check_version_compatibility() { return 0; }
switch_tavern_version
''', '1\ny')
        self.assertNotEqual(result.returncode, 0, result.stdout)
        self.assertIn('版本切换失败', result.stdout)
        self.assertEqual(self.git('rev-parse', 'HEAD'), original)
        self.assertEqual((self.tavern / 'data/old.txt').read_text(), 'my private data')

    def test_compatible_tag_can_switch_and_install_with_real_offline_npm(self):
        _, target = self.versions('>=1')
        shutil.rmtree(self.tavern / 'node_modules')
        result = self.harness.run_bash(self.npm_override() + '\nswitch_tavern_version',
                                       '1\ny', timeout=30)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(self.git('rev-parse', 'HEAD'), target)
        self.assertIn('版本切换完成', result.stdout)

    def test_failed_dependency_install_returns_failure(self):
        self.versions('>=1')
        result = self.harness.run_bash(self.npm_override() + r'''
check_version_compatibility() { return 0; }
npm() { return 1; }
switch_tavern_version
''', '1\ny')
        self.assertNotEqual(result.returncode, 0)
        self.assertNotIn('版本切换完成', result.stdout)


if __name__ == '__main__':
    unittest.main(verbosity=2)
