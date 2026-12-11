import 'package:lumen/core/clock.dart';

/// A controllable [Clock] for exercising deadline/timer logic without real
/// delays (section 3.3: "tests can simulate an exam ending").
class FakeClock implements Clock {
  FakeClock(this._now);

  DateTime _now;

  @override
  DateTime now() => _now;

  void set(DateTime value) => _now = value;
  void advance(Duration by) => _now = _now.add(by);
}
