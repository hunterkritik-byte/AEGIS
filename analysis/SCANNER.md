# AEGIS local scanner

AEGIS provides an on-demand local scanner wrapper for ClamAV. It scans only a
file or folder explicitly selected by the operator. It does not delete,
quarantine, repair, or upload files.

## Requirements

- Python 3.10+
- ClamAV installed from its official distribution for your operating system
- A current ClamAV signature database, updated with freshclam or the supported platform updater
- clamscan available on PATH

Keep your existing endpoint protection enabled and keep ClamAV signatures updated.

## Run a scan

From the repository root:

    python analysis/scanner.py "/path/to/file-or-folder" --report aegis-scan-report.json

Windows PowerShell:

    python .\analysis\scanner.py "$env:USERPROFILE\Downloads" --report .\aegis-scan-report.json

Exit codes: 0 = no detection reported, 1 = one or more detections, 2 = scan could not complete. A clean result is not a guarantee that files are safe.

## Resource limits

To avoid unexpectedly long or resource-intensive scans, the wrapper currently
caps an individual file at 100 MB, total scan size at 500 MB, and the number
of files at 10,000. ClamAV is instructed to alert when a configured limit is
exceeded. The engine scan-time limit is at most 600 seconds, with an outer
process timeout. Reports include these limits. Files skipped due to limits
must not be treated as fully inspected.

## Safety model

- The target path is explicit; no background or scheduled scanning is enabled.
- The scanner uses argument arrays, not a shell.
- A top-level symbolic link is rejected.
- Scan execution has a configurable time limit and resource caps.
- Detections are reported for human review. No file is changed.
- This is not real-time protection and does not provide complete malware coverage.

## Tests

    python -m unittest discover -s analysis -p "test_*.py" -v

Tests mock ClamAV and validate report handling, not antivirus detection quality. Real engine validation requires ClamAV and current signatures on a test machine.
