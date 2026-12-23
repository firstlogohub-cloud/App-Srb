class DayHours {
  const DayHours.open(this.weekday, DateTime this.start, DateTime this.end);

  const DayHours.closed(this.weekday) : start = null, end = null;

  final int weekday;
  final DateTime? start;
  final DateTime? end;

  bool get isOpen => start != null && end != null;

  bool sameTimes(DayHours other) => start == other.start && end == other.end;
}
