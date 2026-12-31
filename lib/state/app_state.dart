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

  GatheringSeason get season => resolveSeason(seasonalMode);
  GatheringPalette get palette => GatheringPalette.ofSeason(season);

  void setSeasonalMode(SeasonalMode mode) {
    seasonalMode = mode;
    notifyListeners();
  }

  bool get isAdmin => currentUser?.role == UserRole.admin;
  bool get canPublish =>
      currentUser?.role == UserRole.admin ||
      currentUser?.role == UserRole.publisher;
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
    users = await repository.loadUsers();
    albums = await repository.loadAlbums();
    posts = await repository.loadPosts();
    requests = await repository.loadPublisherRequests();
    notifications = await repository.loadNotifications();
    conversations = await repository.loadConversations();
    loading = false;
    notifyListeners();
  }

  AppUser userById(String id) =>
      users.firstWhere((u) => u.id == id, orElse: () => users.first);

  Album albumById(String id) =>
      albums.firstWhere((a) => a.id == id, orElse: () => albums.first);

  Future<void> signInDemo() async {
    currentUser = await repository.signInWithGoogleDemo();
    signedIn = true;
    notifyListeners();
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
    _replacePost(post.copyWith(
      liked: !post.liked,
      likes: post.likes + (post.liked ? -1 : 1),
    ));
  }

  void toggleLove(GatheringPost post) {
    _replacePost(post.copyWith(
      loved: !post.loved,
      loves: post.loves + (post.loved ? -1 : 1),
    ));
  }

  void toggleSaved(GatheringPost post) {
    _replacePost(post.copyWith(saved: !post.saved));
  }

  void addComment(GatheringPost post, String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty || currentUser == null) return;
    _replacePost(post.copyWith(comments: [
      ...post.comments,
      PostComment(
        id: 'c${DateTime.now().millisecondsSinceEpoch}',
        author: currentUser!.name,
        text: trimmed,
        timeLabel: 'الآن',
      ),
    ]));
  }

  void toggleFollow(AppUser user) {
    users = users
        .map((u) => u.id == user.id
            ? u.copyWith(isFollowing: !u.isFollowing)
            : u)
        .toList();
    notifyListeners();
  }

  void requestPublisher(String reason) {
    if (currentUser == null) return;
    requests = [
      PublisherRequest(
        id: 'r${DateTime.now().millisecondsSinceEpoch}',
        userId: currentUser!.id,
        reason: reason.trim().isEmpty
            ? 'أريد أن أصبح ناشرًا معتمدًا في اللمة الحلوة.'
            : reason.trim(),
        timeLabel: 'الآن',
        status: RequestStatus.pending,
      ),
      ...requests,
    ];
    notifyListeners();
  }

  void createPendingPost({
    required String title,
    required String body,
    required String albumId,
    required String mediaKind,
  }) {
    if (currentUser == null) return;
    posts = [
      GatheringPost(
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
      ),
      ...posts,
    ];
    notifyListeners();
  }

  void reviewPost(GatheringPost post, bool approved) {
    _replacePost(post.copyWith(
      status: approved ? PostStatus.approved : PostStatus.rejected,
    ));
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
  }

  void setUserRole(AppUser user, UserRole role) {
    users = users
        .map((u) => u.id == user.id ? u.copyWith(role: role) : u)
        .toList();
    if (currentUser?.id == user.id) {
      currentUser = currentUser!.copyWith(role: role);
    }
    notifyListeners();
  }

  void markNotificationsRead() {
    notifications = notifications.map((n) => n.copyWith(read: true)).toList();
    notifyListeners();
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
  }) {
    final me = currentUser;
    if (me == null) return;
    final updated = me.copyWith(
      name: name.trim().isEmpty ? me.name : name.trim(),
      bio: bio.trim(),
      photoSeed: photoSeed,
      isPrivate: isPrivate,
      socialLinks: socialLinks,
    );
    currentUser = updated;
    users = users.map((u) => u.id == me.id ? updated : u).toList();
    notifyListeners();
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
  }

  void markConversationRead(String participantId) {
    conversations = conversations
        .map((c) => c.participantId == participantId
            ? c.copyWith(unread: 0)
            : c)
        .toList();
    notifyListeners();
  }

  void toggleBlock(String userId) {
    if (!blockedUserIds.remove(userId)) blockedUserIds.add(userId);
    notifyListeners();
  }

  void reportUser(String userId) {
    reportedUserIds.add(userId);
    notifyListeners();
  }
}
