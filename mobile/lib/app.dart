import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/l10n/generated/app_localizations.dart';
import 'package:safetysystem/core/l10n/l10n.dart';
import 'package:safetysystem/core/l10n/language_controller.dart';
import 'package:safetysystem/core/routing/app_router.dart';

/// The PINGO app: its screens, navigation and language (UI-6). Urdu lays every
/// screen out right to left.
// TODO(F2): the theme from the design tokens.
class PingoApp extends ConsumerWidget {
  const PingoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    routerConfig: ref.watch(routerProvider),
    locale: ref.watch(languageProvider)?.locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    onGenerateTitle: (context) => context.l10n.appTitle,
  );
}
