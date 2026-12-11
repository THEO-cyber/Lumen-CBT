/// Abstraction over "now", per ADR: all time comes from a single service so
/// exam-expiry logic is provable in tests and immune to the student's local
/// clock (section 7.3 "Student changes the computer clock").
///
/// Always returns UTC instants; persisted timestamps are UTC throughout.
abstract class Clock {
  DateTime now();
}

class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now().toUtc();
}
