import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../design/design_tokens.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../services/supabase_storage.dart';
import '../widgets/common.dart';
import 'admin_screen.dart';
import 'profile_media_messages.dart';
import 'voice_rooms_screen.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
          children: [
            _LoginHero(state: state),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: palette.border),
                boxShadow: [
                  BoxShadow(
                    color: palette.primaryDark.withValues(alpha: 0.08),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'أهلًا بيك في اللمة',
                    style: TextStyle(
                      color: palette.ink,
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    'سجّل بجوجل عشان تتابع وتعلّق وتحفظ المنشورات وتوصلك الإشعارات.',
                    style: TextStyle(color: palette.muted, height: 1.6),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: state.signingIn ? null : state.signInWithGoogle,
                    style: FilledButton.styleFrom(
                      backgroundColor: palette.primaryDark,
                      foregroundColor: palette.onHero,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        VectorIcon(GatheringIcon.google,
                            size: 22, color: palette.accent),
                        const SizedBox(width: 10),
                        Text(state.signingIn ? 'جارٍ تسجيل الدخول…' : 'المتابعة باستخدام Google'),
                      ],
                    ),
                  ),
                  if (state.authError != null) ...[
                    const SizedBox(height: 11),
                    Text(
                      state.authError!,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: palette.danger, height: 1.5),
                    ),
                  ],
                  const SizedBox(height: 11),
                  OutlinedButton(
                    onPressed: state.continueAsVisitor,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        VectorIcon(GatheringIcon.eye,
                            size: 21, color: palette.primary),
                        const SizedBox(width: 9),
                        const Text('تصفح كزائر'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 17),
                  AnimatedBuilder(
                    animation: state,
                    builder: (context, _) {
                      final granted = state.notificationPermission ==
                          NotificationPermissionState.granted;
                      return OutlinedButton.icon(
                        onPressed: () {
                          state.requestNotificationPermission(
                              granted: !granted);
                          showAppMessage(
                            context,
                            granted
                                ? 'تم إيقاف إشعارات اللمة الحلوة.'
                                : 'تم تفعيل الإشعارات. تقدر توقفها من الإعدادات.',
                          );
                        },
                        icon: VectorIcon(GatheringIcon.bell,
                            size: 20,
                            color: granted ? palette.success : palette.primary),
                        label: Text(granted
                            ? 'الإشعارات مفعّلة - اضغط للإيقاف'
                            : 'فعّل إشعارات المناسبات والرسائل'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: palette.surfaceSoft,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: palette.border),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        VectorIcon(GatheringIcon.shield,
                            size: 20, color: palette.success),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            state.isDemo ? 'وضع احتياطي دون اتصال. سجّل دخولك لما النت يرجع.' : 'دخول آمن بحساب Google، ومنشورات الناشرين بتظهر بعد مراجعة المدير.',
                            style: TextStyle(
                              color: palette.muted,
                              fontSize: 12.5,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: const [
                Expanded(
                    child: _LoginFeature(
                        icon: GatheringIcon.occasion, label: 'مناسبات')),
                Expanded(
                    child: _LoginFeature(
                        icon: GatheringIcon.review, label: 'مراجعة آمنة')),
                Expanded(
                    child: _LoginFeature(
                        icon: GatheringIcon.saved, label: 'محفوظة')),
                Expanded(
                    child: _LoginFeature(
                        icon: GatheringIcon.bell, label: 'إشعارات')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LoginHero extends StatelessWidget {
  const _LoginHero({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      height: 500,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: palette.primaryDark,
        borderRadius: BorderRadius.circular(36),
        border: Border.all(color: palette.accent.withValues(alpha: 0.38)),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              palette.heroAsset,
              cacheWidth: 1080,
              fit: BoxFit.cover,
              alignment: const Alignment(0, -0.12),
              filterQuality: FilterQuality.high,
            ),
          ),
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0x26000000),
                    Colors.transparent,
                    Color(0xB8000000)
                  ],
                  stops: [0, 0.42, 1],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const BrandMark(size: 62, onDark: true),
                    const Spacer(),
                    _SeasonBadge(palette: palette),
                  ],
                ),
                const Spacer(),
                Text(
                  'اللمة الحلوة',
                  style: TextStyle(
                    color: palette.onHero,
                    fontSize: 46,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  palette.season.greeting,
                  style: TextStyle(
                    color: palette.accent,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'مناسباتنا وصورنا وفيديوهاتنا في مكان واحد آمن، بمراجعة المدير قبل النشر.',
                  style: TextStyle(
                    color: palette.onHero.withValues(alpha: 0.78),
                    fontSize: 15.5,
                    height: 1.65,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SeasonBadge extends StatelessWidget {
  const _SeasonBadge({required this.palette});

  final GatheringPalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: palette.onHero.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: palette.accent.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          VectorIcon(GatheringIcon.spark, size: 16, color: palette.accent),
          const SizedBox(width: 6),
          Text(
            palette.season.label,
            style: TextStyle(
              color: palette.onHero,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _LoginFeature extends StatelessWidget {
  const _LoginFeature({required this.icon, required this.label});

  final GatheringIcon icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(26),
              topRight: const Radius.circular(26),
              bottomLeft: const Radius.circular(16),
              bottomRight: const Radius.circular(16),
            ),
            border: Border.all(color: palette.border),
          ),
          child: VectorIcon(icon, size: 25, color: palette.primary),
        ),
        const SizedBox(height: 7),
        Text(label,
            style: TextStyle(
                color: palette.ink, fontSize: 12, fontWeight: FontWeight.w700)),
      ],
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.state});

  final AppState state;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final palette = context.palette;
    final pages = [
      FeedScreen(state: state),
      AlbumsScreen(
        state: state,
        onOpenAlbum: () => setState(() => index = 0),
      ),
      SavedScreen(state: state, onExplore: () => setState(() => index = 0)),
      MessagesScreen(state: state),
      ProfileScreen(state: state),
    ];

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            const BrandMark(size: 42),
            const SizedBox(width: 11),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'اللمة الحلوة',
                  style: TextStyle(
                    color: palette.ink,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  palette.season.greeting,
                  style: TextStyle(color: palette.muted, fontSize: 11.5),
                ),
              ],
            ),
          ],
        ),
        actions: [
          if (state.isAdmin)
            _HeaderIconButton(
              tooltip: 'لوحة التحكم',
              icon: GatheringIcon.dashboard,
              badge: state.pendingPosts.length + state.pendingRequests.length,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => AdminScreen(state: state)),
              ),
            ),
          _HeaderIconButton(
            tooltip: 'الإشعارات',
            icon: GatheringIcon.bell,
            badge: state.unreadNotifications,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => Scaffold(
                  backgroundColor: Colors.transparent,
                  appBar: AppBar(title: const Text('الإشعارات')),
                  body: GatheringContentWidth(
                      child: NotificationsScreen(state: state)),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      // IndexedStack keeps each tab's scroll position and state alive, so
      // switching tabs no longer throws the user back to the top.
      body: GatheringContentWidth(
        child: IndexedStack(index: index, children: pages),
      ),
      floatingActionButton: state.canPublish
          ? FloatingActionButton.extended(
              onPressed: () => _openCreatePost(context, state),
              backgroundColor: palette.primary,
              foregroundColor: palette.onHero,
              icon: VectorIcon(GatheringIcon.add,
                  size: 22, color: palette.onHero),
              label: const Text('منشور جديد',
                  style: TextStyle(fontWeight: FontWeight.w800)),
            )
          : null,
      bottomNavigationBar: _GatheringBottomNav(
        index: index,
        unreadMessages: state.unreadMessages,
        onChanged: (value) => setState(() => index = value),
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.tooltip,
    required this.icon,
    required this.badge,
    required this.onPressed,
  });

  final String tooltip;
  final GatheringIcon icon;
  final int badge;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        style: IconButton.styleFrom(
          backgroundColor: palette.surface,
          side: BorderSide(color: palette.border),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        icon: Badge(
          isLabelVisible: badge > 0,
          label: Text('$badge'),
          backgroundColor: palette.rose,
          child: VectorIcon(icon, size: 22, color: palette.primary),
        ),
      ),
    );
  }
}

