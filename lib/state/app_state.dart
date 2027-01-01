import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/repository.dart';
import '../design/seasonal_theme.dart';
import '../models/models.dart';

class AppState extends ChangeNotifier {
  AppState(this.repository);

  final GatheringRepository repository;

  bool loading = true;
  bool signedIn = false;
  AppUser? currentUser;
  List<AppUser> users = [];
  List<Album> albums = [];
  List<GatheringPost> posts = [];
  List<PublisherRequest> requests = [];
  List<AppNotification> notifications = [];
  List<Conversation> conversations = [];
  NotificationPermissionState notificationPermission =
      NotificationPermissionState.unknown;
  bool notificationsEnabled = true;
  final Set<String> blockedUserIds = {};
  final Set<String> reportedUserIds = {};
  String? selectedAlbumId;
  SeasonalMode seasonalMode = SeasonalMode.auto;
  bool signingIn = false;
  String? authError;
  bool get isDemo => repository.isDemo;

  GatheringSeason get season => resolveSeason(seasonalMode);
  GatheringPalette get palette => GatheringPalette.ofSeason(season);

  void setSeasonalMode(SeasonalMode mode) {
    seasonalMode = mode;
    notifyListeners();
    unawaited(repository.saveSettings(seasonalMode: mode.name));
  }

  bool get isAdmin => currentUser?.role == UserRole.admin || isAdminEmail(currentUser?.email);
  bool get canPublish =>
      isAdmin || currentUser?.role == UserRole.publisher;
  int get unreadNotifications => notifications.where((n) => !n.read).length;
  List<GatheringPost> get approvedPosts => posts
      .where((p) => p.status == PostStatus.approved)
      .where((p) => selectedAlbumId == null || p.albumId == selectedAlbumId)
      .toList();
  List<GatheringPost> get savedPosts =>
      posts.where((p) => p.saved && p.status == PostStatus.approved).toList();
  List<GatheringPost> get pendingPosts =>
      posts.where((p) => p.status == PostStatus.pending).toList();
  List<PublisherRequest> get pendingRequests =>
      requests.where((r) => r.status == RequestStatus.pending).toList();

  Future<void> load() async {
    try {
      final restored = await repository.restoreSession();
      if (restored != null) {
        currentUser = restored;
        signedIn = true;
      }
    } catch (_) {
      // A failed restore must never block the login screen.
    }
    users = await repository.loadUsers();
    albums = await repository.loadAlbums();
    posts = await repository.loadPosts();
    requests = await repository.loadPublisherRequests();
    notifications = await repository.loadNotifications();
    conversations = await repository.loadConversations();
    if (currentUser != null && !users.any((u) => u.id == currentUser!.id)) {
      users = [currentUser!, ...users];
    }
    loading = false;
    notifyListeners();
  }

  AppUser userById(String id) =>
      users.firstWhere((u) => u.id == id, orElse: () => users.first);

  Album albumById(String id) =>
      albums.firstWhere((a) => a.id == id, orElse: () => albums.first);

  Future<void> signInDemo() => signInWithGoogle();

  Future<void> signInWithGoogle() async {
    if (signingIn) return;
    signingIn = true;
    authError = null;
    notifyListeners();
    try {
      currentUser = await repository.signInWithGoogle();
      signedIn = currentUser != null;
      if (signedIn) {
        // Reload so role, follows, saved posts and conversations reflect
        // the signed-in account instead of the visitor snapshot.
        loading = true;
        notifyListeners();
        await load();
      }
    } catch (e) {
      final detail = e.toString().replaceFirst('Bad state: ', '').trim();
      authError = detail.isEmpty
          ? 'تعذر تسجيل الدخول بـ Google. اتأكد من النت وحاول تاني.'
          : detail;
    } finally {
      signingIn = false;
      loading = false;
      notifyListeners();
    }
  }

  void continueAsVisitor() {
    signedIn = true;
    currentUser = const AppUser(
      id: 'visitor',
      name: 'زائر',
      username: 'visitor',
      email: '',
      role: UserRole.visitor,
      followers: 0,
      following: 0,
    );
    notifyListeners();
  }

  void signOut() {
    signedIn = false;
    currentUser = null;
    notifyListeners();
    unawaited(repository.signOut());
  }

