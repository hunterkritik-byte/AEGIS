import tempfile, unittest
from datetime import datetime, timezone, timedelta
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch
from scanner import engine_metadata, scan_path

class ScannerTests(unittest.TestCase):
    def test_clean_scan_and_resource_limits(self):
        now = datetime.now(timezone.utc).strftime("%a %b %d %H:%M:%S %Y")
        version = SimpleNamespace(returncode=0, stdout=f"ClamAV 1.4.3/27900/{now}", stderr="")
        scan = SimpleNamespace(returncode=0, stdout="", stderr="")
        with tempfile.TemporaryDirectory() as directory:
            with patch("scanner.shutil.which", return_value="/usr/bin/clamscan"), patch("scanner.subprocess.run", side_effect=[version, scan]) as run:
                report = scan_path(Path(directory), timeout=90)
        args = run.call_args.args[0]
        self.assertEqual(report["status"], "no_threats_detected")
        self.assertEqual(report["remediation"], "none")
        self.assertEqual(report["signature_status"], "current")
        self.assertEqual(report["engine_version"], "1.4.3")
        self.assertEqual(report["signature_database_version"], "27900")
        self.assertIn("--alert-exceeds-max", args)
        self.assertIn("--max-scansize=500M", args)
        self.assertIn("--max-scantime=90000", args)
        self.assertEqual(report["limits"]["max_files_per_container"], "10000")
        self.assertEqual(report["limits"]["max_container_scan_size"], "500M")

    def test_stale_signatures_are_flagged(self):
        old = (datetime.now(timezone.utc) - timedelta(days=30)).strftime("%a %b %d %H:%M:%S %Y")
        result = engine_metadata("/usr/bin/clamscan")
        with patch("scanner.subprocess.run", return_value=SimpleNamespace(returncode=0, stdout=f"ClamAV 1.4.3/27000/{old}", stderr="")):
            result = engine_metadata("/usr/bin/clamscan")
        self.assertEqual(result["signature_status"], "stale")
        self.assertIn("older than", result["signature_warning"])

    def test_unknown_signature_date_is_not_called_current(self):
        with patch("scanner.subprocess.run", return_value=SimpleNamespace(returncode=0, stdout="ClamAV 1.4.3/27900/unknown date", stderr="")):
            result = engine_metadata("/usr/bin/clamscan")
        self.assertEqual(result["signature_status"], "unknown")
        self.assertIsNotNone(result["signature_warning"])

    def test_detection(self):
        now = datetime.now(timezone.utc).strftime("%a %b %d %H:%M:%S %Y")
        version = SimpleNamespace(returncode=0, stdout=f"ClamAV 1.4.3/27900/{now}", stderr="")
        scan = SimpleNamespace(returncode=1, stdout="/tmp/example.bin: Win.Test.EICAR_HDB-1 FOUND\n", stderr="")
        with tempfile.TemporaryDirectory() as directory:
            with patch("scanner.shutil.which", return_value="/usr/bin/clamscan"), patch("scanner.subprocess.run", side_effect=[version, scan]):
                report = scan_path(Path(directory))
        self.assertEqual(report["status"], "threats_detected")
        self.assertEqual(report["detections"][0]["signature"], "Win.Test.EICAR_HDB-1")
        self.assertEqual(report["remediation"], "none")

    def test_limits_exceeded_is_not_reported_as_malware(self):
        now = datetime.now(timezone.utc).strftime("%a %b %d %H:%M:%S %Y")
        version = SimpleNamespace(returncode=0, stdout=f"ClamAV 1.4.3/27900/{now}", stderr="")
        scan = SimpleNamespace(returncode=1, stdout="/tmp/large.zip: Heuristics.Limits.Exceeded FOUND\n", stderr="")
        with tempfile.TemporaryDirectory() as directory:
            with patch("scanner.shutil.which", return_value="/usr/bin/clamscan"), patch("scanner.subprocess.run", side_effect=[version, scan]):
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
