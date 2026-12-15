import sys
import tempfile
import unittest
from pathlib import Path
from subprocess import CompletedProcess
from unittest.mock import mock_open, patch

from launcher import launch


class LaunchArgumentsTest(unittest.TestCase):
    def test_win16_classic_language_maps_to_its_retail_executable_without_flags(self):
        for language, variant, executable in (("Deutsch", "german", "HOLIDAY.EXE"),
                                             ("English", "english", "HOLIDAYE.EXE")):
            with self.subTest(language=language):
                self.assertEqual(launch.variant_for("classic16", language), variant)
                build = launch.BUILDS[variant]
                self.assertEqual(build.executable, executable)
                self.assertEqual(launch.installation_name(variant, "free", False), f"{variant}-free")
                self.assertEqual(launch.launch_arguments(build, language, "bad size", "2×", False, True,
                                                         map_scale="2×"), [])

    def test_bilingual_versions_keep_one_executable_for_all_languages(self):
        for version in ("hd", "classic32", "hd32"):
            for language in launch.LANGUAGES:
                with self.subTest(version=version, language=language):
                    self.assertEqual(launch.variant_for(version, language), version)

    def test_lan_modes_only_change_the_32_bit_hd_build(self):
        for version, variant in (("classic16", "german"), ("hd", "hd"), ("classic32", "classic32"), ("hd32", "mp32")):
            for mode in (launch.HOST_LAN, launch.JOIN_LAN):
                with self.subTest(version=version, mode=mode):
                    self.assertEqual(launch.variant_for(version, "Deutsch", mode=mode), variant)
        self.assertEqual(launch.BUILDS["mp32"].executable, "HOLIDAY32MP.EXE")
        self.assertFalse(launch.BUILDS["mp32"].win16)

    def test_lan_host_uses_hd_arguments(self):
        args = launch.launch_arguments(launch.BUILDS["mp32"], "Deutsch", "3840×2160", "2×", True, True,
                                       mode=launch.HOST_LAN)
        self.assertEqual(args, ["/de", "/size=3840x2160", "/scale=2", "/fixes", "/skipintro", "/host"])

    def test_lan_guest_uses_local_hd_settings_and_validates_the_address(self):
        build = launch.BUILDS["mp32"]
        for skip_intro in (False, True):
            with self.subTest(skip_intro=skip_intro):
                args = launch.launch_arguments(build, "English", "2560×1440", "2×", False, skip_intro,
                                               mode=launch.JOIN_LAN, host_address=" 192.168.1.20 ")
                self.assertEqual(args, ["/en", "/size=2560x1440", "/scale=2", "/original", "/join=192.168.1.20"])
        for invalid in ("", "holiday.local", "2001:db8::10", "192.168.0.256", "192.168.0.1:17492", "192.168.0.01"):
            with self.subTest(address=invalid), self.assertRaisesRegex(ValueError, "IPv4 address"):
                launch.launch_arguments(build, "English", "Game default", "1×", True, False,
                                        mode=launch.JOIN_LAN, host_address=invalid)

    def test_classic32_passes_only_language_and_intro(self):
        build = launch.BUILDS["classic32"]
        for language, flag in (("Saved language", []), ("Ask on startup", ["/lang"]),
                               ("English", ["/en"]), ("Deutsch", ["/de"])):
            with self.subTest(language=language):
                self.assertEqual(launch.launch_arguments(build, language, "bad size", "2×", False, True,
                                                         map_scale="2×"),
                                 [*flag, "/skipintro"])

    def test_hd_arguments_and_native_defaults(self):
        for variant in ("hd", "hd32", "mp32"):
            with self.subTest(variant=variant):
                build = launch.BUILDS[variant]
                self.assertEqual(launch.launch_arguments(build, "Deutsch", "1600 x 1000", "2×", False, True),
                                 ["/de", "/size=1600x1000", "/scale=2", "/original", "/skipintro"])
                self.assertEqual(launch.launch_arguments(build, "Saved language", "Game default", "1×",
                                                          True, False), ["/scale=1", "/fixes"])
                self.assertEqual(launch.launch_arguments(build, "English", "640×480", "1×", True, False),
                                 ["/en", "/size=640x480", "/scale=1", "/fixes"])
                self.assertEqual(launch.launch_arguments(build, "Ask on startup", "1920X1080", "2×", True, False),
                                 ["/lang", "/size=1920x1080", "/scale=2", "/fixes"])
                self.assertEqual(launch.launch_arguments(build, "English", "640×480", "1×", True, False,
                                                         map_scale="2×"),
                                 ["/en", "/size=640x480", "/scale=1", "/mapscale=2", "/fixes"])

    def test_hd_large_presets_and_custom_windows(self):
        for variant in ("hd", "hd32"):
            for size in ("2560×1440", "3440×1440", "3840×2160", "4567×2049", "7680×4320", "8192×4320", "2160×8192"):
                with self.subTest(variant=variant, size=size):
                    args = launch.launch_arguments(launch.BUILDS[variant], "English", size, "2×", True, False)
                    self.assertEqual(args, ["/en", f"/size={size.replace('×', 'x')}", "/scale=2", "/fixes"])

    def test_invalid_hd_dimensions_and_scale(self):
        build = launch.BUILDS["hd32"]
        for invalid in ("1920", "-640x480", "６４０×４８０", "639x480", "640x479", "8193x480", "640x8193"):
            with self.subTest(size=invalid), self.assertRaises(ValueError):
                launch.launch_arguments(build, "English", invalid, "1×", True, False)
        with self.assertRaisesRegex(ValueError, "35,389,440"):
            launch.launch_arguments(build, "English", "8192x4321", "1×", True, False)
        with self.assertRaisesRegex(ValueError, "1280×960"):
            launch.launch_arguments(build, "English", "1280x720", "2×", True, False)


