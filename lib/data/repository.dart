import '../models/models.dart';

/// Data boundary for the app.
///
/// Production uses FirebaseRepository; [DemoRepository] remains for tests/offline fallback. Mahmoud selected Firebase
/// project `group-afc70` with Realtime Database `group-afc70-default-rtdb`.
/// Implement this same interface with Firebase Auth + Realtime Database
/// (Firestore is not assumed enabled), and call the Cloudflare Worker for every
/// secret or privileged operation (media review, signed URLs, Telegram,
/// Supabase service-role work and admin notifications).
///
/// Never put a Telegram bot token, Supabase service-role key, Firebase
/// service-account key or any other secret inside the APK.
abstract interface class GatheringRepository {
  bool get isDemo;
  Future<AppUser?> signInWithGoogle();
  Future<AppUser?> restoreSession();
  Future<void> signOut();
  Future<List<AppUser>> loadUsers();
  Future<List<Album>> loadAlbums();
  Future<List<GatheringPost>> loadPosts();
  Future<List<PublisherRequest>> loadPublisherRequests();
  Future<List<AppNotification>> loadNotifications();
  Future<List<Conversation>> loadConversations();
  Future<void> saveReaction(GatheringPost post);
  Future<void> saveSaved(GatheringPost post);
  Future<void> addComment(GatheringPost post, PostComment comment);
  Future<void> saveFollow(AppUser user);
  Future<void> createPublisherRequest(PublisherRequest request);
  Future<void> createPost(GatheringPost post);
  Future<void> reviewPost(GatheringPost post);
  Future<void> reviewRequest(PublisherRequest request);
  Future<void> setUserRole(AppUser user);
  Future<void> markNotificationsRead();
  Future<void> updateProfile(AppUser user);
  Future<void> sendMessage(String participantId, ChatMessage message);
  Future<void> markConversationRead(String participantId);
  Future<void> saveBlock(String userId, bool blocked);
  Future<void> reportUser(String userId);
  Future<void> saveSettings({String? seasonalMode, bool? notificationsEnabled});
}

class DemoRepository implements GatheringRepository {
  @override
  bool get isDemo => true;

  @override
  Future<AppUser?> signInWithGoogle() async => demoUsers.first;

  @override
  Future<AppUser?> restoreSession() async => null;

  @override
  Future<void> signOut() async {}

  @override
  Future<void> saveReaction(GatheringPost post) async {}
  @override
  Future<void> saveSaved(GatheringPost post) async {}
  @override
  Future<void> addComment(GatheringPost post, PostComment comment) async {}
  @override
  Future<void> saveFollow(AppUser user) async {}
  @override
  Future<void> createPublisherRequest(PublisherRequest request) async {}
  @override
  Future<void> createPost(GatheringPost post) async {}
  @override
  Future<void> reviewPost(GatheringPost post) async {}
  @override
  Future<void> reviewRequest(PublisherRequest request) async {}
  @override
  Future<void> setUserRole(AppUser user) async {}
  @override
  Future<void> markNotificationsRead() async {}
  @override
  Future<void> updateProfile(AppUser user) async {}
  @override
  Future<void> sendMessage(String participantId, ChatMessage message) async {}
  @override
  Future<void> markConversationRead(String participantId) async {}
  @override
  Future<void> saveBlock(String userId, bool blocked) async {}
  @override
  Future<void> reportUser(String userId) async {}
  @override
  Future<void> saveSettings(
      {String? seasonalMode, bool? notificationsEnabled}) async {}

  @override
  Future<List<AppUser>> loadUsers() async => List.of(demoUsers);

  @override
  Future<List<Album>> loadAlbums() async => List.of(demoAlbums);

  @override
  Future<List<GatheringPost>> loadPosts() async => List.of(demoPosts);

  @override
  Future<List<PublisherRequest>> loadPublisherRequests() async =>
      List.of(demoRequests);

  @override
  Future<List<AppNotification>> loadNotifications() async =>
      List.of(demoNotifications);

  @override
  Future<List<Conversation>> loadConversations() async =>
      List.of(demoConversations);
}

