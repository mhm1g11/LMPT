"""Packaging metadata stays consistent; no build tools or Windows needed."""
import importlib.util
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def load_tool(name):
    spec = importlib.util.spec_from_file_location(name, ROOT / "tools" / f"{name}.py")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


class WindowsInstallerTests(unittest.TestCase):
    def setUp(self):
        self.tool = load_tool("build_windows_installer")
        self.script = (ROOT / "packaging" / "windows" / "LMPT.iss").read_text(encoding="utf-8")

    def test_versions(self):
        from lmmt.branding import APP_VERSION
        self.assertEqual(self.tool.project_version(), APP_VERSION)
        self.assertEqual(self.tool.numeric_version("2.0.0.dev0"), "2.0.0.0")
        self.assertEqual(self.tool.numeric_version("2.1"), "2.1.0.0")
        self.assertEqual(self.tool.numeric_version("3.4.5+local7"), "3.4.5.0")

    def test_exe_and_installer_carry_the_signed_product_metadata(self):
        resource = self.tool.version_resource("2.3.4")
        self.assertIn("filevers=(2, 3, 4, 0)", resource)
        self.assertIn("StringStruct('ProductVersion', '2.3.4')", resource)
        self.assertIn("StringStruct('ProductName', 'Let Me PDF This! (LMPT!)')", resource)
        self.assertNotIn("{", resource)
        self.assertIn("VersionInfoProductName={#AppName} (LMPT!)", self.script)
        self.assertIn('#define AppName "Let Me PDF This!"', self.script)
        self.assertIn("VersionInfoProductTextVersion={#AppVersion}", self.script)
        for name in ("app.xml", "installer.xml"):
            config = (ROOT / "packaging" / "signpath" / name).read_text(encoding="utf-8")
            self.assertIn('product-name="Let Me PDF This! (LMPT!)"', config)
            self.assertIn('product-version="${version}"', config)

    def test_installer_offers_to_turn_off_the_update_check(self):
        from lmmt.ui import updates
        self.assertEqual(updates.SETTING, "updates/check_at_start")
        self.assertIn(r'Subkey: "Software\LMPT\LMPT\updates"; ValueType: string; '
                      r'ValueName: "check_at_start"; ValueData: "false"; Tasks: not checkupdates',
                      self.script)

    def test_script_installs_the_folder_build_per_user(self):
        from lmmt.branding import WINDOWS_APP_ID
        self.assertIn(r'Source: "..\..\dist\LMPT\*"', self.script)
        self.assertIn("PrivilegesRequired=lowest", self.script)
        self.assertIn(f'#define AppUserModelID "{WINDOWS_APP_ID}"', self.script)
        self.assertRegex(self.script, r"AppId=\{\{[0-9A-F-]{36}\}")
        self.assertTrue((ROOT / "src/lmmt/ui/assets/app.ico").is_file())

    def test_spec_defaults_to_folder_build(self):
        spec = (ROOT / "LMPT!.spec").read_text(encoding="utf-8")
        self.assertIn('os.environ.get("LMPT_BUILD_MODE","folder")', spec)
        self.assertIn('name="LMPT"', spec)
        self.assertTrue(re.search(r'if mode == "onefile":', spec))


if __name__ == "__main__":
    unittest.main()