  /// Demo-only helper so Mahmoud can preview every role from one APK.
  void switchDemoRole(UserRole role) {
    final base = switch (role) {
      UserRole.admin => users.firstWhere((u) => u.id == 'mahmoud'),
      UserRole.publisher => users.firstWhere((u) => u.id == 'sara'),
      UserRole.member => users.firstWhere((u) => u.id == 'omar'),
      UserRole.visitor => const AppUser(
          id: 'visitor',
          name: 'زائر',
          username: 'visitor',
          email: '',
          role: UserRole.visitor,
          followers: 0,
          following: 0,
        ),
    };
    currentUser = base;
    signedIn = true;
    notifyListeners();
  }

  void selectAlbum(String? id) {
    selectedAlbumId = id;
    notifyListeners();
  }

  void _replacePost(GatheringPost updated) {
    posts = posts.map((p) => p.id == updated.id ? updated : p).toList();
    notifyListeners();
  }

  void toggleLike(GatheringPost post) {
    final updated = post.copyWith(
      liked: !post.liked,
      likes: post.likes + (post.liked ? -1 : 1),
    );
    _replacePost(updated);
    unawaited(repository.saveReaction(updated));
  }

  void toggleLove(GatheringPost post) {
    final updated = post.copyWith(
      loved: !post.loved,
      loves: post.loves + (post.loved ? -1 : 1),
    );
    _replacePost(updated);
    unawaited(repository.saveReaction(updated));
  }

  void toggleSaved(GatheringPost post) {
    final updated = post.copyWith(saved: !post.saved);
    _replacePost(updated);
    unawaited(repository.saveSaved(updated));
  }

