// Runs the PIN hash benchmark on a phone and shows the results.
//
// Use a profile build: debug builds are many times slower and say nothing
// about real check times.
//   flutter run --profile -t benchmark/pin_hash_benchmark.dart
// Each line is also printed to the `flutter run` console, prefixed with
// "PINBENCH", so it can be copied from there.
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:stock_mobile/core/auth/pin_vault.dart';

import 'pin_hash_core.dart';

void main() => runApp(const MaterialApp(home: _BenchmarkScreen()));

class _BenchmarkScreen extends StatefulWidget {
  const _BenchmarkScreen();

  @override
  State<_BenchmarkScreen> createState() => _BenchmarkScreenState();
}

class _BenchmarkScreenState extends State<_BenchmarkScreen> {
  final _lines = <String>[];
  bool _running = false;

  Future<void> _run() async {
    setState(() {
      _lines.clear();
      _running = true;
    });
    // Let the "running" frame draw before the work blocks this isolate.
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await runBenchmark(
      calibrate: PinVault.calibrate,
      log: (line) {
        debugPrint('PINBENCH $line');
        if (mounted) setState(() => _lines.add(line));
      },
    );
    if (mounted) setState(() => _running = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('PIN hash benchmark'),
      actions: [
        IconButton(
          icon: const Icon(Icons.copy),
          tooltip: 'Copy results',
          onPressed: _lines.isEmpty ? null : () => Clipboard.setData(ClipboardData(text: _lines.join('\n'))),
        ),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (!kProfileMode && !kReleaseMode)
          const Text('Debug build: times are meaningless. Run with --profile.', style: TextStyle(color: Colors.red)),
        FilledButton(onPressed: _running ? null : _run, child: Text(_running ? 'Running… (a minute or two)' : 'Run')),
        const SizedBox(height: 16),
        SelectableText(_lines.join('\n'), style: const TextStyle(fontFamily: 'monospace', fontSize: 11)),
      ],
    ),
  );
}
