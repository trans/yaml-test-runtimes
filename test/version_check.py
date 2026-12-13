import runpy
from pathlib import Path
import unittest
from unittest.mock import patch


CHECKER = runpy.run_path(str(Path(__file__).resolve().parents[1] /
                            "bin/version-check"))
CHECK = CHECKER["check"]
GLOBALS = CHECK.__globals__


class VersionCheckTest(unittest.TestCase):
    def test_git_release_sorting(self):
        select = CHECKER["select_version"]
        self.assertEqual(select("LIBYAML", ["dist-0.2.4", "0.2.5", "0.2.7"]),
                         "0.2.7")
        self.assertEqual(select("GOYAML", ["v4.0.0-rc.9", "v5.0.0", "v4.0.0"]),
                         "v4.0.0")
        candidates = ["v1.0.0-alpha11", "v1.0.0-rc2", "v1.0.0-rc11", "v0.9.6"]
        self.assertEqual(select("LIBFYAML", candidates), "v1.0.0-rc11")
        self.assertEqual(select("LIBFYAML", candidates + ["v1.0.1"]), "v1.0.1")

    def test_registry_versions(self):
        versions = {"releases": {
            "6.0.4": [{"yanked": False}],
            "6.0.5": [{"yanked": True}],
            "6.0.6rc1": [{"yanked": False}],
        }}
        with patch.dict(GLOBALS, {"fetch_json": lambda url: versions}):
            self.assertEqual(CHECK(("PYYAML", "6.0.3", "", True)),
                             ("6.0.4", "update", None))
        tags = {"latest": "2.9.1", "next": "3.0.0-2"}
        with patch.dict(GLOBALS, {"fetch_json": lambda url: tags}):
            self.assertEqual(CHECK(("NPMYAML", "v3.0.0-0", "", False)),
                             ("v3.0.0-2", "update", None))
        latest = {"version": "v0.43.0"}
        with patch.dict(GLOBALS, {"fetch_json": lambda url: latest}):
            self.assertEqual(CHECK(("PPYAML", "0.039", "", True)),
                             ("v0.43.0", "update", None))

    def test_commit_pins(self):
        head = "a" * 40
        with patch.dict(GLOBALS, {"git_refs": lambda *a, **kw: [(head, "HEAD")]}):
            self.assertEqual(CHECK(("REFHS", head, "", True)),
                             (head, "current", None))
            self.assertEqual(CHECK(("REFPARSE", "b" * 40, "", True)),
                             (head, "different HEAD", None))

    def test_lookup_failure(self):
        def timeout(url):
            raise TimeoutError("timed out")

        with patch.dict(GLOBALS, {"fetch_json": timeout}):
            self.assertEqual(CHECK(("PYYAML", "6.0.4", "", True)),
                             ("-", "unavailable", "timed out"))


if __name__ == "__main__":
    unittest.main()