class _GatheringBottomNav extends StatelessWidget {
  const _GatheringBottomNav(
      {required this.index, required this.onChanged, this.unreadMessages = 0});

  final int index;
  final ValueChanged<int> onChanged;
  final int unreadMessages;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    const items = <(GatheringIcon, String)>[
      (GatheringIcon.home, 'الرئيسية'),
      (GatheringIcon.album, 'الألبومات'),
      (GatheringIcon.saved, 'المحفوظة'),
      (GatheringIcon.message, 'الرسائل'),
      (GatheringIcon.profile, 'حسابي'),
    ];
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 6, 16, 14),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: palette.surface.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: palette.border),
          boxShadow: [
            BoxShadow(
              color: palette.primaryDark.withValues(alpha: 0.18),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: Semantics(
                  container: true,
                  button: true,
                  selected: index == i,
                  label: i == 3 && unreadMessages > 0
                      ? '${items[i].$2}، $unreadMessages غير مقروءة'
                      : items[i].$2,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => onChanged(i),
                    child: ExcludeSemantics(
                      child: AnimatedContainer(
                        duration: GatheringTokens.motion(
                            context, GatheringTokens.motionStandard),
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        decoration: BoxDecoration(
                          color: index == i
                              ? palette.accent.withValues(alpha: 0.20)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Badge(
                              isLabelVisible: i == 3 && unreadMessages > 0,
                              label: Text('$unreadMessages'),
                              backgroundColor: palette.rose,
                              child: VectorIcon(
                                items[i].$1,
                                size: 23,
                                filled: index == i,
                                color: index == i
                                    ? palette.primary
                                    : palette.muted,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              items[i].$2,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                // Labels sit on the light nav surface, so they
                                // use ink-family colors. onHero (cream) here
                                // made them nearly invisible in light themes.
                                color: index == i
                                    ? palette.primary
                                    : palette.muted,
                                fontSize: 11,
                                fontWeight: index == i
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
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

bool _requireMember(BuildContext context, AppState state) {
  if (state.currentUser?.role != UserRole.visitor) return true;
  showAppMessage(context, 'سجّل دخولك بجوجل عشان تتفاعل وتحفظ المنشورات.');
  return false;
}

class FeedScreen extends StatelessWidget {
  const FeedScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final posts = state.approvedPosts;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
      children: [
        _FeedHero(state: state),
        const SizedBox(height: 22),
        SectionTitle(
          title: 'الصفحات والألبومات',
          subtitle: 'اختر مناسبة أو شوف كل المنشورات',
          icon: GatheringIcon.album,
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              ChoiceChip(
                label: const Text('الكل'),
                selected: state.selectedAlbumId == null,
                onSelected: (_) => state.selectAlbum(null),
              ),
              const SizedBox(width: 8),
              for (final album in state.albums) ...[
                ChoiceChip(
                  label: Text(album.title),
                  selected: state.selectedAlbumId == album.id,
                  onSelected: (_) => state.selectAlbum(album.id),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: Text(
                'أحدث اللحظات',
                style: TextStyle(
                  color: palette.ink,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            StatusPill(
              label: '${posts.length} منشور معتمد',
              icon: GatheringIcon.approved,
              color: palette.success,
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (posts.isEmpty)
          EmptyState(
            icon: GatheringIcon.album,
            title: 'لا توجد منشورات هنا بعد',
            body: state.selectedAlbumId == null
                ? 'عند اعتماد منشورات جديدة ستظهر في هذا القسم.'
                : 'الألبوم ده لسه فاضي. شوف كل المنشورات المعتمدة من هنا.',
            actionLabel:
                state.selectedAlbumId == null ? null : 'عرض كل المنشورات',
            onAction: state.selectedAlbumId == null
                ? null
                : () => state.selectAlbum(null),
          )
        else
          for (final post in posts) ...[
            PostCard(state: state, post: post),
            const SizedBox(height: 18),
          ],
      ],
    );
  }
}

class _FeedHero extends StatelessWidget {
  const _FeedHero({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      height: 252,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: palette.primaryDark,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: palette.accent.withValues(alpha: 0.36)),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              palette.heroAsset,
              cacheWidth: 1080,
              fit: BoxFit.cover,
              alignment: const Alignment(0, -0.20),
              filterQuality: FilterQuality.high,
            ),
          ),
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.transparent, Color(0xA6000000)],
                  begin: Alignment.center,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SeasonBadge(palette: palette),
                const Spacer(),
                Text(
                  palette.season == GatheringSeason.normal
                      ? 'أهلًا بيك في اللمة'
                      : palette.season.greeting,
                  style: TextStyle(
                    color: palette.onHero,
                    fontSize: 27,
                    fontWeight: FontWeight.w800,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  'شوف أحدث المناسبات، تابع الحبايب، واحفظ اللحظات اللي بتحبها.',
                  style: TextStyle(
                    color: palette.onHero.withValues(alpha: 0.78),
                    height: 1.55,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PostCard extends StatelessWidget {
  const PostCard({super.key, required this.state, required this.post});

  final AppState state;
  final GatheringPost post;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final author = state.userById(post.authorId);
    final album = state.albumById(post.albumId);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: palette.border),
        boxShadow: [
          BoxShadow(
            color: palette.primaryDark.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              InkWell(
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) =>
                      UserProfileScreen(state: state, userId: author.id),
                )),
                borderRadius: BorderRadius.circular(24),
                child: AvatarBubble(name: author.name, seed: author.photoSeed),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            author.name,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: palette.ink,
                              fontWeight: FontWeight.w800,
                              fontSize: 15.5,
                            ),
                          ),
                        ),
                        if (author.role == UserRole.admin ||
                            author.role == UserRole.publisher) ...[
                          const SizedBox(width: 6),
                          VectorIcon(GatheringIcon.approved,
                              size: 17, color: palette.accent, filled: true),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${album.title} • ${post.timeLabel}',
                      style: TextStyle(color: palette.muted, fontSize: 12.5),
                    ),
                  ],
                ),
              ),
              if (state.currentUser?.id != author.id)
                OutlinedButton(
                  onPressed: () {
                    if (!_requireMember(context, state)) return;
                    state.toggleFollow(author);
                  },
                  style: OutlinedButton.styleFrom(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      VectorIcon(
                        author.isFollowing
                            ? GatheringIcon.check
                            : GatheringIcon.follow,
                        size: 16,
                        color: palette.primary,
                      ),
                      const SizedBox(width: 5),
                      Text(author.isFollowing ? 'تتابعه' : 'متابعة'),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          InkWell(
            onTap: () => openPostMedia(context, state, post),
            borderRadius: BorderRadius.circular(24),
            child: MediaArtwork(post: post, height: 292),
          ),
          const SizedBox(height: 16),
          Text(
            post.title,
            style: TextStyle(
              color: palette.ink,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            post.body,
            style:
                TextStyle(color: palette.muted, height: 1.65, fontSize: 14.5),
          ),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            decoration: BoxDecoration(
              color: palette.surfaceSoft,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: palette.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _ActionButton(
                    icon: GatheringIcon.like,
                    label: 'إعجاب',
                    count: post.likes,
                    active: post.liked,
                    color: palette.primary,
                    onPressed: () {
                      if (_requireMember(context, state)) {
                        state.toggleLike(post);
                      }
                    },
                  ),
                ),
                Expanded(
                  child: _ActionButton(
                    icon: GatheringIcon.love,
                    label: 'حب',
                    count: post.loves,
                    active: post.loved,
                    color: palette.rose,
                    onPressed: () {
                      if (_requireMember(context, state)) {
                        state.toggleLove(post);
                      }
                    },
                  ),
                ),
                Expanded(
                  child: _ActionButton(
                    icon: GatheringIcon.comment,
                    label: 'تعليق',
                    count: post.comments.length,
                    color: palette.primary,
                    onPressed: () => _openComments(context, state, post),
                  ),
                ),
                Expanded(
                  child: _ActionButton(
                    icon: GatheringIcon.saved,
                    label: post.saved ? 'محفوظ' : 'حفظ',
                    active: post.saved,
                    color: palette.accent,
                    onPressed: () {
                      if (!_requireMember(context, state)) return;
                      state.toggleSaved(post);
                      showAppMessage(
                        context,
                        post.saved
                            ? 'اتشال من المحفوظة'
                            : 'اتحفظ في قسم المحفوظة',
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    required this.color,
    this.count,
    this.active = false,
  });

  final GatheringIcon icon;
  final String label;
  final VoidCallback onPressed;
  final Color color;
  final int? count;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final foreground = active ? color : palette.muted;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onPressed,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            VectorIcon(icon, size: 22, color: foreground, filled: active),
            const SizedBox(height: 4),
            Text(
              count == null ? label : '$label $count',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: foreground,
                fontSize: 11.5,
                fontWeight: active ? FontWeight.w800 : FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void _openComments(BuildContext context, AppState state, GatheringPost post) {
  final controller = TextEditingController();
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: context.palette.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (sheetContext) {
      final palette = sheetContext.palette;
      return AnimatedBuilder(
        animation: state,
        builder: (context, _) {
          final current = state.posts
              .firstWhere((p) => p.id == post.id, orElse: () => post);
          return Padding(
            padding: EdgeInsets.fromLTRB(
              18,
              4,
              18,
              MediaQuery.of(sheetContext).viewInsets.bottom + 18,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    VectorIcon(GatheringIcon.comment,
                        size: 24, color: palette.primary),
                    const SizedBox(width: 9),
                    Text(
                      'التعليقات',
                      style: TextStyle(
                        color: palette.ink,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (current.comments.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    child: Text(
                      'لا توجد تعليقات بعد. كن أول من يعلّق.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: palette.muted),
                    ),
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 330),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: current.comments.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, i) {
                        final comment = current.comments[i];
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AvatarBubble(
                                name: comment.author, size: 38, seed: i + 1),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: palette.surfaceSoft,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: palette.border),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(comment.author,
                                        style: TextStyle(
                                            color: palette.ink,
                                            fontWeight: FontWeight.w800)),
                                    const SizedBox(height: 3),
                                    Text(comment.text,
                                        style: TextStyle(color: palette.ink)),
                                    const SizedBox(height: 4),
                                    Text(comment.timeLabel,
                                        style: TextStyle(
                                            fontSize: 11.5,
                                            color: palette.muted)),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: controller,
                        minLines: 1,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          hintText: 'اكتب تعليقك…',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    IconButton.filled(
                      onPressed: () {
                        if (!_requireMember(sheetContext, state)) return;
                        state.addComment(current, controller.text);
                        controller.clear();
                      },
                      style: IconButton.styleFrom(
                        backgroundColor: palette.primary,
                        foregroundColor: palette.onHero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      icon: VectorIcon(GatheringIcon.send,
                          size: 21, color: palette.onHero),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

class AlbumsScreen extends StatelessWidget {
  const AlbumsScreen(
      {super.key, required this.state, required this.onOpenAlbum});

  final AppState state;
  final VoidCallback onOpenAlbum;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 110),
      children: [
        SectionTitle(
          title: 'الصفحات والألبومات',
          subtitle: 'كل مناسبة لها مكانها وذكرياتها',
          icon: GatheringIcon.album,
        ),
        const SizedBox(height: 18),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: state.albums.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: GatheringTokens.albumColumns(context),
            crossAxisSpacing: 13,
            mainAxisSpacing: 13,
            childAspectRatio: 0.78,
          ),
          itemBuilder: (context, i) {
            final album = state.albums[i];
            final previewPost = GatheringPost(
              id: 'album-${album.id}',
              authorId: state.users.first.id,
              albumId: album.id,
              title: album.title,
              body: album.subtitle,
              timeLabel: '',
              mediaLabel: album.title,
              mediaKind: i.isOdd ? 'video' : 'image',
              colorSeed: album.colorSeed,
              status: PostStatus.approved,
              likes: 0,
              loves: 0,
              comments: const [],
            );
            return InkWell(
              borderRadius: BorderRadius.circular(26),
              onTap: () {
                state.selectAlbum(album.id);
                onOpenAlbum();
              },
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: palette.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    MediaArtwork(
                      post: previewPost,
                      height: 132,
                      compact: true,
                      showLabel: false,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      album.title,
                      style: TextStyle(
                        color: palette.ink,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      album.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: palette.muted, height: 1.45),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        VectorIcon(GatheringIcon.album,
                            size: 16, color: palette.accent),
                        const SizedBox(width: 6),
                        Text(
                          '${album.postsCount} منشور',
                          style: TextStyle(
                            color: palette.primary,
                            fontWeight: FontWeight.w800,
                            fontSize: 12.5,
                          ),
                        ),
                        const Spacer(),
                        VectorIcon(GatheringIcon.chevron,
                            size: 17, color: palette.muted),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key, required this.state, this.onExplore});

  final AppState state;
  final VoidCallback? onExplore;

  @override
  Widget build(BuildContext context) {
    final posts = state.savedPosts;
    if (posts.isEmpty) {
      return EmptyState(
        icon: GatheringIcon.saved,
        title: 'المحفوظة فاضية',
        body: 'اضغط زر الحفظ على أي منشور وسيظهر هنا عشان ترجعله بسرعة.',
        actionLabel: onExplore == null ? null : 'تصفح المنشورات',
        onAction: onExplore,
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 110),
      children: [
        SectionTitle(
          title: 'المحفوظة',
          subtitle: 'المنشورات اللي اخترت ترجع لها',
          icon: GatheringIcon.saved,
        ),
        const SizedBox(height: 18),
        for (final post in posts) ...[
          PostCard(state: state, post: post),
          const SizedBox(height: 18),
        ],
      ],
    );
  }
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key, required this.state});

  final AppState state;

  GatheringIcon _icon(String name) => switch (name) {
        'comment' => GatheringIcon.comment,
        'request' => GatheringIcon.request,
        _ => GatheringIcon.occasion,
      };

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 110),
      children: [
        SectionTitle(
          title: 'الإشعارات',
          subtitle: 'آخر أخبار اللمة والمناسبات',
          icon: GatheringIcon.bell,
          action: TextButton(
            onPressed: state.unreadNotifications == 0
                ? null
                : state.markNotificationsRead,
            child: const Text('تعليم الكل كمقروء'),
          ),
        ),
        const SizedBox(height: 16),
        if (state.notifications.isEmpty)
          const EmptyState(
            icon: GatheringIcon.bell,
            title: 'لا توجد إشعارات بعد',
            body: 'لما يوصلك تعليق أو طلب أو مناسبة جديدة هتلاقيها هنا.',
          ),
        for (final item in state.notifications) ...[
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: item.read ? palette.surface : palette.accentSoft,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: palette.border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(23),
                      topRight: const Radius.circular(23),
                      bottomLeft: const Radius.circular(14),
                      bottomRight: const Radius.circular(14),
                    ),
                    border: Border.all(color: palette.border),
                  ),
                  child: VectorIcon(_icon(item.iconName),
                      size: 23, color: palette.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.title,
                          style: TextStyle(
                              color: palette.ink, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text(item.body,
                          style: TextStyle(color: palette.muted, height: 1.5)),
                      const SizedBox(height: 5),
                      Text(item.timeLabel,
                          style:
                              TextStyle(color: palette.muted, fontSize: 11.5)),
                    ],
                  ),
                ),
                if (!item.read)
                  Container(
                    width: 9,
                    height: 9,
                    margin: const EdgeInsets.only(top: 5),
                    decoration: BoxDecoration(
                      color: palette.rose,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 11),
        ],
      ],
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final user = state.currentUser!;
    final myPosts = state.posts.where((p) => p.authorId == user.id).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 110),
      children: [
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: palette.border),
          ),
          child: Column(
            children: [
              Container(
                height: 176,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [palette.heroStart, palette.heroEnd],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Image.asset(
                        palette.heroAsset,
                        cacheWidth: 1080,
                        fit: BoxFit.cover,
                        alignment: const Alignment(0, -0.22),
                      ),
                    ),
                  ],
                ),
              ),
              Transform.translate(
                offset: const Offset(0, -42),
                child: AvatarBubble(
                    name: user.name, size: 92, seed: user.photoSeed, photoUrl: user.photoUrl),
              ),
              Transform.translate(
                offset: const Offset(0, -30),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(22, 0, 22, 4),
                  child: Column(
                    children: [
                      Text(user.name,
                          style: TextStyle(
                              color: palette.ink,
                              fontSize: 24,
                              fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text('@${user.username}',
                          style: TextStyle(color: palette.muted)),
                      const SizedBox(height: 11),
                      RolePill(role: user.role),
                      if (user.bio.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(user.bio,
                            textAlign: TextAlign.center,
                            style:
                                TextStyle(color: palette.muted, height: 1.6)),
                      ],
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: palette.surfaceSoft,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: palette.border),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _ProfileStat(
                                label: 'متابِع', value: '${user.followers}'),
                            _ProfileStat(
                                label: 'يتابع', value: '${user.following}'),
                            _ProfileStat(
                                label: 'منشور', value: '${myPosts.length}'),
                            _ProfileStat(
                                label: 'محفوظة',
                                value: '${state.savedPosts.length}'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SeasonSelector(
          mode: state.seasonalMode,
          season: state.season,
          onChanged: state.setSeasonalMode,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) =>
                      UserProfileScreen(state: state, userId: user.id),
                )),
                icon: VectorIcon(GatheringIcon.profile,
                    size: 20, color: palette.onHero),
                label: const Text('ملفي الكامل'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => SettingsScreen(state: state),
                )),
                icon: VectorIcon(GatheringIcon.settings,
                    size: 20, color: palette.primary),
                label: const Text('الإعدادات'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => Scaffold(
              backgroundColor: Colors.transparent,
              appBar: AppBar(title: const Text('الرسائل')),
              body: GatheringContentWidth(child: MessagesScreen(state: state)),
            ),
          )),
          icon: VectorIcon(GatheringIcon.message,
              size: 20, color: palette.primary),
          label: Text('الرسائل (${state.unreadMessages} غير مقروءة)'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => VoiceRoomsScreen(state: state))), icon: VectorIcon(GatheringIcon.volume, size: 21, color: palette.primary), label: const Text('الغرف الصوتية')),
        const SizedBox(height: 16),
        if (state.isAdmin)
          FilledButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => AdminScreen(state: state)),
            ),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                VectorIcon(GatheringIcon.dashboard,
                    size: 22, color: palette.onHero),
                const SizedBox(width: 9),
                const Text('لوحة التحكم'),
              ],
            ),
          ),
        if (user.role == UserRole.member) ...[
          FilledButton(
            onPressed: () => _openPublisherRequest(context, state),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                VectorIcon(GatheringIcon.request,
                    size: 22, color: palette.onHero),
                const SizedBox(width: 9),
                const Text('طلب أن أصبح ناشرًا'),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'الطلب يصل إلى محمود المدير/CEO، وهو يقبل أو يرفض من لوحة التحكم.',
            textAlign: TextAlign.center,
            style: TextStyle(color: palette.muted),
          ),
        ],
        if (state.isDemo) ...[
        const SizedBox(height: 22),
        SectionTitle(
          title: 'معاينة الأدوار التجريبية',
          subtitle: 'للمراجعة فقط قبل ربط Firebase',
          icon: GatheringIcon.role,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final role in UserRole.values)
              ChoiceChip(
                label: Text(role.label),
                selected: user.role == role,
                onSelected: (_) => state.switchDemoRole(role),
              ),
          ],
        ),
        ],
        const SizedBox(height: 24),
        OutlinedButton(
          onPressed: state.signOut,
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 15),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              VectorIcon(GatheringIcon.logout,
                  size: 21, color: palette.primary),
              const SizedBox(width: 9),
              const Text('تسجيل الخروج'),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      children: [
        Text(value,
            style: TextStyle(
                color: palette.ink, fontSize: 19, fontWeight: FontWeight.w800)),
        const SizedBox(height: 3),
        Text(label, style: TextStyle(color: palette.muted, fontSize: 12)),
      ],
    );
  }
}

void _openPublisherRequest(BuildContext context, AppState state) {
  final controller = TextEditingController();
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: context.palette.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (sheetContext) {
      final palette = sheetContext.palette;
      return Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          4,
          20,
          MediaQuery.of(sheetContext).viewInsets.bottom + 22,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                VectorIcon(GatheringIcon.request,
                    size: 25, color: palette.primary),
                const SizedBox(width: 9),
                Text('طلب أن تصبح ناشرًا',
                    style: TextStyle(
                        color: palette.ink,
                        fontSize: 21,
                        fontWeight: FontWeight.w800)),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'اكتب سبب الطلب. سيصل إلى محمود المدير/CEO للمراجعة والقبول أو الرفض.',
              style: TextStyle(color: palette.muted, height: 1.55),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              minLines: 3,
              maxLines: 5,
              decoration: const InputDecoration(
                hintText: 'مثال: أريد نشر صور مناسبات العيلة…',
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                state.requestPublisher(controller.text);
                Navigator.of(sheetContext).pop();
                showAppMessage(context, 'تم إرسال طلب النشر إلى المدير.');
              },
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  VectorIcon(GatheringIcon.send,
                      size: 21, color: palette.onHero),
                  const SizedBox(width: 9),
                  const Text('إرسال الطلب'),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

void _openCreatePost(BuildContext context, AppState state) {
  final titleController = TextEditingController();
  final bodyController = TextEditingController();
  var albumId = state.albums.first.id;
  var mediaKind = 'image';
  var selectedImages = <XFile>[];
  var uploading = false;

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: context.palette.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (sheetContext) => StatefulBuilder(
      builder: (context, setSheetState) {
        final palette = context.palette;
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            4,
            20,
            MediaQuery.of(sheetContext).viewInsets.bottom + 22,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    VectorIcon(GatheringIcon.add,
                        size: 25, color: palette.primary),
                    const SizedBox(width: 9),
                    Text('منشور جديد',
                        style: TextStyle(
                            color: palette.ink,
                            fontSize: 22,
                            fontWeight: FontWeight.w800)),
                  ],
                ),
                const SizedBox(height: 7),
                Text(
                  'المنشور لن يظهر للجمهور قبل مراجعة المدير والموافقة عليه.',
                  style: TextStyle(color: palette.muted, height: 1.5),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'عنوان المنشور',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: bodyController,
                  minLines: 3,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'اكتب عن المناسبة…',
                  ),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  value: albumId,
                  decoration: const InputDecoration(
                    labelText: 'الألبوم',
                  ),
                  items: [
                    for (final album in state.albums)
                      DropdownMenuItem(
                          value: album.id, child: Text(album.title)),
                  ],
                  onChanged: (value) {
                    if (value != null) setSheetState(() => albumId = value);
                  },
                ),
                const SizedBox(height: 14),
                SegmentedButton<String>(
                  segments: [
                    ButtonSegment(
                      value: 'image',
                      icon: VectorIcon(GatheringIcon.image,
                          size: 19, color: palette.primary),
                      label: const Text('صورة'),
                    ),
                    ButtonSegment(
                      value: 'video',
                      icon: VectorIcon(GatheringIcon.video,
                          size: 19, color: palette.primary),
                      label: const Text('فيديو'),
                    ),
                  ],
                  selected: {mediaKind},
                  onSelectionChanged: (values) =>
                      setSheetState(() => mediaKind = values.first),
                ),
                const SizedBox(height: 14),
                Text('معاينة المنشور',
                    style: TextStyle(
                        color: palette.ink, fontWeight: FontWeight.w800)),
                const SizedBox(height: 9),
                selectedImages.isNotEmpty ? ClipRRect(borderRadius: BorderRadius.circular(26), child: Image.file(File(selectedImages.first.path), height: 210, width: double.infinity, fit: BoxFit.cover)) : MediaArtwork(
                  post: GatheringPost(
                    id: 'preview',
                    authorId: state.currentUser!.id,
                    albumId: albumId,
                    title: titleController.text.isEmpty
                        ? 'عنوان المنشور'
                        : titleController.text,
                    body: bodyController.text,
                    timeLabel: 'الآن',
                    mediaLabel: mediaKind == 'video'
                        ? 'فيديو المناسبة'
                        : 'صورة المناسبة',
                    mediaKind: mediaKind,
                    colorSeed: state.posts.length,
                    status: PostStatus.pending,
                    likes: 0,
                    loves: 0,
                    comments: const [],
                  ),
                  height: 210,
                ),
                const SizedBox(height: 10),
                StatusPill(
                  label: 'الحالة بعد الإرسال: بانتظار مراجعة المدير',
                  icon: GatheringIcon.pending,
                  color: palette.warning,
                ),
                const SizedBox(height: 14),
                if (selectedImages.isNotEmpty) Padding(padding: const EdgeInsets.only(bottom: 10), child: Text('اخترت ${selectedImages.length} صورة. هتتضغط قبل الرفع.', style: TextStyle(color: palette.muted))),
                OutlinedButton(
                  onPressed: () async {
                    final picked = await ImagePicker().pickMultiImage(maxWidth: 1600, maxHeight: 1600, imageQuality: 78, limit: 6);
                    if (picked.isNotEmpty) setSheetState(() { selectedImages = picked; mediaKind = 'image'; });
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      VectorIcon(GatheringIcon.upload,
                          size: 21, color: palette.primary),
                      const SizedBox(width: 9),
                      const Text('اختيار صور من الجهاز'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: uploading ? null : () async {
                    if (titleController.text.trim().isEmpty || bodyController.text.trim().isEmpty) {
                      showAppMessage(sheetContext, 'اكتب العنوان ونص المنشور أولًا.');
                      return;
                    }
                    var urls = <String>[];
                    if (selectedImages.isNotEmpty) {
                      final storage = SupabaseStorageService();
                      if (!storage.configured) {
                        showAppMessage(sheetContext, 'اخترت الصور، لكن Supabase لسه غير مربوط. اربطه الأول عشان الصور تترفع فعليًا.');
                        return;
                      }
                      setSheetState(() => uploading = true);
                      try {
                        for (final image in selectedImages) {
                          urls.add(await storage.uploadImage(file: File(image.path), ownerId: state.currentUser!.id, folder: 'posts'));
                        }
                      } catch (_) {
                        if (sheetContext.mounted) { setSheetState(() => uploading = false); showAppMessage(sheetContext, 'فشل رفع الصور. اتأكد من Supabase والنت وحاول تاني.'); }
                        return;
                      }
                    }
                    state.createPendingPost(title: titleController.text, body: bodyController.text, albumId: albumId, mediaKind: mediaKind, imageUrls: urls);
                    if (sheetContext.mounted) Navigator.of(sheetContext).pop();
                    if (context.mounted) showAppMessage(context, 'تم إرسال المنشور لمراجعة المدير.');
                  },
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      VectorIcon(GatheringIcon.review,
                          size: 21, color: palette.onHero),
                      const SizedBox(width: 9),
                      Text(uploading ? 'جاري رفع الصور…' : 'إرسال للمراجعة'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
