/// The current time, behind an interface so tests can fix it.
abstract interface class Clock {
  /// Now, in UTC (CLAUDE.md §4.13).
  DateTime now();
}

final class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now().toUtc();
}
