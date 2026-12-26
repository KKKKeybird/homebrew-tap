"""Exercise the PR and manual package selection without installing Homebrew."""

from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / ".github/scripts"))
from tap_checks import plan


CASK = "Casks/astrcopy.rb"
SOURCE = "Formula/astrcopy-source.rb"
FN = "Casks/fn-sync.rb"
TRACKED = {CASK, SOURCE, FN, "Casks/other.rb"}


class TapChecksTest(unittest.TestCase):
    def test_manual_covers_each_package_exactly_once(self):
        result = plan(TRACKED)
        jobs = result["packages"]
        self.assertEqual(sorted(j["cask"] for j in jobs), ["astrcopy", "fn-sync", "other"])
        self.assertEqual([j["formula"] for j in jobs if j["formula"]], ["astrcopy-source"])
        self.assertTrue(result["sync"] and result["astrcopy"] and result["finetune"])

    def test_independent_astrcopy_channels(self):
        for changed, cask, formula in [
            ({CASK}, "astrcopy", ""),
            ({SOURCE}, "", "astrcopy-source"),
            ({CASK, SOURCE}, "astrcopy", "astrcopy-source"),
        ]:
            result = plan(TRACKED, changed)
            self.assertEqual(result["packages"], [{"cask": cask, "formula": formula}])
            self.assertTrue(result["astrcopy"])

    def test_helper_is_scoped_to_its_consumer(self):
        helper = "lib/fn_signed_download_strategy.rb"
        for changed in [{helper}, {helper, FN}]:
            result = plan(TRACKED, changed)
            self.assertEqual(result["packages"], [{"cask": "fn-sync", "formula": ""}])
            self.assertFalse(result["astrcopy"])

    def test_companion_scripts_do_not_launch_macos(self):
        for path, flag in [
            (".github/scripts/sync-casks.sh", "sync"),
            (".github/scripts/sync-astrcopy.rb", "astrcopy"),
            ("tests/test_finetune_nightly_sync.py", "finetune"),
        ]:
            result = plan(TRACKED, {path})
            self.assertTrue(result[flag])
            self.assertEqual(result["packages"], [])

    def test_renames_and_deletions(self):
        old = "Casks/removed.rb"
        self.assertEqual(plan(TRACKED, {old, "README.md"})["packages"], [])
        renamed = plan(TRACKED, {old, "Casks/other.rb"})
        self.assertEqual(renamed["packages"], [{"cask": "other", "formula": ""}])

    def test_new_packages_are_discovered(self):
        extra = {"Casks/tools/new-tool.rb", "Formula/another@2.rb"}
        jobs = plan(TRACKED | extra, extra)["packages"]
        self.assertEqual({j["cask"] or j["formula"] for j in jobs}, {"new-tool", "another@2"})


if __name__ == "__main__":
    unittest.main()
