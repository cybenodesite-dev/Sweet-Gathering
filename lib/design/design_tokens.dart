import 'package:flutter/material.dart';

import 'seasonal_theme.dart';
import 'vector_icons.dart';

/// Central design tokens for «اللمة الحلوة».
///
/// Seasonal colors live in `seasonal_theme.dart`; geometry, typography,
/// motion and breakpoints live here so screens do not invent one-off values.
abstract final class GatheringTokens {
  // Spacing scale (logical pixels).
  static const space2 = 2.0;
  static const space4 = 4.0;
  static const space8 = 8.0;
  static const space12 = 12.0;
  static const space16 = 16.0;
  static const space20 = 20.0;
  static const space24 = 24.0;
  static const space32 = 32.0;

  // Radius scale. Arch tops use the larger values intentionally.
  static const radiusSmall = 12.0;
  static const radiusMedium = 16.0;
  static const radiusLarge = 22.0;
  static const radiusCard = 28.0;
  static const radiusArch = 72.0;
  static const radiusPill = 999.0;

  // Borders and elevation.
  static const borderWidth = 1.0;
  static const focusBorderWidth = 1.6;
  static List<BoxShadow> cardShadow(Color color) => [
        BoxShadow(
          color: color.withValues(alpha: 0.07),
          blurRadius: 22,
          offset: const Offset(0, 10),
        ),
      ];
  static List<BoxShadow> floatingShadow(Color color) => [
        BoxShadow(
          color: color.withValues(alpha: 0.24),
          blurRadius: 24,
          offset: const Offset(0, 12),
        ),
      ];

  // Typography scale. Android Arabic system font is deliberate; see README.
  static const fontCaption = 11.5;
  static const fontSmall = 12.5;
  static const fontBody = 14.5;
  static const fontTitle = 20.0;
  static const fontHeadline = 27.0;
  static const fontDisplay = 40.0;
  static const lineHeightBody = 1.6;
  static const lineHeightTitle = 1.3;

  // Responsive breakpoints and content measure.
  static const breakpointTablet = 700.0;
  static const breakpointLargeTablet = 1024.0;
  static const contentMaxWidth = 780.0;
  static const adminMaxWidth = 920.0;

  // Motion. Decorative seasonal art is static; only navigation/selection
  // transitions move, and every duration collapses under reduced motion.
  static const motionFast = Duration(milliseconds: 140);
  static const motionStandard = Duration(milliseconds: 200);
  static const motionPage = Duration(milliseconds: 220);
  static const motionCurve = Curves.easeOutCubic;

  static Duration motion(BuildContext context, Duration duration) {
    return MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : duration;
  }

  static bool isTablet(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= breakpointTablet;

  static int albumColumns(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= breakpointLargeTablet) return 4;
    if (width >= breakpointTablet) return 3;
    return 2;
  }

  static int adminStatColumns(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= breakpointLargeTablet) return 3;
    return 2;
  }
}

/// Constrains reading width on tablets while remaining full-bleed on phones.
class GatheringContentWidth extends StatelessWidget {
  const GatheringContentWidth({
    super.key,
    required this.child,
    this.maxWidth = GatheringTokens.contentMaxWidth,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

enum GatheringViewState { loading, empty, error, success }

/// Shared state surface for loading/empty/error/success. Screens keep their
/// domain-specific empty states, but new async surfaces should use this so
/// every component covers the same four states consistently.
class GatheringStateView extends StatelessWidget {
  const GatheringStateView({
    super.key,
    required this.state,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
  });

  final GatheringViewState state;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;
    final icon = switch (state) {
      GatheringViewState.loading => GatheringIcon.clock,
      GatheringViewState.empty => GatheringIcon.album,
      GatheringViewState.error => GatheringIcon.rejected,
      GatheringViewState.success => GatheringIcon.approved,
    };
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(GatheringTokens.space32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (state == GatheringViewState.loading)
              const CircularProgressIndicator()
            else
              VectorIcon(icon, size: 46, color: palette.primary, filled: true),
            const SizedBox(height: GatheringTokens.space16),
            Text(title, style: theme.textTheme.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: GatheringTokens.space8),
            Text(body, style: theme.textTheme.bodySmall, textAlign: TextAlign.center),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: GatheringTokens.space16),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
