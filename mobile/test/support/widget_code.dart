import 'dart:io';

/// Widget code: the app itself, every screen and the shared widgets.
const _widgetFiles = ['lib/app.dart'];
const _widgetFolders = ['/presentation/', 'lib/core/widgets/'];

final _blockComment = RegExp(r'/\*[\s\S]*?\*/');

/// The app's widget code files.
List<File> widgetCode() {
  final files = Directory('lib').listSync(recursive: true).whereType<File>();
  return files.where((file) {
    final path = file.path.replaceAll(r'\', '/');
    return path.endsWith('.dart') &&
        (_widgetFiles.contains(path) || _widgetFolders.any(path.contains));
  }).toList();
}

/// The numbers (from 1) of the lines of [source] where [matches] finds
/// something in the code itself, outside comments.
List<int> linesWhere(String source, bool Function(String code) matches) {
  final withoutBlockComments = source.replaceAllMapped(
    _blockComment,
    (comment) => '\n' * '\n'.allMatches(comment[0]!).length,
  );
  final lines = withoutBlockComments.split('\n');
  return [
    for (var index = 0; index < lines.length; index++)
      if (matches(lines[index].split('//').first.trim())) index + 1,
  ];
}

/// Every `file:line` of the widget code where [matches] finds something.
List<String> findInWidgetCode(bool Function(String code) matches) => [
  for (final file in widgetCode())
    for (final line in linesWhere(file.readAsStringSync(), matches))
      '${file.path}:$line',
];