class InstallationTest(unittest.TestCase):
    def test_original_text_selects_a_separate_free_installation(self):
        for pack in ("free", "rgb", "original"):
            with self.subTest(pack=pack):
                base = f"hd32-{pack}"
                self.assertEqual(launch.installation_name("hd32", pack, False), base)
                self.assertEqual(launch.installation_name("hd32", pack, True),
                                 base if pack == "original" else f"{base}-text")

    def test_prefers_an_installed_16_bit_build(self):
        with tempfile.TemporaryDirectory() as directory:
            play = Path(directory)
            self.assertEqual(launch.default_profile(play), ("hd", "rgb"))
            for variant, pack in (("hd32", "rgb"), ("english", "original"), ("hd", "rgb")):
                with self.subTest(variant=variant, pack=pack):
                    folder = play / f"{variant}-{pack}"
                    folder.mkdir()
                    (folder / launch.BUILDS[variant].executable).touch()
                    self.assertEqual(launch.default_profile(play), (variant, pack))

    def test_detects_an_english_only_classic_installation(self):
        with tempfile.TemporaryDirectory() as directory:
            play = Path(directory)
            folder = play / "english-free"
            folder.mkdir()
            (folder / "HOLIDAYE.EXE").touch()
            self.assertEqual(launch.default_profile(play), ("english", "free"))

    def test_multiplayer_installation_stays_separate_from_solo(self):
        with tempfile.TemporaryDirectory() as directory:
            play = Path(directory)
            variant = launch.variant_for("hd32", "English", mode=launch.HOST_LAN)
            for original_text, profile in ((False, "mp32-rgb"), (True, "mp32-rgb-text")):
                with self.subTest(profile=profile):
                    self.assertEqual(launch.installation_name(variant, "rgb", original_text), profile)
                    folder = play / profile
                    folder.mkdir()
                    (folder / "HOLIDAY32MP.EXE").touch()
            self.assertEqual(launch.default_profile(play), ("mp32", "rgb"))
            solo = play / "hd32-rgb"
            solo.mkdir()
            (solo / "HOLIDAY32HD.EXE").touch()
            self.assertEqual(launch.default_profile(play), ("hd32", "rgb"))

    def test_each_build_finds_its_own_executable(self):
        with tempfile.TemporaryDirectory() as directory:
            portables = Path(directory) / "Holiday Island portable"
            portables.mkdir()
            for variant, build in launch.BUILDS.items():
                with self.subTest(variant=variant):
                    folder = portables / f"{variant}-free"
                    folder.mkdir()
                    self.assertIsNone(launch.find_executable(folder, build))
                    expected = folder / build.executable.lower()
                    expected.touch()
                    self.assertEqual(launch.find_executable(folder, build), expected)

    def test_game_command_and_working_directory(self):
        exe = Path("Holiday Island portable") / "HOLIDAY32.EXE"
        for platform, prefix in (("posix", ["wine"]), ("nt", [])):
            with self.subTest(platform=platform), patch.object(launch.os, "name", platform), \
                    patch.object(launch.subprocess, "Popen") as popen:
                launch.start_game(exe, ["/en", "/skipintro"])
                popen.assert_called_once_with([*prefix, str(exe), "/en", "/skipintro"], cwd=exe.parent)


