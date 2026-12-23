import '../../../core/data/models/day_hours.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/formatters.dart';

String openingHoursText(List<DayHours> week, AppStrings t, AppFormatters fmt) {
  if (week.isEmpty) return t.notSet;
  final groups = <List<DayHours>>[];
  for (final day in week) {
    if (groups.isNotEmpty && groups.last.last.sameTimes(day)) {
      groups.last.add(day);
    } else {
      groups.add([day]);
    }
  }
  String times(DayHours day) => day.isOpen
      ? '${fmt.time(day.start!)} – ${fmt.time(day.end!)}'
      : t.closedDay;
  if (groups.length == 1 && week.length == DateTime.daysPerWeek) {
    return week.first.isOpen
        ? '${t.everyDay} ${times(week.first)}'
        : t.closedDay;
  }
  return [
    for (final days in groups)
      [
        days.length == 1
            ? fmt.weekdayName(days.first.weekday)
            : t.dayRange(
                a: fmt.weekdayName(days.first.weekday),
                b: fmt.weekdayName(days.last.weekday),
              ),
        times(days.first),
      ].join(' '),
  ].join(fmt.listSeparator);
}