const demoUsers = <AppUser>[
  AppUser(
    id: 'mahmoud',
    name: 'محمود مصطفى',
    username: 'mahmoud',
    email: 'demo-admin@example.com',
    role: UserRole.admin,
    followers: 128,
    following: 12,
    bio: 'مؤسس اللمة الحلوة ومدير المناسبات. أجمع الحبايب في مكان واحد آمن.',
    photoSeed: 0,
    socialLinks: {'instagram': '@7oud3.js', 'telegram': '@cybe_node'},
  ),
  AppUser(
    id: 'sara',
    name: 'سارة أحمد',
    username: 'sara',
    email: 'sara@example.com',
    role: UserRole.publisher,
    followers: 86,
    following: 31,
    bio: 'أوثق لحظات العيلة والمناسبات بالصور والفيديو.',
    photoSeed: 1,
    socialLinks: {'instagram': '@sara.gathering'},
  ),
  AppUser(
    id: 'omar',
    name: 'عمر خالد',
    username: 'omar',
    email: 'omar@example.com',
    role: UserRole.member,
    followers: 24,
    following: 40,
    bio: 'عضو في اللمة الحلوة.',
    photoSeed: 2,
  ),
  AppUser(
    id: 'nour',
    name: 'نور الدين',
    username: 'nour',
    email: 'nour@example.com',
    role: UserRole.member,
    followers: 18,
    following: 27,
    bio: 'أحب صور المناسبات العائلية.',
    photoSeed: 3,
    isPrivate: true,
  ),
  AppUser(
    id: 'layla',
    name: 'ليلى حسن',
    username: 'layla',
    email: 'layla@example.com',
    role: UserRole.publisher,
    followers: 64,
    following: 22,
    bio: 'ناشرة معتمدة لأعياد الميلاد والمناسبات.',
    photoSeed: 4,
  ),
];

const demoAlbums = <Album>[
  Album(
    id: 'family',
    title: 'لمة العيلة',
    subtitle: 'أجمل لحظاتنا مع بعض',
    postsCount: 24,
    colorSeed: 0,
    ownerId: 'mahmoud',
  ),
  Album(
    id: 'weddings',
    title: 'أفراح ومناسبات',
    subtitle: 'صور وفيديوهات الاحتفالات',
    postsCount: 18,
    colorSeed: 1,
    ownerId: 'sara',
  ),
  Album(
    id: 'birthdays',
    title: 'أعياد ميلاد',
    subtitle: 'ذكريات لا تُنسى',
    postsCount: 12,
    colorSeed: 2,
    ownerId: 'layla',
  ),
  Album(
    id: 'trips',
    title: 'رحلات وخروجات',
    subtitle: 'أماكن وضحك ولمة حلوة',
    postsCount: 9,
    colorSeed: 3,
    ownerId: 'sara',
  ),
];

const demoPosts = <GatheringPost>[
  GatheringPost(
    id: 'p1',
    authorId: 'mahmoud',
    albumId: 'family',
    title: 'أحلى لمة في أول السنة',
    body:
        'بداية جديدة ولمة تجمعنا على الخير. كل سنة وانتوا طيبين، وربنا يديم المحبة والضحكة الحلوة.',
    timeLabel: 'منذ ساعتين',
    mediaLabel: 'صورة جماعية للعيلة',
    mediaKind: 'image',
    colorSeed: 0,
    status: PostStatus.approved,
    likes: 42,
    loves: 31,
    comments: [
      PostComment(
        id: 'c1',
        author: 'سارة أحمد',
        text: 'ربنا يديم اللمة الحلوة دايمًا.',
        timeLabel: 'منذ ساعة',
      ),
      PostComment(
        id: 'c2',
        author: 'عمر خالد',
        text: 'صورة جميلة جدًا، كل سنة وانتوا طيبين.',
        timeLabel: 'منذ 40 دقيقة',
      ),
    ],
  ),
  GatheringPost(
    id: 'p2',
    authorId: 'sara',
    albumId: 'weddings',
    title: 'ليلة من أجمل الليالي',
    body: 'أجواء الفرح واللمة والضحك… لحظات تستاهل تتحفظ وتتشارك مع الحبايب.',
    timeLabel: 'أمس',
    mediaLabel: 'فيديو من الفرح',
    mediaKind: 'video',
    colorSeed: 1,
    status: PostStatus.approved,
    likes: 58,
    loves: 74,
    comments: [
      PostComment(
        id: 'c3',
        author: 'ليلى حسن',
        text: 'ألف مبروك، ربنا يسعدهم.',
        timeLabel: 'أمس',
      ),
    ],
  ),
  GatheringPost(
    id: 'p3',
    authorId: 'layla',
    albumId: 'birthdays',
    title: 'عيد ميلاد سعيد',
    body: 'يوم مليان فرحة ومفاجآت حلوة. عقبال مية سنة في صحة وسعادة.',
    timeLabel: 'منذ يومين',
    mediaLabel: 'صورة عيد الميلاد',
    mediaKind: 'image',
    colorSeed: 2,
    status: PostStatus.approved,
    likes: 36,
    loves: 49,
    comments: [],
  ),
  GatheringPost(
    id: 'p4',
    authorId: 'sara',
    albumId: 'trips',
    title: 'خروجة على النيل',
    body: 'هواء حلو ولمة أحلى. دي من اللحظات اللي بتفكرنا إن البساطة هي أجمل حاجة.',
    timeLabel: 'منذ 3 أيام',
    mediaLabel: 'فيديو الخروجة',
    mediaKind: 'video',
    colorSeed: 3,
    status: PostStatus.approved,
    likes: 29,
    loves: 22,
    comments: [],
  ),
  GatheringPost(
    id: 'p5',
    authorId: 'omar',
    albumId: 'family',
    title: 'منشور بانتظار المراجعة',
    body: 'هذا منشور تجريبي يوضح أن المحتوى لا يظهر للجمهور قبل موافقة المدير.',
    timeLabel: 'منذ 15 دقيقة',
    mediaLabel: 'صورة قيد المراجعة',
    mediaKind: 'image',
    colorSeed: 4,
    status: PostStatus.pending,
    likes: 0,
    loves: 0,
    comments: [],
  ),
  GatheringPost(
    id: 'p6',
    authorId: 'nour',
    albumId: 'weddings',
    title: 'فيديو بانتظار الاعتماد',
    body: 'فيديو تجريبي داخل قائمة مراجعة الأدمن.',
    timeLabel: 'منذ ساعة',
    mediaLabel: 'فيديو قيد المراجعة',
    mediaKind: 'video',
    colorSeed: 5,
    status: PostStatus.pending,
    likes: 0,
    loves: 0,
    comments: [],
  ),
];