@unittest.skipUnless(sys.platform == "linux", "Docker Wine 8 requires Linux")
class Wine8Test(unittest.TestCase):
    def test_auth_and_writable_game_paths_are_scoped_to_the_launch(self):
        exe = Path('/tmp/Holiday Island, "HD"/HOLIDAYHD.EXE')
        response = CompletedProcess(["xauth"], 0, "0100 0001 61\n", "")
        with patch.dict(launch.os.environ, {"DISPLAY": ":99.0", "XDG_RUNTIME_DIR": "/run/user/1234"}), \
                patch.object(Path, "is_socket", return_value=True), \
                patch.object(launch.subprocess, "run", return_value=response) as xauth, \
                patch.object(launch.subprocess, "Popen") as popen:
            stream = mock_open()()
            popen.return_value.stdin = stream
            self.assertIs(launch.start_wine8_game(exe, ["/en", "/skipintro"]), popen.return_value)

        xauth.assert_called_once_with(["xauth", "nlist", ":99.0"], capture_output=True, text=True, timeout=5)
        stream.write.assert_called_once_with(bytes.fromhex("ffff 0001 61"))
        command = popen.call_args.args[0]
        self.assertEqual(command[0:2], ["docker", "run"])
        self.assertIn("--pull=never", command)
        self.assertIn("--network=none", command)
        self.assertIn("--cap-drop=ALL", command)
        self.assertNotIn("--privileged", command)
        self.assertIn('type=bind,"source=/tmp/Holiday Island, ""HD""",target=/game', command)
        self.assertIn("type=bind,source=/tmp/.X11-unix/X99,target=/tmp/.X11-unix/X99,readonly", command)
        self.assertIn('type=bind,"source=/run/user/1234/pulse/native",target=/tmp/holiday-pulse,readonly', command)
        self.assertIn("PULSE_SERVER=unix:/tmp/holiday-pulse", command)
        self.assertEqual(command[-3:], ["/game/HOLIDAYHD.EXE", "/en", "/skipintro"])
        self.assertEqual(popen.call_args.kwargs, {"cwd": exe.parent, "stdin": launch.subprocess.PIPE})

    def test_missing_local_display_or_cookie_stops_before_docker(self):
        exe = Path("/tmp/holiday/HOLIDAYHD.EXE")
        with patch.object(launch.subprocess, "Popen") as popen:
            with patch.dict(launch.os.environ, {"DISPLAY": "localhost:10"}), \
                    self.assertRaisesRegex(ValueError, "local X11"):
                launch.start_wine8_game(exe, [])
            with patch.dict(launch.os.environ, {"DISPLAY": ":0"}), \
                    patch.object(launch.subprocess, "run", return_value=CompletedProcess(["xauth"], 0, "", "")), \
                    self.assertRaisesRegex(ValueError, "session cookie"):
                launch.start_wine8_game(exe, [])
            popen.assert_not_called()
