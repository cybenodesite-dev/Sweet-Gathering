import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

import '../design/design_tokens.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../services/supabase_storage.dart';
import '../widgets/common.dart';
import '../widgets/update_dialog.dart';
import 'admin_screen.dart';

/// Full profile, media viewing, settings and messaging surfaces.
///
/// Demo data flows through [AppState]. Production wiring: Firebase Auth +
/// RTDB `group-afc70-default-rtdb` for profiles/follows/messages, and the
/// Cloudflare Worker for signed media URLs, push tokens and moderation.
class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen(
      {super.key, required this.state, required this.userId});

  final AppState state;
  final String userId;

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final palette = context.palette;
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final user = state.userById(widget.userId);
        final isMe = state.currentUser?.id == user.id;
        final canView = state.canViewProfile(user);
        final posts = state.postsByAuthor(user.id);
        final albums = state.albumsByOwner(user.id);
        return Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: Text('@${user.username}'),
            actions: [
              if (isMe)
                IconButton(
                  tooltip: 'الإعدادات',
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) => SettingsScreen(state: state)),
                  ),
                  icon: VectorIcon(GatheringIcon.settings,
                      size: 23, color: palette.primary),
                ),
              if (!isMe)
                PopupMenuButton<String>(
                  tooltip: 'خيارات',
                  icon: VectorIcon(GatheringIcon.menu,
                      size: 23, color: palette.primary),
                  onSelected: (value) {
                    if (value == 'block') {
                      state.toggleBlock(user.id);
                      showAppMessage(
                          context,
                          state.blockedUserIds.contains(user.id)
                              ? 'تم حظر ${user.name}. لن تصلك رسائله.'
                              : 'تم إلغاء حظر ${user.name}.');
                    } else if (value == 'report') {
                      state.reportUser(user.id);
                      showAppMessage(
                          context, 'تم إرسال البلاغ إلى المدير للمراجعة.');
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'block',
                      child: Text(state.blockedUserIds.contains(user.id)
                          ? 'إلغاء الحظر'
                          : 'حظر المستخدم'),
                    ),
                    const PopupMenuItem(
                        value: 'report', child: Text('إبلاغ عن المستخدم')),
                  ],
                ),
            ],
          ),
          body: GatheringContentWidth(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
              children: [
                _ProfileCover(state: state, user: user),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AvatarBubble(
                        name: user.name, size: 82, seed: user.photoSeed),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  user.name,
                                  style: TextStyle(
                                    color: palette.ink,
                                    fontSize: 21,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              if (user.role == UserRole.admin ||
                                  user.role == UserRole.publisher) ...[
                                const SizedBox(width: 6),
                                VectorIcon(GatheringIcon.approved,
                                    size: 20,
                                    color: palette.accent,
                                    filled: true),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 7,
                            runSpacing: 7,
                            children: [
                              RolePill(role: user.role),
                              StatusPill(
                                label: user.isPrivate ? 'حساب خاص' : 'حساب عام',
                                icon: user.isPrivate
                                    ? GatheringIcon.lock
                                    : GatheringIcon.globe,
                                color: user.isPrivate
                                    ? palette.warning
                                    : palette.success,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (user.bio.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(user.bio,
                      style: TextStyle(color: palette.ink, height: 1.65)),
                ],
                if (user.socialLinks.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final entry in user.socialLinks.entries)
                        Chip(
                          avatar: VectorIcon(GatheringIcon.link,
                              size: 17, color: palette.primary),
                          label: Text('${entry.key}: ${entry.value}'),
                          backgroundColor: palette.surface,
                          side: BorderSide(color: palette.border),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 16),
                _ProfileStats(
                  state: state,
                  user: user,
                  postsCount: posts.length,
                  albumsCount: albums.length,
                ),
                const SizedBox(height: 16),
                if (isMe)
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) =>
                                    EditProfileScreen(state: state)),
                          ),
                          icon: VectorIcon(GatheringIcon.edit,
                              size: 19, color: palette.onHero),
                          label: const Text('تعديل الملف'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => SettingsScreen(state: state)),
                          ),
                          icon: VectorIcon(GatheringIcon.settings,
                              size: 19, color: palette.primary),
                          label: const Text('الإعدادات'),
                        ),
                      ),
                    ],
                  )
                else
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: state.currentUser?.role == UserRole.visitor
                              ? () => showAppMessage(context,
                                  'سجّل الدخول بجوجل عشان تتابع الأعضاء.')
                              : () => state.toggleFollow(user),
                          icon: VectorIcon(GatheringIcon.follow,
                              size: 19, color: palette.onHero),
                          label: Text(user.isFollowing ? 'تتابع' : 'متابعة'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            if (state.currentUser?.role == UserRole.visitor) {
                              showAppMessage(context,
                                  'سجّل الدخول بجوجل عشان تبعت رسالة.');
                              return;
                            }
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => ChatScreen(
                                    state: state, participantId: user.id),
                              ),
                            );
                          },
                          icon: VectorIcon(GatheringIcon.message,
                              size: 19, color: palette.primary),
                          label: const Text('مراسلة'),
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 20),
                if (!canView)
                  EmptyState(
                    icon: GatheringIcon.lock,
                    title: 'هذا الحساب خاص',
                    body:
                        'منشورات وألبومات ${user.name} تظهر للمتابِعين المعتمدين فقط. تابع الحساب لطلب الوصول.',
                  )
                else ...[
                  _ProfileTabs(
                    tab: tab,
                    onChanged: (value) => setState(() => tab = value),
                  ),
                  const SizedBox(height: 14),
                  if (tab == 0)
                    _ProfilePostsGrid(state: state, posts: posts)
                  else if (tab == 1)
                    _ProfileAlbums(state: state, albums: albums)
                  else
                    _ProfileAbout(user: user),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ProfileCover extends StatelessWidget {
  const _ProfileCover({required this.state, required this.user});

  final AppState state;
  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      height: 190,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [palette.heroStart, palette.heroEnd],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(72),
          topRight: Radius.circular(72),
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
        border: Border.all(color: palette.accent.withValues(alpha: 0.45)),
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
                  colors: [Colors.transparent, Color(0x8C000000)],
                  begin: Alignment.center,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),
          Positioned(
            right: 20,
            bottom: 18,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  palette.season.label,
                  style: TextStyle(
                    color: palette.onHero,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  palette.season.greeting,
                  style:
                      TextStyle(color: palette.onHero.withValues(alpha: 0.82)),
                ),
              ],
            ),
          ),
          Positioned(
            left: 18,
            top: 18,
            child: BrandMark(size: 48, onDark: true),
          ),
        ],
      ),
    );
  }
}

