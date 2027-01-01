import 'package:flutter/material.dart';

import '../design/seasonal_theme.dart';
import '../design/vector_icons.dart';
import '../models/models.dart';

export '../design/seasonal_theme.dart';
export '../design/vector_icons.dart';

/// Legacy names kept only for small compatibility points. New UI should use
/// [GatheringPalette] from context so Ramadan/Eid themes change everywhere.
class AppColors {
  static const ink = Color(0xFF1D2A28);
  static const primary = Color(0xFF14524A);
  static const accent = Color(0xFFB98A44);
  static const rose = Color(0xFF9A4054);
  static const background = Color(0xFFF7F1E7);
  static const muted = Color(0xFF6B716C);
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 52, this.onDark = false});

  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: onDark
              ? [
                  Colors.white.withValues(alpha: 0.22),
                  Colors.white.withValues(alpha: 0.08)
                ]
              : [palette.primary, palette.primaryDark],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(size * 0.34),
        border: Border.all(
          color: onDark
              ? Colors.white.withValues(alpha: 0.38)
              : palette.accent.withValues(alpha: 0.45),
        ),
        boxShadow: [
          BoxShadow(
            color: palette.primaryDark.withValues(alpha: 0.22),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: EdgeInsets.all(size * 0.14),
      child: VectorIcon(
        GatheringIcon.logo,
        size: size * 0.72,
        color: onDark ? Colors.white : palette.accent,
        filled: true,
        strokeWidth: 1.8,
      ),
    );
  }
}

/// Demo avatar backed by a photographic crop. Approved profile photos use
/// the same circular treatment after account media is connected.
class AvatarBubble extends StatelessWidget {
  const AvatarBubble({
    super.key,
    required this.name,
    this.size = 46,
    this.seed = 0,
    this.ring = true,
    this.photoUrl = '',
  });

  final String name;
  final double size;
  final int seed;
  final bool ring;
  final String photoUrl;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final alignments = <Alignment>[
      const Alignment(-0.45, -0.15),
      const Alignment(0.35, -0.25),
      const Alignment(0.15, -0.35),
      const Alignment(-0.25, -0.30),
    ];
    return Semantics(
      label: name,
      image: true,
      child: Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(ring ? 2.2 : 0),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: [palette.accent, palette.rose, palette.primary],
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
          ),
          boxShadow: [
            BoxShadow(
              color: palette.primaryDark.withValues(alpha: 0.16),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipOval(
          child: photoUrl.isNotEmpty ? Image.network(photoUrl, fit: BoxFit.cover, cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).ceil(), errorBuilder: (context,error,stackTrace)=>Image.asset(palette.photoForSeed(seed), fit: BoxFit.cover)) : Image.asset(
            palette.photoForSeed(seed),
            fit: BoxFit.cover,
            alignment: alignments[seed.abs() % alignments.length],
            filterQuality: FilterQuality.medium,
            // Decode near the displayed size: a 46dp avatar must not hold a
            // full-resolution photograph in memory for every list row.
            cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).ceil(),
            errorBuilder: (context, error, stackTrace) => ColoredBox(
              color: palette.surfaceSoft,
              child: Center(
                child: Text(
                  name.trim().isEmpty ? '؟' : name.trim()[0],
                  style: TextStyle(
                    color: palette.primary,
                    fontSize: size * 0.42,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Photographic media surface for approved posts and albums.
///
/// Bundled editorial photographs keep the review build visually real. When
/// Firebase/Worker media is connected, the approved remote image/video poster
/// replaces the asset without changing card geometry or interactions.
class MediaArtwork extends StatelessWidget {
  const MediaArtwork({
    super.key,
    required this.post,
    this.height = 270,
    this.compact = false,
    this.showLabel = true,
  });

  final GatheringPost post;
  final double height;
  final bool compact;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final asset = palette.isSeasonal
        ? palette.heroAsset
        : palette.photoForSeed(post.colorSeed);
    final decodeWidth = (MediaQuery.sizeOf(context).width *
            MediaQuery.devicePixelRatioOf(context))
        .round()
        .clamp(480, 1080);
    return ClipRRect(
      borderRadius: BorderRadius.circular(compact ? 20 : 26),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            post.imageUrls.isNotEmpty ? Image.network(post.imageUrls.first, fit: BoxFit.cover, cacheWidth: decodeWidth, errorBuilder: (context,error,stackTrace)=>Image.asset(asset, fit: BoxFit.cover, cacheWidth: decodeWidth)) : Image.asset(
              asset,
              fit: BoxFit.cover,
              alignment: Alignment(0, post.colorSeed.isEven ? -0.18 : 0.08),
              filterQuality: FilterQuality.medium,
              cacheWidth: decodeWidth,
              errorBuilder: (context, error, stackTrace) => DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [palette.heroStart, palette.heroEnd],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                ),
                child: Center(
                  child: VectorIcon(
                    GatheringIcon.image,
                    size: 44,
                    color: palette.onHero.withValues(alpha: 0.75),
                  ),
                ),
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.transparent, Color(0x66000000)],
                  begin: Alignment.center,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
            Positioned(
              top: 12,
              right: 12,
              child: _MediaBadge(
                icon: post.mediaKind == 'video'
                    ? GatheringIcon.video
                    : GatheringIcon.image,
                label: post.mediaKind == 'video' ? 'فيديو' : 'صورة',
              ),
            ),
            if (post.mediaKind == 'video')
              Center(
                child: Container(
                  width: compact ? 54 : 68,
                  height: compact ? 54 : 68,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.34),
                    shape: BoxShape.circle,
                    border:
                        Border.all(color: Colors.white.withValues(alpha: 0.72)),
                  ),
                  child: const VectorIcon(
                    GatheringIcon.play,
                    color: Colors.white,
                    size: 36,
                    filled: true,
                  ),
                ),
              ),
            if (showLabel && !compact)
              Positioned(
                right: 14,
                bottom: 13,
                left: 14,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.38),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.28)),
                    ),
                    child: Text(
                      post.mediaLabel,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MediaBadge extends StatelessWidget {
  const _MediaBadge({required this.icon, required this.label});

  final GatheringIcon icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.36),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          VectorIcon(icon, size: 15, color: Colors.white),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle({
    super.key,
    required this.title,
    this.subtitle,
    this.action,
    this.icon,
  });

  final String title;
  final String? subtitle;
  final Widget? action;
  final GatheringIcon? icon;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (icon != null) ...[
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: palette.accentSoft,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: palette.border),
            ),
            child: VectorIcon(icon!, size: 21, color: palette.primary),
          ),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: palette.ink,
                  height: 1.25,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(subtitle!,
                    style: TextStyle(color: palette.muted, height: 1.45)),
              ],
            ],
          ),
        ),
        if (action != null) action!,
      ],
    );
  }
}

