/// What the ongoing notification of one of the app's background services
/// says, in the user's language: Android shows it from the platform code,
/// which has no texts of its own. Power-button SOS (D-037) and location in
/// the background (D-043) each send one.
final class OngoingNotice {
  const OngoingNotice({
    required this.title,
    required this.text,
    required this.channelName,
    required this.channelDescription,
  });

  final String title;
  final String text;
  final String channelName;
  final String channelDescription;

  /// The notice as the platform code reads it, by [OngoingNoticeArgument].
  Map<String, String> get arguments => {
    OngoingNoticeArgument.title: title,
    OngoingNoticeArgument.text: text,
    OngoingNoticeArgument.channelName: channelName,
    OngoingNoticeArgument.channelDescription: channelDescription,
  };

  @override
  bool operator ==(Object other) =>
      other is OngoingNotice &&
      other.title == title &&
      other.text == text &&
      other.channelName == channelName &&
      other.channelDescription == channelDescription;

  @override
  int get hashCode => Object.hash(title, text, channelName, channelDescription);
}

/// The arguments that carry an [OngoingNotice] to the platform code.
abstract final class OngoingNoticeArgument {
  static const title = 'title';
  static const text = 'text';
  static const channelName = 'channelName';
  static const channelDescription = 'channelDescription';
}
