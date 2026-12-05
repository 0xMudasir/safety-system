import 'package:flutter/widgets.dart';

final _spaces = RegExp(r'\s+');

/// The initials an avatar shows for [name]: the first letter of each of its
/// first two words, in capitals ("Ayesha Khan" → "AK", "Ali" → "A").
String initialsOf(String name) => name
    .trim()
    .split(_spaces)
    .where((word) => word.isNotEmpty)
    .take(2)
    .map((word) => word.characters.first.toUpperCase())
    .join();
