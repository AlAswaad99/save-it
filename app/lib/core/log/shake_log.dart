import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:save_it/core/log/file_log.dart';
import 'package:sensors_plus/sensors_plus.dart';

/// Two sharp movements within a short gap count as a shake.
class ShakeGate {
  int _peaks = 0;
  DateTime _lastPeak = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _lastExport = DateTime.fromMillisecondsSinceEpoch(0);

  bool sample(double x, double y, double z, DateTime now) {
    final magnitude = math.sqrt(x * x + y * y + z * z);
    if (magnitude < 15) {
      return false;
    }
    if (now.difference(_lastPeak) > const Duration(milliseconds: 800)) {
      _peaks = 0;
    }
    if (now.difference(_lastPeak) < const Duration(milliseconds: 200)) {
      return false;
    }
    _lastPeak = now;
    _peaks += 1;
    if (_peaks < 2) {
      return false;
    }
    _peaks = 0;
    if (now.difference(_lastExport) < const Duration(seconds: 3)) {
      return false;
    }
    _lastExport = now;
    return true;
  }
}

/// Shares the device log when the phone is shaken. Idle unless [enabled].
class ShakeLogShare extends StatefulWidget {
  const ShakeLogShare({required this.enabled, required this.child, super.key});

  final bool enabled;
  final Widget child;

  @override
  State<ShakeLogShare> createState() => _ShakeLogShareState();
}

class _ShakeLogShareState extends State<ShakeLogShare> {
  final _gate = ShakeGate();
  StreamSubscription<UserAccelerometerEvent>? _events;
  var _sharing = false;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  @override
  void didUpdateWidget(ShakeLogShare oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled != widget.enabled) {
      _listen();
    }
  }

  void _listen() {
    unawaited(_events?.cancel());
    _events = null;
    if (!widget.enabled || FileLog.active == null) {
      return;
    }
    _events = userAccelerometerEventStream().listen(
      (event) {
        if (!_gate.sample(event.x, event.y, event.z, DateTime.now())) {
          return;
        }
        if (_sharing) {
          return;
        }
        _sharing = true;
        FileLog.record('shake export');
        unawaited(
          shareFileLog().whenComplete(() {
            _sharing = false;
          }),
        );
      },
      onError: (Object error) {
        FileLog.record('shake listener $error');
      },
    );
  }

  @override
  void dispose() {
    unawaited(_events?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
