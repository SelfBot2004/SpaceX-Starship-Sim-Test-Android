import unittest
from pathlib import Path

from tools.apk_manager import ApkError, _version_key, parse_installed_package_info


class ApkManagerTests(unittest.TestCase):
    def test_parse_dumpsys_package_metadata(self):
        output = """Package [com.selfbot.starshipflightsimulator] (123abc):
    versionCode=7 minSdk=26 targetSdk=35
    versionName=1.2.3-debug
"""
        self.assertEqual(
            parse_installed_package_info(output, "com.selfbot.starshipflightsimulator"),
            {
                "installed_version_name": "1.2.3-debug",
                "installed_version_code": "7",
            },
        )

    def test_missing_version_metadata_is_not_treated_as_uninstalled(self):
        with self.assertRaisesRegex(ApkError, "no version metadata"):
            parse_installed_package_info(
                "Package [com.selfbot.starshipflightsimulator] (123abc):\n    userId=10001\n",
                "com.selfbot.starshipflightsimulator",
            )

    def test_build_tools_versions_sort_numerically(self):
        old = Path("9.0.0")
        current = Path("35.0.0")
        newer = Path("36.0.0")
        self.assertGreater(_version_key(current), _version_key(old))
        self.assertGreater(_version_key(newer), _version_key(current))


if __name__ == "__main__":
    unittest.main()
