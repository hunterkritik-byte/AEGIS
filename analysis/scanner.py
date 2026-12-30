#!/usr/bin/env python3
"""AEGIS local on-demand scanner using the installed ClamAV engine."""
from __future__ import annotations
import argparse, json, os, shutil, subprocess, sys
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

def scan_path(target: Path, timeout: int = 900) -> dict[str, Any]:
    supplied = target.expanduser()
    if supplied.is_symlink():
        raise ValueError("Symbolic links are not scanned.")
    path = supplied.resolve(strict=True)
    if not (path.is_file() or path.is_dir()):
        raise ValueError("Target must be a regular file or directory.")
    executable = shutil.which("clamscan")
    if not executable:
        raise RuntimeError("ClamAV clamscan was not found. Install ClamAV, update its signatures, and ensure clamscan is available on PATH.")
    command = [executable, "--infected", "--no-summary", "--recursive", str(path)]
    try:
        result = subprocess.run(command, capture_output=True, text=True, errors="replace", timeout=timeout, check=False)
    except subprocess.TimeoutExpired as exc:
        raise RuntimeError(f"Scan exceeded the {timeout}-second safety limit.") from exc
    output = (result.stdout or "") + (result.stderr or "")
    detections = []
    for line in output.splitlines():
        if line.endswith(" FOUND") and ": " in line:
            file_name, verdict = line.rsplit(": ", 1)
            detections.append({"path": file_name, "signature": verdict.removesuffix(" FOUND")})
    if result.returncode not in (0, 1):
        raise RuntimeError(f"ClamAV failed with exit code {result.returncode}: {output[-2000:].strip() or 'no diagnostic output'}")
    return {
        "product": "AEGIS local scanner", "engine": "ClamAV",
        "engine_exit_code": result.returncode, "scanned_path": str(path),
        "completed_at": datetime.now(timezone.utc).isoformat(),
        "status": "threats_detected" if detections else "no_threats_detected",
        "detections": detections, "detection_count": len(detections),
        "remediation": "none",
        "note": "No detection means ClamAV reported none with the installed signatures; it does not prove the path is malware-free."
    }

def main() -> int:
    parser = argparse.ArgumentParser(description="Scan a user-selected file or folder with ClamAV.")
    parser.add_argument("path", type=Path, help="Explicit file or folder to scan")
    parser.add_argument("--report", type=Path, help="Optional JSON report output path")
    parser.add_argument("--timeout", type=int, default=900, help="Maximum scan time in seconds (default: 900)")
    args = parser.parse_args()
    if args.timeout < 1 or args.timeout > 7200:
        parser.error("--timeout must be between 1 and 7200 seconds")
    try:
        report = scan_path(args.path, args.timeout)
    except (OSError, ValueError, RuntimeError) as exc:
        print(f"AEGIS scan error: {exc}", file=sys.stderr)
        return 2
    rendered = json.dumps(report, indent=2)
    print(rendered)
    if args.report:
        destination = args.report.expanduser()
        destination.parent.mkdir(parents=True, exist_ok=True)
        destination.write_text(rendered + os.linesep, encoding="utf-8")
        print(f"Report saved to: {destination}", file=sys.stderr)
    return 1 if report["detection_count"] else 0

if __name__ == "__main__":
    raise SystemExit(main())