class _ProfileStats extends StatelessWidget {
  const _ProfileStats({
    required this.state,
    required this.user,
    required this.postsCount,
    required this.albumsCount,
  });

  final AppState state;
  final AppUser user;
  final int postsCount;
  final int albumsCount;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    Widget stat(String label, int value, VoidCallback? onTap) {
      return Expanded(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              children: [
                Text('$value',
                    style: TextStyle(
                        color: palette.ink,
                        fontSize: 19,
                        fontWeight: FontWeight.w800)),
                Text(label,
                    style: TextStyle(color: palette.muted, fontSize: 12.5)),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        children: [
          stat('منشور', postsCount, null),
          stat('ألبوم', albumsCount, null),
          stat('متابِع', user.followers, () {
            Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => PeopleListScreen(
                state: state,
                title: 'متابِعو ${user.name}',
                people: state.followersOf(user),
              ),
            ));
          }),
          stat('يتابع', user.following, () {
            Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => PeopleListScreen(
                state: state,
                title: 'من يتابعهم ${user.name}',
                people: state.followingOf(user),
              ),
            ));
          }),
        ],
      ),
    );
  }
}

class _ProfileTabs extends StatelessWidget {
  const _ProfileTabs({required this.tab, required this.onChanged});

  final int tab;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final items = [
      (GatheringIcon.album, 'المنشورات'),
      (GatheringIcon.occasion, 'الألبومات'),
      (GatheringIcon.profile, 'حول'),
    ];
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: palette.primaryDark,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: palette.accent.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++)
            Expanded(
              child: InkWell(
                onTap: () => onChanged(i),
                borderRadius: BorderRadius.circular(17),
                child: AnimatedContainer(
                  duration: GatheringTokens.motion(
                      context, GatheringTokens.motionStandard),
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  decoration: BoxDecoration(
                    color: i == tab
                        ? palette.accent.withValues(alpha: 0.24)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      VectorIcon(items[i].$1,
                          size: 19,
                          color: i == tab
                              ? palette.accent
                              : palette.onHero.withValues(alpha: 0.65),
                          filled: i == tab),
                      const SizedBox(width: 7),
                      Text(
                        items[i].$2,
                        style: TextStyle(
                          color: i == tab
                              ? palette.onHero
                              : palette.onHero.withValues(alpha: 0.65),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ProfilePostsGrid extends StatelessWidget {
  const _ProfilePostsGrid({required this.state, required this.posts});

  final AppState state;
  final List<GatheringPost> posts;

  @override
  Widget build(BuildContext context) {
    if (posts.isEmpty) {
      return const EmptyState(
        icon: GatheringIcon.album,
        title: 'لا توجد منشورات معتمدة بعد',
        body: 'ستظهر هنا المنشورات بعد اعتماد المدير.',
      );
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: GatheringTokens.albumColumns(context),
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.82,
      ),
      itemCount: posts.length,
      itemBuilder: (context, index) {
        final post = posts[index];
        return InkWell(
          onTap: () => openPostMedia(context, state, post),
          borderRadius: BorderRadius.circular(24),
          child: MediaArtwork(post: post, height: 220, compact: true),
        );
      },
    );
  }
}

class _ProfileAlbums extends StatelessWidget {
  const _ProfileAlbums({required this.state, required this.albums});

  final AppState state;
  final List<Album> albums;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    if (albums.isEmpty) {
      return const EmptyState(
        icon: GatheringIcon.album,
        title: 'لا توجد ألبومات بعد',
        body: 'ألبومات هذا العضو ستظهر هنا.',
      );
    }
    return Column(
      children: [
        for (final album in albums)
          Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: palette.accentSoft,
                  borderRadius: BorderRadius.circular(17),
                ),
                child: VectorIcon(GatheringIcon.album,
                    size: 27, color: palette.primary),
              ),
              title: Text(album.title,
                  style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text('${album.subtitle} - ${album.postsCount} منشور'),
              trailing: VectorIcon(GatheringIcon.chevron,
                  size: 21, color: palette.muted),
              onTap: () => state.selectAlbum(album.id),
            ),
          ),
      ],
    );
  }
}

class _ProfileAbout extends StatelessWidget {
  const _ProfileAbout({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    Widget row(GatheringIcon icon, String label, String value) {
      return ListTile(
        leading: VectorIcon(icon, size: 23, color: palette.primary),
        title: Text(label),
        subtitle: Text(value),
      );
    }

    return Card(
      child: Column(
        children: [
          row(GatheringIcon.profile, 'اسم المستخدم', '@${user.username}'),
          row(GatheringIcon.role, 'الدور', user.role.label),
          row(
            user.isPrivate ? GatheringIcon.lock : GatheringIcon.globe,
            'الخصوصية',
            user.isPrivate
                ? 'خاص: المتابِعون المعتمدون فقط'
                : 'عام: ظاهر لكل الأعضاء والزوار',
          ),
          for (final entry in user.socialLinks.entries)
            row(GatheringIcon.link, entry.key, entry.value),
        ],
      ),
    );
  }
}

class PeopleListScreen extends StatelessWidget {
  const PeopleListScreen({
    super.key,
    required this.state,
    required this.title,
    required this.people,
  });

  final AppState state;
  final String title;
  final List<AppUser> people;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text(title)),
      body: GatheringContentWidth(
        child: ListView.builder(
          padding: const EdgeInsets.all(18),
          itemCount: people.length,
          itemBuilder: (context, index) {
            final person = people[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: AvatarBubble(
                    name: person.name, size: 50, seed: person.photoSeed),
                title: Text(person.name,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Text('@${person.username} - ${person.role.label}'),
                trailing: OutlinedButton(
                  onPressed: () => state.toggleFollow(person),
                  child: Text(person.isFollowing ? 'تتابع' : 'متابعة'),
                ),
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) =>
                      UserProfileScreen(state: state, userId: person.id),
                )),
              ),
            );
          },
        ),
      ),
    );
  }
}

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key, required this.state});

  final AppState state;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController name;
  late final TextEditingController bio;
  late final TextEditingController instagram;
  late final TextEditingController telegram;
  late final TextEditingController youtube;
  late int photoSeed;
  late bool isPrivate;
  XFile? selectedPhoto;
  bool uploadingPhoto = false;

  @override
  void initState() {
    super.initState();
    final user = widget.state.currentUser!;
    name = TextEditingController(text: user.name);
    bio = TextEditingController(text: user.bio);
    instagram =
        TextEditingController(text: user.socialLinks['instagram'] ?? '');
    telegram = TextEditingController(text: user.socialLinks['telegram'] ?? '');
    youtube = TextEditingController(text: user.socialLinks['youtube'] ?? '');
    photoSeed = user.photoSeed;
    isPrivate = user.isPrivate;
  }

  @override
  void dispose() {
    name.dispose();
    bio.dispose();
    instagram.dispose();
    telegram.dispose();
    youtube.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final user = widget.state.currentUser!;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('تعديل الملف الشخصي')),
      body: GatheringContentWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
          children: [
            Center(
              child: Stack(
                children: [
                  selectedPhoto != null ? ClipOval(child: Image.file(File(selectedPhoto!.path), width: 112, height: 112, fit: BoxFit.cover)) : AvatarBubble(name: name.text, size: 112, seed: photoSeed, photoUrl: user.photoUrl),
                  Positioned(
                    left: -2,
                    bottom: -2,
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: palette.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: palette.surface, width: 3),
                      ),
                      child: VectorIcon(GatheringIcon.camera,
                          size: 20, color: palette.onHero),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'اختر صورة من جهازك، أو استخدم صورة برمجية. الصورة الحقيقية تترفع إلى Supabase بعد ربطه.',
              textAlign: TextAlign.center,
              style: TextStyle(color: palette.muted, height: 1.55),
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(onPressed: () async { final picked = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1400, maxHeight: 1400, imageQuality: 88);
                        if (picked == null) return;
                        final bytes = await File(picked.path).readAsBytes();
                        final decoded = img.decodeImage(bytes);
                        var path = picked.path;
                        if (decoded != null) {
                          final side = decoded.width < decoded.height ? decoded.width : decoded.height;
                          final cropped = img.copyCrop(decoded, x: (decoded.width-side)~/2, y: (decoded.height-side)~/2, width: side, height: side);
                          final resized = img.copyResize(cropped, width: side > 900 ? 900 : side, height: side > 900 ? 900 : side);
                          final out = File('${picked.path}.crop.jpg');
                          await out.writeAsBytes(img.encodeJpg(resized, quality: 82));
                          path = out.path;
                        }
                        if (mounted) setState(() => selectedPhoto = XFile(path)); }, icon: VectorIcon(GatheringIcon.camera, size: 20, color: palette.primary), label: const Text('اختيار صورة من الجهاز')),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < 5; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: InkWell(
                      onTap: () => setState(() => photoSeed = i),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: i == photoSeed
                                ? palette.accent
                                : palette.border,
                            width: i == photoSeed ? 3 : 1,
                          ),
                        ),
                        child: AvatarBubble(
                            name: user.name, size: 52, seed: i, ring: false),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 22),
            TextField(
              controller: name,
              decoration: const InputDecoration(
                labelText: 'الاسم',
                prefixIcon: VectorIcon(GatheringIcon.profile, size: 21),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: bio,
              minLines: 3,
              maxLines: 5,
              maxLength: 180,
              decoration: const InputDecoration(
                labelText: 'النبذة',
                hintText: 'اكتب نبذة قصيرة عنك وعن مناسباتك',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 8),
            Text('روابط التواصل',
                style: TextStyle(
                    color: palette.ink,
                    fontSize: 17,
                    fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            TextField(
              controller: instagram,
              decoration: const InputDecoration(
                labelText: 'إنستجرام',
                hintText: '@username',
                prefixIcon: VectorIcon(GatheringIcon.link, size: 21),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: telegram,
              decoration: const InputDecoration(
                labelText: 'تيليجرام',
                hintText: '@username',
                prefixIcon: VectorIcon(GatheringIcon.send, size: 21),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: youtube,
              decoration: const InputDecoration(
                labelText: 'يوتيوب',
                hintText: '@channel',
                prefixIcon: VectorIcon(GatheringIcon.video, size: 21),
              ),
            ),
            const SizedBox(height: 18),
            Card(
              child: SwitchListTile(
                value: isPrivate,
                onChanged: (value) => setState(() => isPrivate = value),
                secondary: VectorIcon(
                  isPrivate ? GatheringIcon.lock : GatheringIcon.globe,
                  size: 25,
                  color: palette.primary,
                ),
                title: Text(isPrivate ? 'حساب خاص' : 'حساب عام',
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Text(
                  isPrivate
                      ? 'المنشورات والألبومات للمتابِعين المعتمدين فقط.'
                      : 'المنشورات والألبومات ظاهرة لكل الأعضاء والزوار.',
                ),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: uploadingPhoto ? null : () async {
                String? uploadedUrl;
                if (selectedPhoto != null) {
                  final storage = SupabaseStorageService();
                  if (!storage.configured) { showAppMessage(context, 'اخترت الصورة، لكن Supabase لسه غير مربوط. اربطه الأول عشان تترفع فعليًا.'); return; }
                  setState(() => uploadingPhoto = true);
                  try { uploadedUrl = await storage.uploadImage(file: File(selectedPhoto!.path), ownerId: user.id, folder: 'profiles'); }
                  catch (_) { if (mounted) { setState(() => uploadingPhoto = false); showAppMessage(context, 'فشل رفع الصورة. اتأكد من Supabase والنت.'); } return; }
                }
                final links = <String, String>{
                  if (instagram.text.trim().isNotEmpty)
                    'instagram': instagram.text.trim(),
                  if (telegram.text.trim().isNotEmpty)
                    'telegram': telegram.text.trim(),
                  if (youtube.text.trim().isNotEmpty)
                    'youtube': youtube.text.trim(),
                };
                widget.state.updateProfile(
                  name: name.text,
                  bio: bio.text,
                  photoSeed: photoSeed,
                  isPrivate: isPrivate,
                  socialLinks: links,
                  photoUrl: uploadedUrl,
                );
                if (!mounted) return;
                showAppMessage(context, 'تم حفظ الملف الشخصي.');
                Navigator.of(context).pop();
              },
              icon: VectorIcon(GatheringIcon.check,
                  size: 20, color: palette.onHero),
              label: Text(uploadingPhoto ? 'جاري رفع الصورة…' : 'حفظ التعديلات'),
            ),
          ],
        ),
      ),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final permissionLabel = switch (state.notificationPermission) {
          NotificationPermissionState.unknown => 'لم يُطلب السماح بعد',
          NotificationPermissionState.granted => 'السماح مفعّل',
          NotificationPermissionState.denied => 'السماح مرفوض من النظام',
        };
        return Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(title: const Text('الإعدادات')),
          body: GatheringContentWidth(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
              children: [
                Card(child: ListTile(leading: AvatarBubble(name: state.currentUser?.name ?? 'زائر', seed: state.currentUser?.photoSeed ?? 0, photoUrl: state.currentUser?.photoUrl ?? ''), title: Text(state.currentUser?.name ?? 'زائر', style: const TextStyle(fontWeight: FontWeight.w800)), subtitle: Text(state.currentUser?.email.isNotEmpty == true ? state.currentUser!.email : 'حساب زائر'))),
                if (state.isAdmin) ...[
                  const SizedBox(height: 14),
                  FilledButton.icon(onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => AdminScreen(state: state))), icon: VectorIcon(GatheringIcon.dashboard, size: 22, color: palette.onHero), label: const Text('لوحة التحكم'), style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 17))),
                  const SizedBox(height: 8),
                  Text('طلبات النشر ومراجعة المنشورات والمستخدمين والأدوار والإحصائيات.', textAlign: TextAlign.center, style: TextStyle(color: palette.muted)),
                ],
                const SizedBox(height: 24),
                const SectionTitle(
                  title: 'الإشعارات',
                  subtitle: 'تحكم في تنبيهات المنشورات والتعليقات والرسائل',
                  icon: GatheringIcon.bell,
                ),
                const SizedBox(height: 12),
                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        value: state.notificationsEnabled,
                        onChanged: state.setNotificationsEnabled,
                        secondary: VectorIcon(GatheringIcon.bell,
                            size: 25, color: palette.primary),
                        title: const Text('تفعيل الإشعارات',
                            style: TextStyle(fontWeight: FontWeight.w800)),
                        subtitle: Text('حالة السماح: $permissionLabel'),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: VectorIcon(GatheringIcon.shield,
                            size: 24, color: palette.success),
                        title: const Text('طلب سماح الإشعارات'),
                        subtitle: const Text(
                            'في نسخة الإنتاج يظهر طلب أندرويد الرسمي ويسجل رمز الجهاز عبر الخادم الوسيط.'),
                        trailing: FilledButton(
                          onPressed: () => _requestPermission(context),
                          child: const Text('طلب السماح'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                const SectionTitle(
                  title: 'المظهر والثيم الموسمي',
                  subtitle: 'تلقائي بالتاريخ أو اختيار يدوي',
                  icon: GatheringIcon.spark,
                ),
                const SizedBox(height: 12),
                SeasonSelector(
                  mode: state.seasonalMode,
                  season: state.season,
                  onChanged: state.setSeasonalMode,
                ),
                const SizedBox(height: 22),
                const SectionTitle(
                  title: 'الحساب والخصوصية',
                  subtitle: 'الملف الشخصي والرسائل والحظر',
                  icon: GatheringIcon.lock,
                ),
                const SizedBox(height: 12),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: VectorIcon(GatheringIcon.edit,
                            size: 23, color: palette.primary),
                        title: const Text('تعديل الملف الشخصي'),
                        subtitle: const Text(
                            'الاسم والصورة والنبذة وروابط التواصل والخصوصية'),
                        trailing: VectorIcon(GatheringIcon.chevron,
                            size: 20, color: palette.muted),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) => EditProfileScreen(state: state)),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: VectorIcon(GatheringIcon.message,
                            size: 23, color: palette.primary),
                        title: const Text('الرسائل'),
                        subtitle:
                            Text('${state.unreadMessages} رسالة غير مقروءة'),
                        trailing: VectorIcon(GatheringIcon.chevron,
                            size: 20, color: palette.muted),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) => MessagesScreen(state: state)),
                        ),
                      ),
                      if (state.isAdmin) ...[
                        const Divider(height: 1),
                        ListTile(
                          leading: VectorIcon(GatheringIcon.dashboard,
                              size: 23, color: palette.primary),
                          title: const Text('لوحة تحكم المدير'),
                          subtitle: const Text(
                              'طلبات النشر ومراجعة المحتوى والأدوار والثيم'),
                          trailing: VectorIcon(GatheringIcon.chevron,
                              size: 20, color: palette.muted),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => AdminScreen(state: state)),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                const SectionTitle(title: 'تحديث التطبيق', subtitle: 'فحص إصدارات GitHub وتنزيل APK الجديد', icon: GatheringIcon.upload),
                const SizedBox(height: 12),
                Card(child: ListTile(leading: VectorIcon(GatheringIcon.upload, size: 24, color: palette.primary), title: const Text('فحص التحديثات'), subtitle: const Text('Android هيطلب موافقتك قبل التثبيت؛ مفيش تثبيت صامت.'), trailing: FilledButton(onPressed: () => checkForUpdates(context, manual: true), child: const Text('فحص الآن')))),
                const SizedBox(height: 22),
                OutlinedButton.icon(
                  onPressed: state.signOut,
                  icon: VectorIcon(GatheringIcon.logout,
                      size: 20, color: palette.danger),
                  label: Text('تسجيل الخروج',
                      style: TextStyle(color: palette.danger)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _requestPermission(BuildContext context) async {
    final granted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final palette = dialogContext.palette;
        return AlertDialog(
          icon:
              VectorIcon(GatheringIcon.bell, size: 42, color: palette.primary),
          title: const Text('السماح بالإشعارات؟'),
          content: const Text(
            'هنبعتلك تنبيهات المنشورات الجديدة والتعليقات والرسائل وطلبات النشر. تقدر توقفها في أي وقت من الإعدادات.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('ليس الآن'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('السماح'),
            ),
          ],
        );
      },
    );
    if (granted == null || !context.mounted) return;
    state.requestNotificationPermission(granted: granted);
    showAppMessage(
      context,
      granted
          ? 'تم تفعيل الإشعارات.'
          : 'لم يتم تفعيل الإشعارات. تقدر تطلب السماح لاحقًا.',
    );
  }
}

