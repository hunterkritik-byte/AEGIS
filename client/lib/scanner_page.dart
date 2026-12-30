import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

class LocalScannerPage extends StatefulWidget {
  const LocalScannerPage({super.key});

  @override
  State<LocalScannerPage> createState() => _LocalScannerPageState();
}

class _LocalScannerPageState extends State<LocalScannerPage> {
  String? targetPath;
  String? targetKind;
  bool scanning = false;
  String status = 'Choose a file or folder to scan.';
  String? error;
  Map<String, dynamic>? report;

  Future<void> chooseFolder() async {
    final path = await FilePicker.platform.getDirectoryPath(
      dialogTitle: 'Choose a folder to scan',
    );
    if (path != null && mounted) {
      setState(() {
        targetPath = path;
        targetKind = 'Folder';
        report = null;
        error = null;
        status = 'Folder selected. Start the scan when ready.';
      });
    }
  }

  Future<void> chooseFile() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: false,
      withData: false,
      dialogTitle: 'Choose a file to scan',
    );
    final path = result?.files.single.path;
    if (path != null && mounted) {
      setState(() {
        targetPath = path;
        targetKind = 'File';
        report = null;
        error = null;
        status = 'File selected. Start the scan when ready.';
      });
    }
  }

  Future<void> startScan() async {
    final target = targetPath;
    if (target == null || scanning) return;
    setState(() {
      scanning = true;
      report = null;
      error = null;
      status = 'Scanning locally with ClamAV…';
    });

    try {
      // Process.start passes arguments directly; no shell is involved.
      final process = await Process.start('clamscan', [
        '--infected',
        '--no-summary',
        '--recursive',
        '--alert-exceeds-max',
        '--max-filesize=100M',
        '--max-scansize=500M',
        '--max-files=10000',
        '--max-scantime=600000',
        target,
      ]);
      final stdoutFuture = process.stdout.transform(systemEncoding.decoder).join();
      final stderrFuture = process.stderr.transform(systemEncoding.decoder).join();
      int exitCode;
      try {
        exitCode = await process.exitCode.timeout(const Duration(minutes: 10, seconds: 15));
      } on TimeoutException {
        process.kill();
        await process.exitCode;
        throw Exception('Scan stopped after the 10-minute safety limit.');
      }
      final output = (await stdoutFuture) + (await stderrFuture);
      if (exitCode != 0 && exitCode != 1) {
        throw Exception('ClamAV exited with code $exitCode. Check that its signature database is installed and current. $output');
      }

      final detections = <Map<String, String>>[];
      final limits = <Map<String, String>>[];
      for (final line in output.split(RegExp(r'\r?\n'))) {
        if (!line.endsWith(' FOUND') || !line.contains(': ')) continue;
        final split = line.lastIndexOf(': ');
        final item = {
          'path': line.substring(0, split),
          'signature': line.substring(split + 2, line.length - ' FOUND'.length),
        };
        if (item['signature'] == 'Heuristics.Limits.Exceeded') {
          limits.add(item);
        } else {
          detections.add(item);
        }
      }

      final scanStatus = detections.isNotEmpty
          ? 'threats_detected'
          : limits.isNotEmpty
              ? 'scan_incomplete'
              : 'no_threats_detected';
      final result = <String, dynamic>{
        'product': 'AEGIS Windows local scanner',
        'engine': 'ClamAV',
        'engine_exit_code': exitCode,
        'scanned_path': target,
        'completed_at': DateTime.now().toUtc().toIso8601String(),
        'status': scanStatus,
        'detections': detections,
        'detection_count': detections.length,
        'limits_exceeded': limits,
        'limits_exceeded_count': limits.length,
        'limits': {
          'max_file_size': '100M',
          'max_container_scan_size': '500M',
          'max_files_per_container': '10000',
          'max_engine_scan_time_ms': 600000,
        },
        'remediation': 'none',
        'note': 'No detection does not prove files are safe. A scan_incomplete result means at least one item exceeded a configured limit.',
      };
      if (mounted) {
        setState(() {
          report = result;
          status = scanStatus == 'threats_detected'
              ? 'ClamAV reported potential threats. Review the signatures below.'
              : scanStatus == 'scan_incomplete'
                  ? 'Some content exceeded scan limits. This scan is incomplete.'
                  : 'ClamAV reported no detections for this scan.';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          error = e.toString().replaceFirst('Exception: ', '');
          status = 'Scan could not complete.';
        });
      }
    } finally {
      if (mounted) setState(() => scanning = false);
    }
  }

  Future<void> saveReport() async {
    final current = report;
    if (current == null) return;
    final path = await FilePicker.platform.saveFile(
      dialogTitle: 'Save AEGIS scan report',
      fileName: 'aegis-scan-report.json',
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (path == null) return;
    try {
      await File(path).writeAsString(
        const JsonEncoder.withIndent('  ').convert(current),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Scan report saved.')),
        );
      }
    } catch (e) {
      if (mounted) setState(() => error = 'Could not save report: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final detections = (report?['detections'] as List?) ?? const [];
    final limits = (report?['limits_exceeded'] as List?) ?? const [];
    return Scaffold(
      appBar: AppBar(title: const Text('Local malware scan')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'On-demand Windows scan. AEGIS uses the ClamAV engine installed on this PC. It does not delete, quarantine, repair, or upload files. Keep Windows Security or other endpoint protection enabled.',
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(status, style: Theme.of(context).textTheme.titleMedium),
          if (targetPath != null) ...[
            const SizedBox(height: 8),
            Text('$targetKind: $targetPath'),
          ],
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              OutlinedButton.icon(
                onPressed: scanning ? null : chooseFolder,
                icon: const Icon(Icons.folder_open),
                label: const Text('Choose folder'),
              ),
              OutlinedButton.icon(
                onPressed: scanning ? null : chooseFile,
                icon: const Icon(Icons.insert_drive_file_outlined),
                label: const Text('Choose file'),
              ),
              FilledButton.icon(
                onPressed: scanning || targetPath == null ? null : startScan,
                icon: const Icon(Icons.shield_outlined),
                label: const Text('Start scan'),
              ),
            ],
          ),
          if (scanning) ...[
            const SizedBox(height: 16),
            const LinearProgressIndicator(),
          ],
          if (error != null) ...[
            const SizedBox(height: 16),
            Text(error!, style: const TextStyle(color: Colors.orangeAccent)),
            const Text('Check that ClamAV is installed, clamscan is on PATH, and signatures are updated.'),
          ],
          if (report != null) ...[
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Result: ${report!['status']}', style: Theme.of(context).textTheme.titleLarge),
                    Text('Potential detections: ${report!['detection_count']}'),
                    Text('Limit warnings: ${report!['limits_exceeded_count']}'),
                    const SizedBox(height: 10),
                    if (detections.isNotEmpty) ...[
                      const Text('Potential detections', style: TextStyle(fontWeight: FontWeight.bold)),
                      for (final item in detections)
                        ListTile(
                          dense: true,
                          leading: const Icon(Icons.warning_amber, color: Colors.orangeAccent),
                          title: Text(item['signature'] ?? 'Detection'),
                          subtitle: Text(item['path'] ?? ''),
                        ),
                    ],
                    if (limits.isNotEmpty) ...[
                      const Text('Incomplete scan warnings', style: TextStyle(fontWeight: FontWeight.bold)),
                      for (final item in limits)
                        ListTile(
                          dense: true,
                          leading: const Icon(Icons.info_outline),
                          title: const Text('ClamAV scan limit exceeded'),
                          subtitle: Text(item['path'] ?? ''),
                        ),
                    ],
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: saveReport,
                      icon: const Icon(Icons.save_alt),
                      label: const Text('Save JSON report'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'A clean result is not a guarantee that files are safe. Files or archive contents beyond the configured limits may not be fully inspected. Review detections before taking any action.',
              style: TextStyle(color: Colors.white70),
            ),
          ],
        ],
      ),
    );
  }
}