class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
  });

  final String label;
  final GatheringIcon icon;
  final Color color;

  factory StatusPill.pending(BuildContext context) {
    final palette = context.palette;
    return StatusPill(
      label: 'قيد المراجعة',
      icon: GatheringIcon.pending,
      color: palette.warning,
    );
  }

  factory StatusPill.approved(BuildContext context) {
    final palette = context.palette;
    return StatusPill(
      label: 'معتمد',
      icon: GatheringIcon.approved,
      color: palette.success,
    );
  }

  factory StatusPill.rejected(BuildContext context) {
    final palette = context.palette;
    return StatusPill(
      label: 'مرفوض',
      icon: GatheringIcon.rejected,
      color: palette.danger,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.38)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          VectorIcon(icon, size: 15, color: color),
          const SizedBox(width: 5),
          Text(label,
              style: TextStyle(
                  color: color, fontSize: 11.5, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class RolePill extends StatelessWidget {
  const RolePill({super.key, required this.role});

  final UserRole role;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = switch (role) {
      UserRole.admin => palette.accent,
      UserRole.publisher => palette.success,
      UserRole.member => palette.primary,
      UserRole.visitor => palette.muted,
    };
    return StatusPill(
        label: role.label, icon: GatheringIcon.role, color: color);
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
  });

  final GatheringIcon icon;
  final String title;
  final String body;

  /// Optional recovery/next step so an empty screen is never a dead end.
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(42),
                  topRight: const Radius.circular(42),
                  bottomLeft: const Radius.circular(24),
                  bottomRight: const Radius.circular(24),
                ),
                border: Border.all(color: palette.border),
              ),
              child: VectorIcon(icon, size: 40, color: palette.primary),
            ),
            const SizedBox(height: 16),
            Text(title,
                style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: palette.ink)),
            const SizedBox(height: 7),
            Text(body,
                textAlign: TextAlign.center,
                style: TextStyle(color: palette.muted, height: 1.55)),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 18),
              FilledButton(
                onPressed: onAction,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                ),
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class SeasonSelector extends StatelessWidget {
  const SeasonSelector({
    super.key,
    required this.mode,
    required this.season,
    required this.onChanged,
    this.compact = false,
  });

  final SeasonalMode mode;
  final GatheringSeason season;
  final ValueChanged<SeasonalMode> onChanged;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: palette.accentSoft,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: VectorIcon(GatheringIcon.spark,
                    size: 23, color: palette.primary),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('الثيم الموسمي',
                        style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                            color: palette.ink)),
                    Text('الحالي: ${season.label} • ${season.greeting}',
                        style: TextStyle(color: palette.muted, fontSize: 12.5)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(borderRadius: BorderRadius.circular(18), child: Container(height: 150, decoration: BoxDecoration(gradient: LinearGradient(colors:[palette.heroStart,palette.heroEnd],begin:Alignment.topRight,end:Alignment.bottomLeft)), child: Stack(fit:StackFit.expand,children:[SeasonalDecoration(palette:palette,opacity:.95),Align(alignment:Alignment.bottomCenter,child:Padding(padding:const EdgeInsets.all(12),child:Text(season.greeting,style:TextStyle(color:palette.onHero,fontSize:18,fontWeight:FontWeight.w800))))]))),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final value in SeasonalMode.values)
                ChoiceChip(
                  label: Text(value.label),
                  selected: mode == value,
                  onSelected: (_) => onChanged(value),
                  avatar: VectorIcon(
                    switch (value) {
                      SeasonalMode.auto => GatheringIcon.clock,
                      SeasonalMode.normal => GatheringIcon.home,
                      SeasonalMode.ramadan => GatheringIcon.spark,
                      SeasonalMode.eidFitr => GatheringIcon.occasion,
                      SeasonalMode.eidAdha => GatheringIcon.approved,
                    },
                    size: 16,
                    color: mode == value ? palette.onHero : palette.primary,
                  ),
                ),
            ],
          ),
          if (!compact) ...[
            const SizedBox(height: 10),
            Text(
              'التلقائي يعتمد على التاريخ الهجري التقريبي. عند اختلاف رؤية الهلال اختر الثيم يدويًا.',
              style:
                  TextStyle(color: palette.muted, fontSize: 12.5, height: 1.5),
            ),
          ],
        ],
      ),
    );
  }
}

void showAppMessage(BuildContext context, String message) {
  final palette = context.palette;
  // Replace any queued message instead of stacking stale confirmations
  // behind rapid taps (like/love/save).
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(milliseconds: 2600),
        behavior: SnackBarBehavior.floating,
        backgroundColor: palette.primaryDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
}