  void addComment(GatheringPost post, String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty || currentUser == null) return;
    final comment = PostComment(
      id: 'c${DateTime.now().millisecondsSinceEpoch}',
      author: currentUser!.name,
      text: trimmed,
      timeLabel: 'الآن',
    );
    _replacePost(post.copyWith(comments: [...post.comments, comment]));
    unawaited(repository.addComment(post, comment));
  }

  void toggleFollow(AppUser user) {
    final updated = user.copyWith(isFollowing: !user.isFollowing);
    users = users.map((u) => u.id == user.id ? updated : u).toList();
    notifyListeners();
    unawaited(repository.saveFollow(updated));
  }

  void requestPublisher(String reason) {
    if (currentUser == null) return;
    final request = PublisherRequest(
      id: 'r${DateTime.now().millisecondsSinceEpoch}',
      userId: currentUser!.id,
      reason: reason.trim().isEmpty
          ? 'أريد أن أصبح ناشرًا معتمدًا في اللمة الحلوة.'
          : reason.trim(),
      timeLabel: 'الآن',
      status: RequestStatus.pending,
    );
    requests = [request, ...requests];
    notifyListeners();
    unawaited(repository.createPublisherRequest(request));
  }

  void createPendingPost({
    required String title,
    required String body,
    required String albumId,
    required String mediaKind,
    List<String> imageUrls = const [],
  }) {
    if (currentUser == null) return;
    final post = GatheringPost(
      id: 'p${DateTime.now().millisecondsSinceEpoch}',
      authorId: currentUser!.id,
      albumId: albumId,
      title: title.trim(),
      body: body.trim(),
      timeLabel: 'الآن',
      mediaLabel: mediaKind == 'video' ? 'فيديو قيد المراجعة' : 'صورة قيد المراجعة',
      mediaKind: mediaKind,
      colorSeed: posts.length,
      status: PostStatus.pending,
      likes: 0,
      loves: 0,
      comments: const [],
      imageUrls: imageUrls,
    );
    posts = [post, ...posts];
    notifyListeners();
    unawaited(repository.createPost(post));
  }

  void reviewPost(GatheringPost post, bool approved) {
    final updated = post.copyWith(
      status: approved ? PostStatus.approved : PostStatus.rejected,
    );
    _replacePost(updated);
    unawaited(repository.reviewPost(updated));
  }

  void reviewRequest(PublisherRequest request, bool approved) {
    requests = requests
        .map((r) => r.id == request.id
            ? r.copyWith(
                status:
                    approved ? RequestStatus.approved : RequestStatus.rejected)
            : r)
        .toList();
    if (approved) {
      users = users
          .map((u) =>
              u.id == request.userId ? u.copyWith(role: UserRole.publisher) : u)
          .toList();
    }
    notifyListeners();
    unawaited(repository.reviewRequest(request.copyWith(
      status: approved ? RequestStatus.approved : RequestStatus.rejected,
    )));
  }

  void setUserRole(AppUser user, UserRole role) {
    users = users
        .map((u) => u.id == user.id ? u.copyWith(role: role) : u)
        .toList();
    if (currentUser?.id == user.id) {
      currentUser = currentUser!.copyWith(role: role);
    }
    notifyListeners();
    unawaited(repository.setUserRole(user.copyWith(role: role)));
  }

  void markNotificationsRead() {
    notifications = notifications.map((n) => n.copyWith(read: true)).toList();
    notifyListeners();
    unawaited(repository.markNotificationsRead());
  }
  int get unreadMessages =>
      conversations.fold(0, (sum, c) => sum + c.unread);

  bool canViewProfile(AppUser user) {
    if (!user.isPrivate) return true;
    final me = currentUser;
    if (me == null) return false;
    return me.id == user.id || me.role == UserRole.admin || user.isFollowing;
  }

  List<GatheringPost> postsByAuthor(String authorId) {
    final author = userById(authorId);
    if (!canViewProfile(author)) return const [];
    return posts
        .where((p) => p.authorId == authorId && p.status == PostStatus.approved)
        .toList();
  }

  List<Album> albumsByOwner(String ownerId) =>
      albums.where((a) => a.ownerId == ownerId).toList();

  /// Demo follow graph derived from the seeded users. Real follows come
  /// from RTDB `follows/{uid}/following` after Firebase is connected.
  List<AppUser> followersOf(AppUser user) => users
      .where((u) => u.id != user.id && (u.isFollowing || u.role != UserRole.visitor))
      .take(4)
      .toList();

  List<AppUser> followingOf(AppUser user) =>
      users.where((u) => u.id != user.id).take(3).toList();

  void updateProfile({
    required String name,
    required String bio,
    required int photoSeed,
    required bool isPrivate,
    required Map<String, String> socialLinks,
    String? photoUrl,
  }) {
    final me = currentUser;
    if (me == null) return;
    final updated = me.copyWith(
      name: name.trim().isEmpty ? me.name : name.trim(),
      bio: bio.trim(),
      photoSeed: photoSeed,
      isPrivate: isPrivate,
      socialLinks: socialLinks,
      photoUrl: photoUrl ?? me.photoUrl,
    );
    currentUser = updated;
    users = users.map((u) => u.id == me.id ? updated : u).toList();
    notifyListeners();
    unawaited(repository.updateProfile(updated));
  }

  /// Demo permission flow. Production: request POST_NOTIFICATIONS at
  /// runtime (Android 13+) and register the FCM token through the Worker.
  void requestNotificationPermission({required bool granted}) {
    notificationPermission = granted
        ? NotificationPermissionState.granted
        : NotificationPermissionState.denied;
    notificationsEnabled = granted;
    notifyListeners();
  }

  void setNotificationsEnabled(bool enabled) {
    notificationsEnabled = enabled;
    unawaited(repository.saveSettings(notificationsEnabled: enabled));
    if (enabled &&
        notificationPermission == NotificationPermissionState.unknown) {
      notificationPermission = NotificationPermissionState.granted;
    }
    notifyListeners();
  }

  Conversation conversationWith(String participantId) {
    return conversations.firstWhere(
      (c) => c.participantId == participantId,
      orElse: () => Conversation(
        id: 'conv-$participantId',
        participantId: participantId,
        messages: const [],
      ),
    );
  }

  void sendMessage(String participantId, String text) {
    final me = currentUser;
    final trimmed = text.trim();
    if (me == null || me.role == UserRole.visitor || trimmed.isEmpty) return;
    if (blockedUserIds.contains(participantId)) return;
    final message = ChatMessage(
      id: 'm${DateTime.now().millisecondsSinceEpoch}',
      senderId: me.id,
      text: trimmed,
      timeLabel: 'الآن',
      status: MessageStatus.read,
    );
    var found = false;
    conversations = conversations.map((c) {
      if (c.participantId != participantId) return c;
      found = true;
      return c.copyWith(messages: [...c.messages, message], unread: 0);
    }).toList();
    if (!found) {
      conversations = [
        Conversation(
          id: 'conv-$participantId',
          participantId: participantId,
          messages: [message],
        ),
        ...conversations,
      ];
    }
    notifyListeners();
    unawaited(repository.sendMessage(participantId, message));
  }

  void markConversationRead(String participantId) {
    conversations = conversations
        .map((c) => c.participantId == participantId
            ? c.copyWith(unread: 0)
            : c)
        .toList();
    notifyListeners();
    unawaited(repository.markConversationRead(participantId));
  }

  void toggleBlock(String userId) {
    final blocked = !blockedUserIds.remove(userId);
    if (blocked) blockedUserIds.add(userId);
    notifyListeners();
    unawaited(repository.saveBlock(userId, blocked));
  }

  void reportUser(String userId) {
    reportedUserIds.add(userId);
    notifyListeners();
    unawaited(repository.reportUser(userId));
  }
}
