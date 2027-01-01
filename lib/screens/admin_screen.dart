import 'package:flutter/material.dart';

import '../design/design_tokens.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key, required this.state});

  final AppState state;

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final state = widget.state;
    final pages = [
      _OverviewTab(state: state),
      _RequestsTab(state: state),
      _ReviewTab(state: state),
      _UsersTab(state: state),
    ];
    const tabs = <(GatheringIcon, String)>[
      (GatheringIcon.dashboard, 'نظرة عامة'),
      (GatheringIcon.request, 'طلبات النشر'),
      (GatheringIcon.review, 'مراجعة المحتوى'),
      (GatheringIcon.users, 'المستخدمون'),
    ];

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        titleSpacing: 4,
        title: Row(
          children: [
            const BrandMark(size: 40),
            const SizedBox(width: 11),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'لوحة تحكم المدير',
                  style: TextStyle(
                    color: palette.ink,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  'محمود • المدير / CEO',
                  style: TextStyle(color: palette.muted, fontSize: 11.5),
                ),
              ],
            ),
          ],
        ),
      ),
      body: AnimatedBuilder(
        animation: state,
        builder: (context, _) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: palette.primaryDark,
                  borderRadius: BorderRadius.circular(22),
                  border:
                      Border.all(color: palette.accent.withValues(alpha: 0.28)),
                ),
                child: Row(
                  children: [
                    for (var i = 0; i < tabs.length; i++)
                      Expanded(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(17),
                          onTap: () => setState(() => tab = i),
                          child: AnimatedContainer(
                            duration: GatheringTokens.motion(
                                context, GatheringTokens.motionStandard),
                            padding: const EdgeInsets.symmetric(vertical: 9),
                            decoration: BoxDecoration(
                              color: tab == i
                                  ? palette.accent.withValues(alpha: 0.20)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(17),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                VectorIcon(
                                  tabs[i].$1,
                                  size: 21,
                                  filled: tab == i,
                                  color: tab == i
                                      ? palette.accent
                                      : palette.onHero.withValues(alpha: 0.72),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  tabs[i].$2,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: tab == i
                                        ? palette.onHero
                                        : palette.onHero
                                            .withValues(alpha: 0.68),
                                    fontSize: 10.5,
                                    fontWeight: tab == i
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: GatheringTokens.motion(
                    context, GatheringTokens.motionStandard),
                child: GatheringContentWidth(
                    maxWidth: GatheringTokens.adminMaxWidth,
                    child: KeyedSubtree(key: ValueKey(tab), child: pages[tab])),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OverviewTab extends StatelessWidget {
  const _OverviewTab({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final approved =
        state.posts.where((p) => p.status == PostStatus.approved).length;
    final publishers =
        state.users.where((u) => u.role == UserRole.publisher).length;
    final stats = <(String, String, GatheringIcon, Color)>[
      (
        'المستخدمون',
        '${state.users.length}',
        GatheringIcon.users,
        palette.primary
      ),
      ('الناشرون', '$publishers', GatheringIcon.role, palette.success),
      ('منشورات معتمدة', '$approved', GatheringIcon.approved, palette.rose),
      (
        'بانتظار المراجعة',
        '${state.pendingPosts.length}',
        GatheringIcon.pending,
        palette.warning
      ),
      (
        'طلبات نشر',
        '${state.pendingRequests.length}',
        GatheringIcon.request,
        palette.accent
      ),
      (
        'الألبومات',
        '${state.albums.length}',
        GatheringIcon.album,
        palette.primary
      ),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 36),
      children: [
        Container(
          height: 168,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [palette.heroStart, palette.heroEnd],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(32),
              topRight: const Radius.circular(32),
              bottomLeft: const Radius.circular(32),
              bottomRight: const Radius.circular(32),
            ),
            border: Border.all(color: palette.accent.withValues(alpha: 0.36)),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(palette.heroAsset,
                    cacheWidth: 1080,
                    fit: BoxFit.cover,
                    alignment: const Alignment(0, -0.18)),
              ),
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0x8C000000), Colors.transparent],
                      begin: Alignment.centerRight,
                      end: Alignment.centerLeft,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    const BrandMark(size: 58, onDark: true),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'أهلًا محمود',
                            style: TextStyle(
                              color: palette.onHero,
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            'أنت المدير/CEO. لا يظهر أي منشور قبل موافقتك.',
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
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: stats.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: GatheringTokens.adminStatColumns(context),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.28,
          ),
          itemBuilder: (context, i) {
            final stat = stats[i];
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: palette.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: stat.$4.withValues(alpha: 0.13),
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(22),
                        topRight: const Radius.circular(22),
                        bottomLeft: const Radius.circular(13),
                        bottomRight: const Radius.circular(13),
                      ),
                      border:
                          Border.all(color: stat.$4.withValues(alpha: 0.28)),
                    ),
                    child: VectorIcon(stat.$3, size: 23, color: stat.$4),
                  ),
                  const Spacer(),
                  Text(
                    stat.$2,
                    style: TextStyle(
                      color: palette.ink,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      height: 1,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(stat.$1, style: TextStyle(color: palette.muted)),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 18),
        SeasonSelector(
          mode: state.seasonalMode,
          season: state.season,
          onChanged: state.setSeasonalMode,
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: palette.accentSoft,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: palette.border),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              VectorIcon(GatheringIcon.shield,
                  size: 26, color: palette.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'قاعدة الأمان الأساسية',
                      style: TextStyle(
                        color: palette.ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Firebase Auth وRealtime Database من التطبيق بقواعد أمان، أما Telegram وSupabase service role وروابط العرض المؤقتة والعمليات الإدارية السرية فتمر عبر Backend/Cloudflare Worker. لا توجد مفاتيح سرية داخل APK.',
                      style: TextStyle(color: palette.muted, height: 1.6),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RequestsTab extends StatelessWidget {
  const _RequestsTab({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final requests = state.pendingRequests;
    if (requests.isEmpty) {
      return const EmptyState(
        icon: GatheringIcon.request,
        title: 'لا توجد طلبات جديدة',
        body: 'طلبات أن يصبح العضو ناشرًا ستظهر هنا لقبولها أو رفضها.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 36),
      itemCount: requests.length,
      separatorBuilder: (_, __) => const SizedBox(height: 13),
      itemBuilder: (context, i) {
        final request = requests[i];
        final user = state.userById(request.userId);
        return Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: palette.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  AvatarBubble(name: user.name, seed: i + 2),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.name,
                            style: TextStyle(
                                color: palette.ink,
                                fontWeight: FontWeight.w800)),
                        Text('@${user.username} • ${request.timeLabel}',
                            style: TextStyle(
                                color: palette.muted, fontSize: 12.5)),
                      ],
                    ),
                  ),
                  StatusPill.pending(context),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: palette.surfaceSoft,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: palette.border),
                ),
                child: Text(request.reason,
                    style: TextStyle(color: palette.ink, height: 1.6)),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        state.reviewRequest(request, true);
                        showAppMessage(context, 'تم قبول ${user.name} كناشر.');
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: palette.success,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          VectorIcon(GatheringIcon.check,
                              size: 20, color: palette.onHero),
                          const SizedBox(width: 7),
                          const Text('قبول كناشر'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        state.reviewRequest(request, false);
                        showAppMessage(context, 'تم رفض طلب النشر.');
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: palette.danger,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          VectorIcon(GatheringIcon.close,
                              size: 20, color: palette.danger),
                          const SizedBox(width: 7),
                          const Text('رفض'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ReviewTab extends StatelessWidget {
  const _ReviewTab({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final posts = state.pendingPosts;
    if (posts.isEmpty) {
      return const EmptyState(
        icon: GatheringIcon.review,
        title: 'لا يوجد محتوى للمراجعة',
        body: 'الصور والفيديوهات الجديدة ستظهر هنا قبل نشرها للجمهور.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 36),
      itemCount: posts.length,
      separatorBuilder: (_, __) => const SizedBox(height: 15),
      itemBuilder: (context, i) {
        final post = posts[i];
        final author = state.userById(post.authorId);
        final album = state.albumById(post.albumId);
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: palette.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MediaArtwork(post: post, height: 205, compact: true),
              const SizedBox(height: 15),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      post.title,
                      style: TextStyle(
                        color: palette.ink,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  StatusPill.pending(context),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  AvatarBubble(
                      name: author.name, size: 30, seed: post.colorSeed),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${author.name} • ${album.title} • ${post.timeLabel}',
                      style: TextStyle(color: palette.muted, fontSize: 12.5),
                    ),
                  ),
                  StatusPill(
                    label: post.mediaKind == 'video' ? 'فيديو' : 'صورة',
                    icon: post.mediaKind == 'video'
                        ? GatheringIcon.video
                        : GatheringIcon.image,
                    color: palette.primary,
                  ),
                ],
              ),
              const SizedBox(height: 11),
              Text(post.body,
                  style: TextStyle(color: palette.muted, height: 1.6)),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        state.reviewPost(post, true);
                        showAppMessage(context, 'تم اعتماد المنشور ونشره.');
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: palette.success,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          VectorIcon(GatheringIcon.approved,
                              size: 20, color: palette.onHero),
                          const SizedBox(width: 7),
                          const Text('اعتماد ونشر'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        state.reviewPost(post, false);
                        showAppMessage(context, 'تم رفض المنشور.');
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: palette.danger,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          VectorIcon(GatheringIcon.rejected,
                              size: 20, color: palette.danger),
                          const SizedBox(width: 7),
                          const Text('رفض'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _UsersTab extends StatelessWidget {
  const _UsersTab({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 36),
      itemCount: state.users.length,
      separatorBuilder: (_, __) => const SizedBox(height: 11),
      itemBuilder: (context, i) {
        final user = state.users[i];
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: palette.border),
          ),
          child: Row(
            children: [
              AvatarBubble(name: user.name, seed: i),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.name,
                        style: TextStyle(
                            color: palette.ink, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 3),
                    Text('@${user.username}',
                        style: TextStyle(color: palette.muted, fontSize: 12.5)),
                    const SizedBox(height: 7),
                    RolePill(role: user.role),
                  ],
                ),
              ),
              PopupMenuButton<UserRole>(
                tooltip: 'تغيير الدور',
                color: palette.surface,
                icon: VectorIcon(GatheringIcon.settings,
                    size: 22, color: palette.primary),
                onSelected: (role) {
                  state.setUserRole(user, role);
                  showAppMessage(
                      context, 'تم تغيير دور ${user.name} إلى ${role.label}.');
                },
                itemBuilder: (_) => [
                  for (final role in UserRole.values.skip(1))
                    PopupMenuItem(
                      value: role,
                      child: Row(
                        children: [
                          VectorIcon(GatheringIcon.role,
                              size: 18, color: palette.primary),
                          const SizedBox(width: 9),
                          Text(role.label),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
