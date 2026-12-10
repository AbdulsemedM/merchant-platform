import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'session_providers.dart';

/// Locks the app after the business's lock time without a touch, or when it
/// comes back after being in the background that long (slice 1 spec §3.3;
/// default 5 minutes, the owner can change it).
class AutoLock extends ConsumerStatefulWidget {
  const AutoLock({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AutoLock> createState() => _AutoLockState();
}

class _AutoLockState extends ConsumerState<AutoLock> {
  Timer? _timer;
  DateTime? _hiddenAt;

  Duration get _timeout => ref.read(lockAfterProvider);
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () {
        _hiddenAt = DateTime.now();
        _timer?.cancel();
      },
      onShow: () {
        final hiddenAt = _hiddenAt;
        _hiddenAt = null;
        if (hiddenAt != null && DateTime.now().difference(hiddenAt) >= _timeout) _lock();
        _restart();
      },
    );
    _restart();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  void _restart() {
    _timer?.cancel();
    _timer = Timer(_timeout, _lock);
  }

  void _lock() => ref.read(accountsProvider.notifier).lock();

  @override
  Widget build(BuildContext context) {
    // A new lock time counts from now.
    ref.listen(lockAfterProvider, (_, _) => _restart());
    return Listener(behavior: HitTestBehavior.translucent, onPointerDown: (_) => _restart(), child: widget.child);
  }
}