void openPostMedia(BuildContext context, AppState state, GatheringPost post) {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => post.mediaKind == 'video'
          ? VideoPlayerScreen(state: state, post: post)
          : PhotoViewerScreen(state: state, post: post),
    ),
  );
}

class PhotoViewerScreen extends StatefulWidget {
  const PhotoViewerScreen({super.key, required this.state, required this.post});

  final AppState state;
  final GatheringPost post;

  @override
  State<PhotoViewerScreen> createState() => _PhotoViewerScreenState();
}

class _PhotoViewerScreenState extends State<PhotoViewerScreen> {
  late final PageController controller;
  int page = 0;

  List<GatheringPost> get photos => widget.state.posts
      .where((p) =>
          p.albumId == widget.post.albumId &&
          p.mediaKind == 'image' &&
          p.status == PostStatus.approved)
      .toList();

  @override
  void initState() {
    super.initState();
    final index = photos.indexWhere((p) => p.id == widget.post.id);
    page = index < 0 ? 0 : index;
    controller = PageController(initialPage: page);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final items = photos.isEmpty ? [widget.post] : photos;
    final current = items[page.clamp(0, items.length - 1)];
    final author = widget.state.userById(current.authorId);
    final album = widget.state.albumById(current.albumId);
    return Scaffold(
      backgroundColor: palette.primaryDark,
      appBar: AppBar(
        backgroundColor: palette.primaryDark,
        foregroundColor: palette.onHero,
        title: Text('${page + 1} / ${items.length}'),
        actions: [
          IconButton(
            tooltip: 'حفظ',
            onPressed: () => widget.state.toggleSaved(current),
            icon: VectorIcon(GatheringIcon.saved,
                size: 23, color: palette.onHero, filled: current.saved),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: controller,
              itemCount: items.length,
              onPageChanged: (value) => setState(() => page = value),
              itemBuilder: (context, index) {
                return InteractiveViewer(
                  minScale: 1,
                  maxScale: 4,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: MediaArtwork(
                        post: items[index],
                        height: MediaQuery.sizeOf(context).height * 0.58,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 26),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(current.title,
                    style: TextStyle(
                        color: palette.ink,
                        fontSize: 19,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text(current.body,
                    style: TextStyle(color: palette.muted, height: 1.6)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    StatusPill(
                        label: album.title,
                        icon: GatheringIcon.album,
                        color: palette.primary),
                    StatusPill(
                        label: author.name,
                        icon: GatheringIcon.profile,
                        color: palette.rose),
                    StatusPill(
                        label: 'اسحب للتنقل وقرّب بإصبعين',
                        icon: GatheringIcon.eye,
                        color: palette.accent),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class VideoPlayerScreen extends StatefulWidget {
  const VideoPlayerScreen({super.key, required this.state, required this.post});

  final AppState state;
  final GatheringPost post;

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  static const totalSeconds = 96;
  Timer? timer;
  double position = 18;
  bool playing = false;
  bool buffering = true;
  bool hasError = false;
  bool fullscreen = false;
  double speed = 1;
  String quality = 'تلقائي 720p';
  bool muted = false;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 650), () {
      if (mounted) setState(() => buffering = false);
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _togglePlay() {
    if (hasError) return;
    setState(() => playing = !playing);
    timer?.cancel();
    if (playing) {
      timer = Timer.periodic(const Duration(milliseconds: 250), (_) {
        if (!mounted) return;
        setState(() {
          position += 0.25 * speed;
          if (position >= totalSeconds) {
            position = totalSeconds.toDouble();
            playing = false;
            timer?.cancel();
          }
        });
      });
    }
  }

  String _time(double seconds) {
    final value = seconds.round();
    return '${value ~/ 60}:${(value % 60).toString().padLeft(2, '0')}';
  }

  Future<void> _toggleFullscreen() async {
    setState(() => fullscreen = !fullscreen);
    if (fullscreen) {
      await SystemChrome.setPreferredOrientations(
          [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    } else {
      await SystemChrome.setPreferredOrientations(
          [DeviceOrientation.portraitUp]);
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final author = widget.state.userById(widget.post.authorId);
    final album = widget.state.albumById(widget.post.albumId);
    return Scaffold(
      backgroundColor: palette.primaryDark,
      appBar: fullscreen
          ? null
          : AppBar(
              backgroundColor: palette.primaryDark,
              foregroundColor: palette.onHero,
              title: const Text('مشغل الفيديو'),
            ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(fullscreen ? 0 : 16),
          children: [
            AspectRatio(
              aspectRatio: fullscreen ? 16 / 9 : 4 / 5,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  MediaArtwork(
                    post: widget.post,
                    height: 520,
                    showLabel: false,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.black.withValues(alpha: 0.08),
                          Colors.black.withValues(alpha: 0.62),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                  if (buffering)
                    const Center(child: CircularProgressIndicator())
                  else if (hasError)
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          VectorIcon(GatheringIcon.rejected,
                              size: 54, color: palette.onHero),
                          const SizedBox(height: 10),
                          Text('تعذر تحميل الفيديو',
                              style: TextStyle(
                                  color: palette.onHero,
                                  fontWeight: FontWeight.w800)),
                          const SizedBox(height: 10),
                          FilledButton(
                            onPressed: () => setState(() {
                              hasError = false;
                              buffering = true;
                              Future<void>.delayed(
                                  const Duration(milliseconds: 500), () {
                                if (mounted) {
                                  setState(() => buffering = false);
                                }
                              });
                            }),
                            child: const Text('إعادة المحاولة'),
                          ),
                        ],
                      ),
                    )
                  else
                    Center(
                      child: InkWell(
                        onTap: _togglePlay,
                        customBorder: const CircleBorder(),
                        child: Container(
                          width: 86,
                          height: 86,
                          decoration: BoxDecoration(
                            color: palette.primaryDark.withValues(alpha: 0.82),
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: palette.onHero.withValues(alpha: 0.75),
                                width: 2),
                          ),
                          child: VectorIcon(
                            playing ? GatheringIcon.pause : GatheringIcon.play,
                            size: 48,
                            color: palette.onHero,
                            filled: true,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    right: 16,
                    top: 16,
                    child: StatusPill(
                      label: quality,
                      icon: GatheringIcon.video,
                      color: palette.accent,
                    ),
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 12,
                    child: Column(
                      children: [
                        Slider(
                          value: position,
                          min: 0,
                          max: totalSeconds.toDouble(),
                          activeColor: palette.accent,
                          inactiveColor: palette.onHero.withValues(alpha: 0.35),
                          onChanged: (value) =>
                              setState(() => position = value),
                        ),
                        Row(
                          children: [
                            Text(
                              '${_time(position)} / ${_time(totalSeconds.toDouble())}',
                              style: TextStyle(color: palette.onHero),
                            ),
                            const Spacer(),
                            IconButton(
                              tooltip: muted ? 'تشغيل الصوت' : 'كتم الصوت',
                              onPressed: () => setState(() => muted = !muted),
                              icon: VectorIcon(GatheringIcon.volume,
                                  size: 24,
                                  color: muted ? palette.rose : palette.onHero),
                            ),
                            PopupMenuButton<double>(
                              tooltip: 'سرعة التشغيل',
                              initialValue: speed,
                              onSelected: (value) =>
                                  setState(() => speed = value),
                              itemBuilder: (_) => [
                                for (final value in [0.5, 1.0, 1.5, 2.0])
                                  PopupMenuItem(
                                      value: value, child: Text('${value}x')),
                              ],
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8),
                                child: Text('${speed}x',
                                    style: TextStyle(color: palette.onHero)),
                              ),
                            ),
                            PopupMenuButton<String>(
                              tooltip: 'الجودة',
                              initialValue: quality,
                              onSelected: (value) =>
                                  setState(() => quality = value),
                              itemBuilder: (_) => [
                                for (final value in [
                                  'تلقائي 720p',
                                  '1080p',
                                  '720p',
                                  '480p',
                                  '360p'
                                ])
                                  PopupMenuItem(
                                      value: value, child: Text(value)),
                              ],
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8),
                                child: Text('الجودة',
                                    style: TextStyle(color: palette.onHero)),
                              ),
                            ),
                            IconButton(
                              tooltip: 'ملء الشاشة',
                              onPressed: _toggleFullscreen,
                              icon: VectorIcon(GatheringIcon.fullscreen,
                                  size: 24, color: palette.onHero),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (!fullscreen) ...[
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: palette.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.post.title,
                        style: TextStyle(
                            color: palette.ink,
                            fontSize: 20,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 7),
                    Text(widget.post.body,
                        style: TextStyle(color: palette.muted, height: 1.65)),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        StatusPill(
                            label: author.name,
                            icon: GatheringIcon.profile,
                            color: palette.rose),
                        StatusPill(
                            label: album.title,
                            icon: GatheringIcon.album,
                            color: palette.primary),
                        StatusPill(
                            label: 'مشغل تجريبي حتى ربط الوسائط',
                            icon: GatheringIcon.clock,
                            color: palette.warning),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _togglePlay,
                            icon: VectorIcon(
                                playing
                                    ? GatheringIcon.pause
                                    : GatheringIcon.play,
                                size: 20,
                                color: palette.onHero),
                            label: Text(playing ? 'إيقاف مؤقت' : 'تشغيل'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        OutlinedButton(
                          onPressed: () => setState(() {
                            hasError = true;
                            playing = false;
                            timer?.cancel();
                          }),
                          child: const Text('تجربة الخطأ'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        if (state.currentUser?.role == UserRole.visitor) {
          return const EmptyState(
            icon: GatheringIcon.message,
            title: 'الرسائل للأعضاء المسجلين',
            body: 'سجّل الدخول بجوجل عشان تراسل أصحاب الملفات ويردوا عليك.',
          );
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 110),
          children: [
            const SectionTitle(
              title: 'الرسائل',
              subtitle: 'راسل صاحب الملف وهو يقدر يرد عليك داخل التطبيق',
              icon: GatheringIcon.message,
            ),
            const SizedBox(height: 16),
            if (state.conversations.isEmpty)
              const EmptyState(
                icon: GatheringIcon.message,
                title: 'لا توجد محادثات بعد',
                body: 'افتح ملف أي عضو واضغط مراسلة لبدء محادثة.',
              )
            else
              for (final conversation in state.conversations)
                _ConversationTile(state: state, conversation: conversation),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: palette.surfaceSoft,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: palette.border),
              ),
              child: Row(
                children: [
                  VectorIcon(GatheringIcon.shield,
                      size: 26, color: palette.success),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Text(
                      'الرسائل خاصة بين الطرفين. الحظر والإبلاغ متاحان من داخل المحادثة، والمدير يراجع البلاغات فقط.',
                      style: TextStyle(color: palette.muted, height: 1.55),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ConversationTile extends StatelessWidget {
  const _ConversationTile({required this.state, required this.conversation});

  final AppState state;
  final Conversation conversation;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final person = state.userById(conversation.participantId);
    final last = conversation.lastMessage;
    return Card(
      margin: const EdgeInsets.only(bottom: 11),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        leading:
            AvatarBubble(name: person.name, size: 56, seed: person.photoSeed),
        title: Row(
          children: [
            Expanded(
              child: Text(person.name,
                  style: const TextStyle(fontWeight: FontWeight.w800)),
            ),
            if (last != null)
              Text(last.timeLabel,
                  style: TextStyle(color: palette.muted, fontSize: 12)),
          ],
        ),
        subtitle: Text(
          last?.text ?? 'ابدأ المحادثة',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: conversation.unread > 0 ? palette.ink : palette.muted,
            fontWeight:
                conversation.unread > 0 ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
        trailing: conversation.unread > 0
            ? Badge(
                label: Text('${conversation.unread}'),
                backgroundColor: palette.rose,
              )
            : VectorIcon(GatheringIcon.chevron, size: 20, color: palette.muted),
        onTap: () {
          state.markConversationRead(person.id);
          Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => ChatScreen(state: state, participantId: person.id),
          ));
        },
      ),
    );
  }
}

class ChatScreen extends StatefulWidget {
  const ChatScreen(
      {super.key, required this.state, required this.participantId});

  final AppState state;
  final String participantId;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final controller = TextEditingController();
  final scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.state.markConversationRead(widget.participantId);
    });
  }

  @override
  void dispose() {
    controller.dispose();
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final palette = context.palette;
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final person = state.userById(widget.participantId);
        final conversation = state.conversationWith(person.id);
        final blocked = state.blockedUserIds.contains(person.id);
        return Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: InkWell(
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) =>
                    UserProfileScreen(state: state, userId: person.id),
              )),
              child: Row(
                children: [
                  AvatarBubble(
                      name: person.name, size: 42, seed: person.photoSeed),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(person.name,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w800)),
                      Text(person.role.label,
                          style:
                              TextStyle(color: palette.muted, fontSize: 11.5)),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              PopupMenuButton<String>(
                tooltip: 'خيارات المحادثة',
                icon: VectorIcon(GatheringIcon.menu,
                    size: 23, color: palette.primary),
                onSelected: (value) {
                  if (value == 'block') {
                    state.toggleBlock(person.id);
                    showAppMessage(
                        context,
                        state.blockedUserIds.contains(person.id)
                            ? 'تم حظر ${person.name}.'
                            : 'تم إلغاء الحظر.');
                  } else if (value == 'report') {
                    state.reportUser(person.id);
                    showAppMessage(
                        context, 'تم إرسال البلاغ إلى المدير للمراجعة.');
                  } else if (value == 'profile') {
                    Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) =>
                          UserProfileScreen(state: state, userId: person.id),
                    ));
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(
                      value: 'profile', child: Text('عرض الملف الشخصي')),
                  PopupMenuItem(
                      value: 'block',
                      child: Text(blocked ? 'إلغاء الحظر' : 'حظر المستخدم')),
                  const PopupMenuItem(
                      value: 'report', child: Text('إبلاغ عن المحادثة')),
                ],
              ),
            ],
          ),
          body: GatheringContentWidth(
            child: Column(
              children: [
                Expanded(
                  child: conversation.messages.isEmpty
                      ? const EmptyState(
                          icon: GatheringIcon.message,
                          title: 'ابدأ المحادثة',
                          body: 'اكتب أول رسالة وسيصلها إشعار داخل التطبيق.',
                        )
                      : ListView.builder(
                          controller: scrollController,
                          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                          itemCount: conversation.messages.length,
                          itemBuilder: (context, index) {
                            final message = conversation.messages[index];
                            final mine =
                                message.senderId == state.currentUser?.id;
                            return Align(
                              alignment: mine
                                  ? AlignmentDirectional.centerStart
                                  : AlignmentDirectional.centerEnd,
                              child: Container(
                                constraints: BoxConstraints(
                                  maxWidth:
                                      MediaQuery.sizeOf(context).width * 0.78,
                                ),
                                margin: const EdgeInsets.only(bottom: 10),
                                padding:
                                    const EdgeInsets.fromLTRB(15, 11, 15, 9),
                                decoration: BoxDecoration(
                                  color:
                                      mine ? palette.primary : palette.surface,
                                  borderRadius: BorderRadius.only(
                                    topLeft: const Radius.circular(22),
                                    topRight: const Radius.circular(22),
                                    bottomLeft: Radius.circular(mine ? 6 : 22),
                                    bottomRight: Radius.circular(mine ? 22 : 6),
                                  ),
                                  border: Border.all(
                                    color:
                                        mine ? palette.primary : palette.border,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      message.text,
                                      style: TextStyle(
                                        color:
                                            mine ? palette.onHero : palette.ink,
                                        height: 1.55,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          message.timeLabel,
                                          style: TextStyle(
                                            color: mine
                                                ? palette.onHero
                                                    .withValues(alpha: 0.75)
                                                : palette.muted,
                                            fontSize: 11,
                                          ),
                                        ),
                                        if (mine) ...[
                                          const SizedBox(width: 5),
                                          VectorIcon(
                                            message.status == MessageStatus.read
                                                ? GatheringIcon.approved
                                                : GatheringIcon.check,
                                            size: 15,
                                            color: palette.accent,
                                          ),
                                          Text(
                                            message.status == MessageStatus.read
                                                ? 'مقروءة'
                                                : 'تم الإرسال',
                                            style: TextStyle(
                                              color: palette.onHero
                                                  .withValues(alpha: 0.75),
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
                if (blocked)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    color: palette.surfaceSoft,
                    child: Text(
                      'حظرت هذا المستخدم. ألغِ الحظر من القائمة عشان تقدر تراسله تاني.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: palette.muted),
                    ),
                  )
                else
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: TextField(
                              controller: controller,
                              minLines: 1,
                              maxLines: 4,
                              decoration: const InputDecoration(
                                hintText: 'اكتب رسالتك…',
                                prefixIcon:
                                    VectorIcon(GatheringIcon.message, size: 21),
                              ),
                              onSubmitted: (_) => _send(person.id),
                            ),
                          ),
                          const SizedBox(width: 9),
                          FilledButton(
                            onPressed: () => _send(person.id),
                            style: FilledButton.styleFrom(
                              shape: const CircleBorder(),
                              padding: const EdgeInsets.all(15),
                            ),
                            child: VectorIcon(GatheringIcon.send,
                                size: 23, color: palette.onHero),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _send(String participantId) {
    final text = controller.text;
    if (text.trim().isEmpty) return;
    widget.state.sendMessage(participantId, text);
    controller.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent + 120,
          duration:
              GatheringTokens.motion(context, GatheringTokens.motionStandard),
          curve: GatheringTokens.motionCurve,
        );
      }
    });
  }
}
