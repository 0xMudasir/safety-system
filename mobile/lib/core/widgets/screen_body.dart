import 'package:flutter/widgets.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';

/// A screen's content under its header, with the screen's buttons at the
/// bottom, as in the Figma. When the content and the buttons don't fit, for
/// example with a large text size or the keyboard open, they scroll together
/// instead of clipping (UI-3, UI-7).
class ScreenBody extends StatelessWidget {
  const ScreenBody({
    required this.content,
    required this.actions,
    this.contentTopPadding = AppSpacing.screen,
    this.actionsBottomPadding = AppSpacing.screen,
    super.key,
  });

  /// The content, from the top.
  final List<Widget> content;

  /// The buttons, from the top, kept at the bottom of the screen.
  final List<Widget> actions;

  /// Above the content. A screen that starts with its explanation, such as
  /// SCR-07 Before you start, starts closer to the header.
  final double contentTopPadding;

  /// Under the last action. A `PromptLink` already has room under its text,
  /// so a screen ending with one needs less.
  final double actionsBottomPadding;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: CustomScrollView(
      slivers: [
        SliverPadding(
          padding: EdgeInsetsDirectional.only(
            start: AppSpacing.screen,
            end: AppSpacing.screen,
            top: contentTopPadding,
          ),
          sliver: SliverList.list(children: content),
        ),
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: AppSpacing.screen,
              end: AppSpacing.screen,
              top: AppSpacing.screen,
              bottom: actionsBottomPadding,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: actions,
            ),
          ),
        ),
      ],
    ),
  );
}
