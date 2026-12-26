"""Installer regressions; run with python3 tests/test_review_install.py (Linux/WSL).

All installs run against test_safety's private HOME with package/network stubs.
"""
import fcntl
import os
import re
import shutil
import subprocess
import unittest

import test_safety

MIN_MENU_VERSION = int(re.search(r"(?m)^MIN_MENU_VERSION=(\d+)$", test_safety.INSTALL).group(1))
OLD_MENU_VERSION = MIN_MENU_VERSION - 1

EXISTING_REPOSITORY = r'''
git() {
    [[ "$1" == '-C' && "$3" == 'rev-parse' ]]
}
'''


class InstallerReviewTests(unittest.TestCase):
    def setUp(self):
        self.harness = test_safety.SafetyTests()
        self.harness.setUp()
        self.addCleanup(self.harness.doCleanups)
        self.home = self.harness.home
        (self.harness.tavern / ".git").mkdir()
        test_safety.put(self.home / "Menu.sh", rf'''MENU_VERSION={test_safety.MENU_VERSION}
flock -n "$TEST_HOME/.st_run.flock" true || exit 9
printf 'entered\n' > "$TEST_HOME/menu-entered"
''')

    def install(self, extra_setup="", stdin="x"):
        return self.harness.run_bash(EXISTING_REPOSITORY + extra_setup, stdin,
                                     source=test_safety.INSTALL, installer=True)

    def assert_stopped_before_dependencies(self, result):
        self.assertNotEqual(result.returncode, 0, result.stdout)
        calls = (self.home / "calls").read_text()
        self.assertNotIn("npm install", calls)
        self.assertNotIn("安装完成！", result.stdout)
        self.harness.assert_old_data()

    def test_missing_server_preserves_existing_repository_and_data(self):
        (self.harness.tavern / "server.js").unlink()
        result = self.install()
        self.assert_stopped_before_dependencies(result)
        self.assertIn("本体校验失败", result.stdout)
        self.assertTrue((self.harness.tavern / ".git").is_dir())
        self.assertFalse((self.home / ".bashrc").exists())

    def test_unrelated_or_malformed_package_is_not_installed(self):
        for package in ('{"name":"unrelated-repo"}', '{"name":"sillytavern"'):
            with self.subTest(package=package):
                test_safety.put(self.harness.tavern / "package.json", package)
                result = self.install()
                self.assert_stopped_before_dependencies(result)
                self.assertIn("本体校验失败", result.stdout)
                self.assertEqual((self.harness.tavern / "package.json").read_text(), package)

    def test_commented_autostart_is_enabled_and_repeat_install_is_idempotent(self):
        # The harness replaces HOME references with TEST_HOME before execution.
        profile = self.home / ".bashrc"
        test_safety.put(profile, "# bash $TEST_HOME/Menu.sh\n")
        first = self.install()
        self.assertEqual(first.returncode, 0, first.stderr)
        self.assertIn("安装完成！", first.stdout)
        self.assertIn("npm install", (self.home / "calls").read_text())
        self.assertEqual(profile.read_text().splitlines().count("bash $TEST_HOME/Menu.sh"), 1)

        second = self.install()
        self.assertEqual(second.returncode, 0, second.stderr)
        self.assertEqual(profile.read_text().splitlines().count("bash $TEST_HOME/Menu.sh"), 1)
        (self.home / "menu-entered").unlink()
        sourced = self.harness.run_bash('source "$TEST_HOME/.bashrc"')
        self.assertEqual(sourced.returncode, 0, sourced.stderr)
        self.assertTrue((self.home / "menu-entered").is_file())

    def test_profile_touch_failure_stops_before_module_install(self):
        result = self.install("\ntouch() { return 1; }\n")
        self.assert_stopped_before_dependencies(result)
        self.assertIn("无法创建或访问启动配置文件", result.stdout)
        self.assertNotIn("已配置菜单自启动", result.stdout)

    def test_reinstall_upgrades_old_menu_before_launch(self):
        test_safety.put(self.home / "Menu.sh", f"MENU_VERSION={OLD_MENU_VERSION}\nexit 10\n")
        result = self.install(test_safety.MENU_DOWNLOAD)
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertIn(f"MENU_VERSION={test_safety.MENU_VERSION}", (self.home / "Menu.sh").read_text())
        self.harness.assert_old_data()

    def test_stale_download_does_not_replace_or_run_previous_menu(self):
        original = f'MENU_VERSION={OLD_MENU_VERSION}\ntouch "$TEST_HOME/old-menu-ran"\n'
        test_safety.put(self.home / "Menu.sh", original)
        result = self.install(f"TEST_MENU_VERSION={OLD_MENU_VERSION}\n" + test_safety.MENU_DOWNLOAD)
        self.assert_stopped_before_dependencies(result)
        self.assertEqual((self.home / "Menu.sh").read_text(), original)
        self.assertFalse((self.home / "old-menu-ran").exists())
        self.assertFalse(list(self.home.glob("*.download.*")))
        self.assertFalse(list(self.home.glob("*.install.*")))
        self.assertFalse(list(self.home.glob("*.bak.*")))

    def test_reinstall_keeps_a_newer_menu(self):
        newer = f'MENU_VERSION={int(test_safety.MENU_VERSION) + 1}\nexit 0\n'
        test_safety.put(self.home / "Menu.sh", newer)
        result = self.install()
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertEqual((self.home / "Menu.sh").read_text(), newer)

    def test_reinstall_blocked_while_tavern_is_running(self):
        with (self.home / ".st_run.flock").open("a") as lock:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
            result = self.install()
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("运行锁", result.stdout)
        self.assertFalse((self.home / "calls").exists())
        self.assertFalse((self.home / ".bashrc").exists())
        self.harness.assert_old_data()

    def test_profile_append_failure_is_reported(self):
        result = self.install(r'''
touch() { command touch "$@" || return; append_failure=1; }
printf() {
    [[ "${append_failure:-0}" == 1 ]] && return 1
    builtin printf "$@"
}
''')
        self.assert_stopped_before_dependencies(result)
        self.assertIn("写入菜单自启动失败", result.stdout)
        self.assertNotIn("已配置菜单自启动", result.stdout)

    def test_interrupted_or_invalid_clone_leaves_no_incomplete_install(self):
        shutil.rmtree(self.harness.tavern)
        for action in ("return 128", "return 0", 'kill -TERM "$BASHPID"'):
            with self.subTest(action=action):
                result = self.install(r'''
git() {
    local target="${@: -1}"
    mkdir -p "$target/.git"
    echo incomplete > "$target/server.js"
    ''' + action + '\n}\n')
                self.assertNotEqual(result.returncode, 0, result.stdout)
                self.assertFalse(self.harness.tavern.exists())
                self.assertFalse(list(self.home.glob(".st_clone.*")))
                self.assertNotIn("npm install", (self.home / "calls").read_text())

    def test_new_destination_during_clone_is_never_overwritten(self):
        shutil.rmtree(self.harness.tavern)
        result = self.install(r'''
git() {
    local target="${@: -1}"
    mkdir -p "$target/.git" "$TEST_HOME/SillyTavern"
    echo '{"name":"sillytavern"}' > "$target/package.json"
    echo '// server' > "$target/server.js"
    echo personal > "$TEST_HOME/SillyTavern/important"
}
''')
        self.assertNotEqual(result.returncode, 0, result.stdout)
        self.assertEqual((self.harness.tavern / "important").read_text(), "personal\n")
        self.assertFalse((self.harness.tavern / "server.js").exists())
        self.assertFalse(list(self.home.glob(".st_clone.*")))

    def test_reinstall_detects_older_service_without_a_lock(self):
        test_safety.put(self.harness.tavern / "start.sh", "read -r line\n")
        with subprocess.Popen(["bash", "start.sh"], cwd=self.harness.tavern,
                              stdin=subprocess.PIPE) as service:
            result = self.install()
            self.assertIsNone(service.poll())
            self.assertIn(f"PID {service.pid}", result.stdout)
            self.assertNotEqual(result.returncode, 0)
            self.assertFalse((self.home / "calls").exists())
            self.harness.assert_old_data()

    def test_refuse_symlinks_in_profiles_menu_and_dependencies(self):
        target = self.home / "personal"
        test_safety.put(target, "keep\n")
        for name in (".bashrc", "Menu.sh", "SillyTavern/node_modules", "SillyTavern/package-lock.json"):
            with self.subTest(name=name):
                path = self.home / name
                original = path.read_bytes() if path.is_file() else None
                path.unlink(missing_ok=True)
                path.symlink_to(target)
                try:
                    result = self.install()
                    self.assert_stopped_before_dependencies(result)
                    self.assertTrue(path.is_symlink())
                    self.assertEqual(target.read_text(), "keep\n")
                    self.assertFalse(list(self.home.glob(".bashrc.st.*")))
                finally:
                    path.unlink()
                    if original is not None:
                        test_safety.put(path, original)

    def test_unchanged_personal_menu_is_never_executed(self):
        original = 'touch "$TEST_HOME/personal-menu-ran"\n'
        test_safety.put(self.home / "Menu.sh", original)
        result = self.install(test_safety.MENU_DOWNLOAD)
        self.assert_stopped_before_dependencies(result)
        self.assertEqual((self.home / "Menu.sh").read_text(), original)
        self.assertFalse((self.home / "personal-menu-ran").exists())

    def test_repair_unknown_broken_menu_keeps_an_exact_copy(self):
        original = b'# personal notes\nif broken\n'
        test_safety.put(self.home / "Menu.sh", original)
        result = self.install(test_safety.MENU_DOWNLOAD)
        self.assertEqual(result.returncode, 0, result.stderr)
        backups = list(self.home.glob("Menu.sh.bak.*"))
        self.assertEqual(len(backups), 1)
        self.assertEqual(backups[0].read_bytes(), original)
        self.assertIn(str(backups[0]), result.stdout)
        self.assertFalse(list(self.home.glob("*.install.*")))

    def test_failed_backup_keeps_the_original_and_aborts_repair(self):
        original = "if broken\n"
        test_safety.put(self.home / "Menu.sh", original)
        result = self.install(test_safety.MENU_DOWNLOAD + "cp() { return 1; }\n")
        self.assert_stopped_before_dependencies(result)
        self.assertEqual((self.home / "Menu.sh").read_text(), original)
        self.assertFalse(list(self.home.glob("*.bak.*")))
        self.assertFalse(list(self.home.glob("*.install.*")))

    def test_interrupted_download_cleans_staging_and_preserves_old_menu(self):
        original = f"MENU_VERSION={OLD_MENU_VERSION}\nexit 9\n"
        test_safety.put(self.home / "Menu.sh", original)
        result = self.install(r'''
curl() {
    while (( $# )); do
        if [[ "$1" == -o ]]; then echo partial > "$2"; kill -TERM "$BASHPID"; fi
        shift
    done
}
''')
        self.assert_stopped_before_dependencies(result)
        self.assertEqual((self.home / "Menu.sh").read_text(), original)
        self.assertFalse(list(self.home.glob("*.install.*")))
        self.assertFalse(list(self.home.rglob("*.download.*")))

    def test_font_repair_preserves_previous_file_and_reinstall_reuses_repair(self):
        font = self.home / ".termux/font.ttf"
        valid = font.read_bytes()
        test_safety.put(self.home / "font-reference", valid)
        test_safety.put(font, b"unrecognized font")
        result = self.install(r'''
curl() {
    while (( $# )); do
        if [[ "$1" == -o ]]; then cp "$TEST_HOME/font-reference" "$2"; return; fi
        shift
    done
    return 1
}
termux-reload-settings() { echo ok >> "$TEST_HOME/reload"; }
''')
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(font.read_bytes(), valid)
        self.assertEqual((self.home / "reload").read_text(), "ok\n")
        self.assertEqual(self.install().returncode, 0)
        backups = list(font.parent.glob("font.ttf.bak.*"))
        self.assertEqual(len(backups), 1)
        self.assertEqual(backups[0].read_bytes(), b"unrecognized font")
        self.assertFalse(list(font.parent.glob("*.install.*")))

    def test_special_dependency_files_are_refused_before_npm_install(self):
        for name in (".npmrc", "SillyTavern/.npmrc", "SillyTavern/package-lock.json",
                     "SillyTavern/npm-shrinkwrap.json", "SillyTavern/node_modules"):
            with self.subTest(name=name):
                path = self.home / name
                os.mkfifo(path)
                try:
                    result = self.install()
                    self.assert_stopped_before_dependencies(result)
                    self.assertTrue(path.is_fifo())
                    self.assertFalse((self.home / ".bashrc").exists())
                    self.assertFalse(list(self.home.glob(".bashrc.st.*")))
                finally:
                    path.unlink()

    def test_menu_changed_during_install_does_not_enable_autostart_or_run(self):
        result = self.install(r'''
npm() {
    [[ "$1" != install ]] || echo 'touch "$TEST_HOME/changed-menu"' >> "$TEST_HOME/Menu.sh"
}
''')
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("Menu.sh 已变化", result.stdout)
        self.assertFalse((self.home / ".bashrc").exists())
        self.assertFalse(list(self.home.glob(".bashrc.st.*")))
        self.assertFalse((self.home / "menu-entered").exists())
        self.assertFalse((self.home / "changed-menu").exists())

    def test_menu_replaced_by_symlink_at_final_prompt_is_not_launched(self):
        result = self.install(r'''
read() {
    if [[ "$1" == -r && "$2" == -n1 && "$3" == -s ]]; then
        mv "$TEST_HOME/Menu.sh" "$TEST_HOME/other-menu"
        ln -s "$TEST_HOME/other-menu" "$TEST_HOME/Menu.sh"
    fi
    builtin read "$@"
}
''')
        self.assertNotEqual(result.returncode, 0)
        self.assertTrue((self.home / "Menu.sh").is_symlink())
        self.assertIn("已取消启动", result.stdout)
        self.assertFalse((self.home / "menu-entered").exists())

    def test_existing_startup_in_another_profile_is_not_duplicated(self):
        profile = self.home / ".bash_profile"
        test_safety.put(self.home / ".bashrc", "# local settings\n")
        original = 'bash "$TEST_HOME/Menu.sh"  # enabled\n'
        test_safety.put(profile, original)
        result = self.install()
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual((self.home / ".bashrc").read_text(), "# local settings\n")
        self.assertEqual(profile.read_text(), original)

    def test_failed_or_interrupted_dependencies_never_enable_autostart(self):
        profile = self.home / ".bashrc"
        original = 'export EDITOR=vim'
        test_safety.put(profile, original)
        for action in ('return 1', 'kill -HUP "$BASHPID"'):
            with self.subTest(action=action):
                result = self.install('npm() { [[ "$1" != install ]] || ' + action + '; }\n')
                self.assertNotEqual(result.returncode, 0, result.stdout)
                self.assertEqual(profile.read_text(), original)
                self.assertFalse(list(self.home.glob(".bashrc.st.*")))
                self.assertFalse((self.home / "menu-entered").exists())
                self.harness.assert_old_data()

    def test_profile_edited_during_install_is_preserved(self):
        profile = self.home / ".bashrc"
        test_safety.put(profile, "# local\n")
        result = self.install(r'''
npm() { [[ "$1" != install ]] || echo '# changed' >> "$TEST_HOME/.bashrc"; }
''')
        self.assertNotEqual(result.returncode, 0)
        self.assertEqual(profile.read_text(), "# local\n# changed\n")
        self.assertFalse(list(self.home.glob(".bashrc.st.*")))
        self.assertFalse((self.home / "menu-entered").exists())

    def test_new_profile_created_during_install_is_never_overwritten(self):
        result = self.install(r'''
npm() { [[ "$1" != install ]] || echo '# created' > "$TEST_HOME/.bashrc"; }
''')
        self.assertNotEqual(result.returncode, 0)
        self.assertEqual((self.home / ".bashrc").read_text(), "# created\n")
        self.assertFalse(list(self.home.glob(".bashrc.st.*")))
        self.assertFalse((self.home / "menu-entered").exists())

    def test_storage_with_existing_files_or_symlink_is_never_recreated(self):
        storage = self.home / "storage"
        (storage / "shared").rmdir()
        test_safety.put(storage / ".private", "keep")
        setup = 'termux-setup-storage() { touch "$TEST_HOME/storage-command-ran"; }\n'
        result = self.install(setup)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("已保留 ~/storage", result.stdout)
        self.assertFalse((self.home / "storage-command-ran").exists())
        self.assertEqual((storage / ".private").read_text(), "keep")
        storage.rename(self.home / "user-storage")
        storage.symlink_to(self.home / "user-storage", target_is_directory=True)
        result = self.install(setup)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertTrue(storage.is_symlink())
        self.assertFalse((self.home / "storage-command-ran").exists())
        self.assertEqual((storage / ".private").read_text(), "keep")

    def test_storage_denial_is_nonfatal_and_reauthorization_succeeds(self):
        shared = self.home / "storage/shared"
        shared.rmdir()
        denied = self.install("termux-setup-storage() { return 1; }\n")
        self.assertEqual(denied.returncode, 0, denied.stderr)
        self.assertIn("共享存储暂不可用", denied.stdout)
        self.assertFalse(shared.exists())
        granted = self.install('termux-setup-storage() { mkdir "$TEST_HOME/storage/shared"; }\n')
        self.assertEqual(granted.returncode, 0, granted.stderr)
        self.assertIn("共享存储可用", granted.stdout)
        self.assertTrue(shared.is_dir())
        self.harness.assert_old_data()

    def test_existing_mirror_and_user_npm_settings_are_preserved(self):
        termux = self.harness.root / "prefix/etc/termux"
        test_safety.put(termux / "mirrors/europe/packages.termux.dev", "official")
        target = termux / "chosen_mirrors"
        target.symlink_to("mirrors/personal")
        result = self.install()
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(str(target.readlink()), "mirrors/personal")
        calls = (self.home / "calls").read_text()
        self.assertNotIn("npm config set", calls)
        self.assertIn("--force-confold", calls)

    def test_separate_npm_package_is_installed_once(self):
        result = self.install(r'''
command() {
    if [[ "$1" == '-v' && "$2" == npm && ! -f "$TEST_HOME/npm-ready" ]]; then return 1; fi
    builtin command "$@"
}
pkg() {
    printf 'pkg %s\n' "$*" >> "$TEST_HOME/calls"
    [[ "$*" != 'install -y npm' ]] || touch "$TEST_HOME/npm-ready"
}
''')
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual((self.home / "calls").read_text().count("pkg install -y npm"), 1)

    def test_eof_after_install_reports_manual_start_without_launch(self):
        result = self.install(stdin="")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("bash ~/Menu.sh", result.stdout)
        self.assertFalse((self.home / "menu-entered").exists())


if __name__ == "__main__":
    unittest.main(verbosity=2)
