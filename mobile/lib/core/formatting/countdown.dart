/// [seconds] as minutes and seconds, such as 1:05, for a countdown (FR-6).
String countdownOf(int seconds) =>
    '${seconds ~/ Duration.secondsPerMinute}:'
    '${(seconds % Duration.secondsPerMinute).toString().padLeft(2, '0')}';
