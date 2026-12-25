"""Exercise updates using local Git repositories and the offline safety harness."""
import os
import subprocess
import unittest

import test_safety


class UpdateTests(unittest.TestCase):
    def setUp(self):
        self.harness = test_safety.SafetyTests()
        self.harness.setUp()
        self.addCleanup(self.harness.doCleanups)
        self.tavern = self.harness.tavern
        self.origin = self.harness.root / "local-origin"
        self.start = self.tavern / "start.sh"
        self.launcher = '#!/bin/bash\nnode "server.js" "$@"\n'
        self.git("init", "--initial-branch=release")
        test_safety.put(self.start, self.launcher)
        test_safety.put(self.tavern / ".gitignore", "data/\npublic/\n")
        self.git("add", ".gitignore", "server.js", "package.json", "start.sh")
        self.git("commit", "-m", "base")
        self.base = self.git("rev-parse", "HEAD")
        self.git("tag", "v-old")
        self.git("clone", "--local", ".", str(self.origin))
        self.git("remote", "add", "origin", str(self.origin))
        test_safety.put(self.origin / "server.js", "// next release\n")
        self.git("commit", "-am", "next release", remote=True)
        self.target = self.git("rev-parse", "HEAD", remote=True)

    def git(self, *args, remote=False):
        return subprocess.check_output([
            "git", "-c", "core.hooksPath=/dev/null", "-c", "init.templateDir=",
            "-c", "user.name=Update Fixture", "-c", "user.email=test@example.invalid",
            "-c", "commit.gpgsign=false", "-c", "tag.gpgsign=false", *args],
            cwd=self.origin if remote else self.tavern, text=True,
            env=dict(os.environ, GIT_ALLOW_PROTOCOL="file"), stderr=subprocess.STDOUT).strip()

    def update(self, setup=""):
        return self.harness.run_bash("export GIT_ALLOW_PROTOCOL=file\n" + setup + "\nupdate_tavern")

    def assert_stopped(self, head):
        result = self.update()
        self.assertNotEqual(result.returncode, 0, result.stdout)
        self.assertEqual(self.git("rev-parse", "HEAD"), head)
        self.assertFalse((self.harness.home / "calls").exists())
        self.harness.assert_old_data()

    def assert_updated(self):
        result = self.update()
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertEqual(self.git("symbolic-ref", "HEAD"), "refs/heads/release")
        self.assertEqual(self.git("rev-parse", "HEAD"), self.target)
        self.assertIn("npm install", (self.harness.home / "calls").read_text())
        self.harness.assert_old_data()

    def test_fast_forward_migrates_only_old_memory_option(self):
        test_safety.put(self.start, self.launcher.replace("node ", "node --max-old-space-size=2048 "))
        self.assert_updated()
        self.assertEqual(self.start.read_text(), self.launcher)
        self.assertEqual((self.harness.home / ".st-memory-limit").read_text(), "2048\n")

    def test_detached_tag_returns_to_release(self):
        self.git("switch", "--detach", "v-old")
        self.assert_updated()

    def test_missing_local_branch_is_created_from_remote_release(self):
        self.git("branch", "-m", "main")
        self.assert_updated()
        self.assertEqual(self.git("rev-parse", "main"), self.base)

    def test_staged_and_unstaged_changes_stop_update(self):
        server = self.tavern / "server.js"
        test_safety.put(server, "// my changes\n")
        self.assert_stopped(self.base)
        self.assertEqual(server.read_text(), "// my changes\n")
        self.git("add", "server.js")
        self.assert_stopped(self.base)
        self.assertEqual(self.git("show", ":server.js"), "// my changes")

    def test_custom_start_script_is_preserved(self):
        custom = self.launcher.replace("node ", "node --max-old-space-size=3072 ")
        custom += "# my customization\n"
        test_safety.put(self.start, custom)
        self.assert_stopped(self.base)
        self.assertEqual(self.start.read_text(), custom)
        self.assertFalse((self.harness.home / ".st-memory-limit").exists())

    def test_local_commits_are_preserved_even_when_starting_from_a_tag(self):
        test_safety.put(self.tavern / "server.js", "// local commit\n")
        self.git("commit", "-am", "personal changes")
        local = self.git("rev-parse", "HEAD")
        self.assert_stopped(local)
        self.git("switch", "--detach", "v-old")
        self.assert_stopped(self.base)
        self.assertEqual(self.git("rev-parse", "release"), local)

    def test_ignored_data_cannot_be_overwritten_by_new_tracked_files(self):
        test_safety.put(self.origin / "data/old.txt", "upstream")
        self.git("add", "-f", "data/old.txt", remote=True)
        self.git("commit", "-m", "conflicting path", remote=True)
        self.assert_stopped(self.base)

    def test_missing_remote_branch_cannot_use_stale_tracking_ref(self):
        self.git("fetch", "origin")
        self.git("branch", "-m", "other", remote=True)
        self.assert_stopped(self.base)

    def test_failed_dependency_repair_returns_failure(self):
        result = self.update("install_st_deps() { return 1; }")
        self.assertNotEqual(result.returncode, 0)
        self.assertEqual(self.git("rev-parse", "HEAD"), self.target)
        self.assertNotIn("更新完成", result.stdout)


if __name__ == "__main__":
    unittest.main(verbosity=2)
