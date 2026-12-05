import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/core/routing/app_router.dart';

/// The PINGO app: its screens and navigation.
// TODO(F2): the theme from the design tokens.
// TODO(F3): the title and every other text from the localization files.
class PingoApp extends ConsumerWidget {
  const PingoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      MaterialApp.router(routerConfig: ref.watch(routerProvider));
}
