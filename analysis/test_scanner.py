import tempfile, unittest
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch
from scanner import scan_path

class ScannerTests(unittest.TestCase):
    def test_clean_scan_and_resource_limits(self):
        with tempfile.TemporaryDirectory() as directory:
            with patch("scanner.shutil.which", return_value="/usr/bin/clamscan"), patch("scanner.subprocess.run", return_value=SimpleNamespace(returncode=0, stdout="", stderr="")) as run:
                report = scan_path(Path(directory))
        self.assertEqual(report["status"], "no_threats_detected")
        self.assertEqual(report["remediation"], "none")
        self.assertIn("--alert-exceeds-max", run.call_args.args[0])
        self.assertIn("--max-scansize=500M", run.call_args.args[0])
        self.assertEqual(report["limits"]["max_files"], "10000")

    def test_detection(self):
        with tempfile.TemporaryDirectory() as directory:
            with patch("scanner.shutil.which", return_value="/usr/bin/clamscan"), patch("scanner.subprocess.run", return_value=SimpleNamespace(returncode=1, stdout="/tmp/example.bin: Win.Test.EICAR_HDB-1 FOUND\n", stderr="")):
                report = scan_path(Path(directory))
        self.assertEqual(report["status"], "threats_detected")
        self.assertEqual(report["detections"][0]["signature"], "Win.Test.EICAR_HDB-1")
        self.assertEqual(report["remediation"], "none")

    def test_missing_engine(self):
        with tempfile.TemporaryDirectory() as directory:
            with patch("scanner.shutil.which", return_value=None):
                with self.assertRaises(RuntimeError):
                    scan_path(Path(directory))

if __name__ == "__main__":
    unittest.main()
