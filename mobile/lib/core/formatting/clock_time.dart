import 'package:material_ui/material_ui.dart';

/// [time] as the phone shows a time of day, in its language and its 12- or
/// 24-hour setting, such as "10:31 PM".
String clockTimeOf(BuildContext context, DateTime time) =>
    MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay.fromDateTime(time.toLocal()),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
