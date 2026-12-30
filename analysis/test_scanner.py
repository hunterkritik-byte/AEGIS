import tempfile, unittest
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch
from scanner import scan_path

class ScannerTests(unittest.TestCase):
    def test_clean_scan_and_resource_limits(self):
        with tempfile.TemporaryDirectory() as directory:
            with patch("scanner.shutil.which", return_value="/usr/bin/clamscan"), patch("scanner.subprocess.run", return_value=SimpleNamespace(returncode=0, stdout="", stderr="")) as run:
                report = scan_path(Path(directory), timeout=90)
        args = run.call_args.args[0]
        self.assertEqual(report["status"], "no_threats_detected")
        self.assertEqual(report["remediation"], "none")
        self.assertIn("--alert-exceeds-max", args)
        self.assertIn("--max-scansize=500M", args)
        self.assertIn("--max-scantime=90000", args)
        self.assertEqual(report["limits"]["max_files_per_container"], "10000")
        self.assertEqual(report["limits"]["max_container_scan_size"], "500M")

    def test_detection(self):
        with tempfile.TemporaryDirectory() as directory:
            with patch("scanner.shutil.which", return_value="/usr/bin/clamscan"), patch("scanner.subprocess.run", return_value=SimpleNamespace(returncode=1, stdout="/tmp/example.bin: Win.Test.EICAR_HDB-1 FOUND\n", stderr="")):
                report = scan_path(Path(directory))
        self.assertEqual(report["status"], "threats_detected")
        self.assertEqual(report["detections"][0]["signature"], "Win.Test.EICAR_HDB-1")
        self.assertEqual(report["remediation"], "none")

    def test_limits_exceeded_is_not_reported_as_malware(self):
        with tempfile.TemporaryDirectory() as directory:
            with patch("scanner.shutil.which", return_value="/usr/bin/clamscan"), patch("scanner.subprocess.run", return_value=SimpleNamespace(returncode=1, stdout="/tmp/large.zip: Heuristics.Limits.Exceeded FOUND\n", stderr="")):
                report = scan_path(Path(directory))
        self.assertEqual(report["status"], "scan_incomplete")
        self.assertEqual(report["detection_count"], 0)
        self.assertEqual(report["limits_exceeded_count"], 1)

    def test_missing_engine(self):
        with tempfile.TemporaryDirectory() as directory:
            with patch("scanner.shutil.which", return_value=None):
                with self.assertRaises(RuntimeError):
                    scan_path(Path(directory))

if __name__ == "__main__":
    unittest.main()