const demoRequests = <PublisherRequest>[
  PublisherRequest(
    id: 'r1',
    userId: 'omar',
    reason: 'أريد نشر صور مناسبات العيلة وتوثيق اللحظات الجميلة.',
    timeLabel: 'منذ 30 دقيقة',
    status: RequestStatus.pending,
  ),
  PublisherRequest(
    id: 'r2',
    userId: 'nour',
    reason: 'أحب التصوير وأريد مشاركة صور الخروجات والمناسبات.',
    timeLabel: 'منذ ساعتين',
    status: RequestStatus.pending,
  ),
];

const demoNotifications = <AppNotification>[
  AppNotification(
    id: 'n1',
    title: 'منشور جديد في لمة العيلة',
    body: 'نشر محمود مصطفى: أحلى لمة في أول السنة.',
    timeLabel: 'منذ ساعتين',
    iconName: 'post',
  ),
  AppNotification(
    id: 'n2',
    title: 'تعليق جديد',
    body: 'علّقت سارة أحمد على منشورك.',
    timeLabel: 'منذ ساعة',
    iconName: 'comment',
  ),
  AppNotification(
    id: 'n3',
    title: 'طلب نشر جديد',
    body: 'قدّم عمر خالد طلبًا ليصبح ناشرًا معتمدًا.',
    timeLabel: 'منذ 30 دقيقة',
    iconName: 'request',
  ),
];


const demoConversations = <Conversation>[
  Conversation(
    id: 'conv-sara',
    participantId: 'sara',
    unread: 2,
    messages: [
      ChatMessage(id: 'm1', senderId: 'sara', text: 'أهلًا محمود، جهزت صور ليلة الفرح.', timeLabel: '10:20', status: MessageStatus.read),
      ChatMessage(id: 'm2', senderId: 'mahmoud', text: 'تمام يا سارة، ابعتيها في ألبوم الأفراح وهراجعها.', timeLabel: '10:24', status: MessageStatus.read),
      ChatMessage(id: 'm3', senderId: 'sara', text: 'نشرتها وبانتظار موافقتك.', timeLabel: '10:31'),
      ChatMessage(id: 'm4', senderId: 'sara', text: 'فيه فيديو قصير كمان من نفس الليلة.', timeLabel: '10:32'),
    ],
  ),
  Conversation(
    id: 'conv-omar',
    participantId: 'omar',
    unread: 0,
    messages: [
      ChatMessage(id: 'm5', senderId: 'omar', text: 'قدمت طلب عشان أبقى ناشر معتمد.', timeLabel: 'أمس', status: MessageStatus.read),
      ChatMessage(id: 'm6', senderId: 'mahmoud', text: 'وصلني الطلب وهراجعه في لوحة التحكم.', timeLabel: 'أمس', status: MessageStatus.read),
    ],
  ),
  Conversation(
    id: 'conv-layla',
    participantId: 'layla',
    unread: 1,
    messages: [
      ChatMessage(id: 'm7', senderId: 'layla', text: 'صور عيد الميلاد بقت جاهزة في الألبوم.', timeLabel: 'منذ ساعة'),
    ],
  ),
];
