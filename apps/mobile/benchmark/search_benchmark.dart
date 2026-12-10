// Runs the product search benchmark on a phone (slice 3 criterion 8) and
// shows the results.
//
// Use a profile build on the low-end phone: debug builds are many times
// slower and say nothing about real search times.
//   flutter run --profile -t benchmark/search_benchmark.dart
// Each line is also printed to the `flutter run` console, prefixed with
// "SEARCHBENCH", so it can be copied from there. It uses its own database
// file ("search_bench"), never the app's, and empties it after each run.
import 'package:drift/drift.dart' show Value;
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:stock_mobile/core/db/app_database.dart';

import 'search_core.dart';

void main() => runApp(const MaterialApp(home: _BenchmarkScreen()));

class _BenchmarkScreen extends StatefulWidget {
  const _BenchmarkScreen();

  @override
  State<_BenchmarkScreen> createState() => _BenchmarkScreenState();
}

class _BenchmarkScreenState extends State<_BenchmarkScreen> {
  final _lines = <String>[];
  bool _running = false;

  void _log(String line) {
    debugPrint('SEARCHBENCH $line');
    if (mounted) setState(() => _lines.add(line));
  }

  Future<void> _run() async {
    setState(() {
      _lines.clear();
      _running = true;
    });
    final db = AppDatabase(driftDatabase(name: 'search_bench'));
    try {
      await db.delete(db.cachedBusinesses).go();
      await db.into(db.cachedBusinesses).insert(CachedBusinessesCompanion.insert(id: 'bench', name: 'Bench', phone: const Value(null)));
      final seed = Stopwatch()..start();
      await seedCatalog(db, 'bench');
      _log('Saved 5,000 products in ${seed.elapsedMilliseconds} ms');
      await runSearchBenchmark(db, 'bench', log: _log);
    } finally {
      await db.delete(db.cachedBusinesses).go();
      await db.close();
      if (mounted) setState(() => _running = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Product search benchmark'),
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
        FilledButton(onPressed: _running ? null : _run, child: Text(_running ? 'Running…' : 'Run')),
        const SizedBox(height: 16),
        for (final line in _lines) Text(line),
      ],
    ),
  );
}
