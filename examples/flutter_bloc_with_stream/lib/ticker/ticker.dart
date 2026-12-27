import 'dart:async';

/// Class which exposes a `tick` method to emit values periodically.
class Ticker {
  static const _period = Duration(seconds: 1);

  /// Emits a new `int` up to 10 every second.
  Stream<int> tick() => .periodic(_period, (x) => x).take(10);
}
