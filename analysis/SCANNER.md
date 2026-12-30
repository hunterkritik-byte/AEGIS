# AEGIS local scanner

AEGIS provides an on-demand local scanner wrapper for ClamAV. It scans only a
file or folder explicitly selected by the operator. It does not delete,
quarantine, repair, or upload files.

## Requirements

- Python 3.10+
- ClamAV installed from its official distribution for your operating system
- A current ClamAV signature database, updated with freshclam or the supported platform updater
- clamscan available on PATH

Keep your existing endpoint protection enabled and keep ClamAV signatures updated. Each scan report records the ClamAV engine version, signature database version and database timestamp when ClamAV exposes them. A database timestamp older than seven days is marked `stale`; missing or unparseable metadata is marked `unknown`. Update signatures before relying on a scan. The seven-day threshold is a conservative AEGIS warning, not a guarantee of signature quality.

## Run a scan

From the repository root:

    python analysis/scanner.py "/path/to/file-or-folder" --report aegis-scan-report.json

Windows PowerShell:

    python .\analysis\scanner.py "$env:USERPROFILE\Downloads" --report .\aegis-scan-report.json

Exit codes: 0 = no detection or limit warning reported, 1 = detection or scan-limit warning, 2 = scan could not complete. A clean result is not a guarantee that files are safe. A `scan_incomplete` status means at least one item exceeded a configured limit; it is not classified as malware.

## Resource limits

To avoid unexpectedly long or resource-intensive scans, the wrapper currently
limits an individual file to 100 MB, data extracted from each container to
500 MB, and files extracted from each container to 10,000. ClamAV is instructed
to alert when a configured limit is exceeded. Its `--max-scantime` argument
uses milliseconds, so the configured time cap is converted from seconds to
milliseconds before invocation. The outer process also has a timeout.

These are per-file or per-container limits, not a total cap on all files in a
selected directory. Files skipped due to limits must not be treated as fully
inspected. ClamAV documents that its max-filesize limit can skip files, and
that max-scansize applies to container contents.

## Safety model

- The target path is explicit; no background or scheduled scanning is enabled.
- The scanner uses argument arrays, not a shell.
- A top-level symbolic link is rejected.
- Scan execution has a configurable time limit and resource caps.
- Malware detections, limit-exceeded warnings, and signature freshness are reported separately for human review. No file is changed.
- This is not real-time protection and does not provide complete malware coverage.

## Tests

    python -m unittest discover -s analysis -p "test_*.py" -v

Tests mock ClamAV and validate report handling, not antivirus detection quality. Real engine validation requires ClamAV and current signatures on a test machine.
