import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../models/models.dart';
import 'repository.dart';

/// Real Firebase implementation for project `group-afc70`.
///
/// Auth is Google Sign-In exchanged for a Firebase credential. Data lives in
/// Realtime Database `group-afc70-default-rtdb`. Reads that fail (offline,
/// rules not published yet, empty database) fall back to the bundled demo
/// content so the app never opens on a blank screen; writes always target
/// Firebase and surface failures to the caller.
class FirebaseRepository implements GatheringRepository {
  FirebaseRepository({FirebaseAuth? auth, FirebaseDatabase? database})
      : _auth = auth ?? FirebaseAuth.instance,
        _db = database ??
            FirebaseDatabase.instanceFor(
              app: Firebase.app(),
              databaseURL:
                  'https://group-afc70-default-rtdb.firebaseio.com',
            );

  /// Web OAuth client from google-services.json (client_type 3). Required by
  /// google_sign_in on Android to mint an ID token Firebase accepts.
  static const _serverClientId =
      '504522407451-ovdkus70pabogm6l3d0706dqma77n614.apps.googleusercontent.com';

  final FirebaseAuth _auth;
  final FirebaseDatabase _db;
  bool _googleReady = false;
  AppUser? _cachedUser;

  @override
  bool get isDemo => false;

  DatabaseReference _ref(String path) => _db.ref(path);
  String? get _uid => _auth.currentUser?.uid;

  Future<void> _ensureGoogle() async {
    if (_googleReady) return;
    await GoogleSignIn.instance.initialize(serverClientId: _serverClientId);
    _googleReady = true;
  }

  @override
  Future<AppUser?> signInWithGoogle() async {
    try {
      await _ensureGoogle();
      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) {
        throw StateError('Google لم يرجع رمز دخول. جرّب تاني.');
      }
      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final result = await _auth.signInWithCredential(credential);
      final user = result.user;
      if (user == null) throw StateError('تعذر تسجيل الدخول إلى Firebase.');
      try {
        return await _upsertProfile(user);
      } catch (_) {
        // Authentication succeeded; a profile-node failure must not make the
        // user appear signed out. Keep the Firebase identity and retry the
        // profile upsert on the next session restore.
        final fallback = _fromAuthUser(user, UserRole.member);
        _cachedUser = fallback;
        return fallback;
      }
    } on FirebaseAuthException catch (e) {
      throw StateError('فشل تسجيل الدخول (${e.code}). ${e.message ?? ''}'.trim());
    } on GoogleSignInException catch (e) {
      throw StateError('فشل دخول Google (${e.code.name}). ${e.description ?? ''}'.trim());
    }
  }

  @override
  Future<AppUser?> restoreSession() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    try {
      return await _upsertProfile(user);
    } catch (_) {
      // Offline with a cached Firebase session: keep the user signed in with
      // the identity Firebase already holds on device.
      final fallback = _fromAuthUser(user, UserRole.member);
      _cachedUser = fallback;
      return fallback;
    }
  }

  @override
  Future<void> signOut() async {
    _cachedUser = null;
    try {
      await _ensureGoogle();
      await GoogleSignIn.instance.signOut();
    } catch (_) {
      // Firebase sign-out below is the authoritative one.
    }
    await _auth.signOut();
  }

  AppUser _fromAuthUser(User user, UserRole role) {
    final email = user.email ?? '';
    return AppUser(
      id: user.uid,
      name: user.displayName?.trim().isNotEmpty == true
          ? user.displayName!.trim()
          : 'عضو اللمة الحلوة',
      username: email.contains('@') ? email.split('@').first : user.uid,
      email: email,
      role: isAdminEmail(email) ? UserRole.admin : role,
      followers: 0,
      following: 0,
      photoSeed: user.uid.hashCode.abs() % 6,
    );
  }

  Future<AppUser> _upsertProfile(User user) async {
    final snap = await _ref('users/${user.uid}').get();
    if (snap.exists && snap.value is Map) {
      final parsed = _parseUser(user.uid, _asMap(snap.value));
      final merged = AppUser(
        id: parsed.id,
        name: parsed.name,
        username: parsed.username,
        email: user.email ?? parsed.email,
        role: isAdminEmail(user.email) ? UserRole.admin : parsed.role,
        followers: parsed.followers,
        following: parsed.following,
        bio: parsed.bio,
        isFollowing: parsed.isFollowing,
        photoSeed: parsed.photoSeed,
        coverSeed: parsed.coverSeed,
        isPrivate: parsed.isPrivate,
        socialLinks: parsed.socialLinks,
        photoUrl: parsed.photoUrl,
      );
      _cachedUser = merged;
      return merged;
    }
    final created = _fromAuthUser(user, UserRole.member);
    // Email is deliberately not stored in the publicly readable profile node.
    await _ref('users/${user.uid}').set(_userMap(created));
    _cachedUser = created;
    return created;
  }

  Map<String, Object?> _userMap(AppUser u) => {
        'name': u.name,
        'username': u.username,
        'role': u.role.name,
        'bio': u.bio,
        'photoSeed': u.photoSeed,
        'coverSeed': u.coverSeed,
        'isPrivate': u.isPrivate,
        'socialLinks': u.socialLinks,
        'photoUrl': u.photoUrl,
        'updatedAt': ServerValue.timestamp,
      };

  Map<String, dynamic> _asMap(Object? value) =>
      value is Map ? value.map((k, v) => MapEntry(k.toString(), v)) : {};

  int _asInt(Object? v) => v is num ? v.toInt() : 0;
  bool _asBool(Object? v) => v == true;
  List<String> _asStringList(Object? v) => v is List ? v.map((e)=>e.toString()).where((e)=>e.isNotEmpty).toList() : v is Map ? v.values.map((e)=>e.toString()).toList() : const [];
  String _asString(Object? v, [String fallback = '']) =>
      v is String && v.isNotEmpty ? v : fallback;

  UserRole _role(Object? v) => switch (v) {
        'admin' => UserRole.admin,
        'publisher' => UserRole.publisher,
        'visitor' => UserRole.visitor,
        _ => UserRole.member,
      };

  AppUser _parseUser(String id, Map<String, dynamic> m) {
    final links = _asMap(m['socialLinks'])
        .map((k, v) => MapEntry(k, v.toString()));
    return AppUser(
      id: id,
      name: _asString(m['name'], 'عضو اللمة الحلوة'),
      username: _asString(m['username'], id),
      email: _asString(m['email']),
      role: _role(m['role']),
      followers: _asInt(m['followers']),
      following: _asInt(m['following']),
      bio: _asString(m['bio']),
      photoSeed: _asInt(m['photoSeed']) % 6,
      coverSeed: _asInt(m['coverSeed']) % 6,
      isPrivate: _asBool(m['isPrivate']),
      socialLinks: links,
      photoUrl: _asString(m['photoUrl']),
    );
  }

  Future<Map<String, dynamic>> _children(String path) async {
    final snap = await _ref(path).get();
    return _asMap(snap.value);
  }

  @override
  Future<List<AppUser>> loadUsers() async {
    try {
      final raw = await _children('users');
      if (raw.isEmpty) return _withCurrent(List.of(demoUsers));
      var users = raw.entries
          .map((e) => _parseUser(e.key, _asMap(e.value)))
          .toList();
      // Follow graph + counts from the public follows node.
      try {
        final follows = await _children('follows');
        final mine = _uid == null
            ? const <String>{}
            : _asMap(_asMap(follows[_uid])['following']).keys.toSet();
        users = users.map((u) {
          final followingCount =
              _asMap(_asMap(follows[u.id])['following']).length;
          final followerCount = follows.values
              .where((v) => _asMap(_asMap(v)['following']).containsKey(u.id))
              .length;
          return u.copyWith(
            isFollowing: mine.contains(u.id),
            followers: followerCount,
            following: followingCount,
          );
        }).toList();
      } catch (_) {}
      return _withCurrent(users);
    } catch (_) {
      return _withCurrent(List.of(demoUsers));
    }
  }

  List<AppUser> _withCurrent(List<AppUser> users) {
    final me = _cachedUser;
    if (me != null && !users.any((u) => u.id == me.id)) {
      return [me, ...users];
    }
    return users;
  }

  @override
  Future<List<Album>> loadAlbums() async {
    try {
      final raw = await _children('albums');
      if (raw.isEmpty) {
        // Seed the starter albums once an admin is signed in; members and
        // visitors simply see the bundled defaults until then.
        if (_cachedUser?.role == UserRole.admin) {
          for (final album in demoAlbums) {
            await _ref('albums/${album.id}').set({
              'title': album.title,
              'subtitle': album.subtitle,
              'postsCount': album.postsCount,
              'colorSeed': album.colorSeed,
              'ownerId': _uid,
            });
          }
        }
        return List.of(demoAlbums);
      }
      return raw.entries.map((e) {
        final m = _asMap(e.value);
        return Album(
          id: e.key,
          title: _asString(m['title'], 'ألبوم'),
          subtitle: _asString(m['subtitle']),
          postsCount: _asInt(m['postsCount']),
          colorSeed: _asInt(m['colorSeed']) % 6,
          ownerId: _asString(m['ownerId'], 'mahmoud'),
        );
      }).toList();
    } catch (_) {
      return List.of(demoAlbums);
    }
  }

  GatheringPost _parsePost(String id, Map<String, dynamic> m) {
    return GatheringPost(
      id: id,
      authorId: _asString(m['authorId']),
      albumId: _asString(m['albumId'], 'family'),
      title: _asString(m['title']),
      body: _asString(m['body']),
      timeLabel: _asString(m['timeLabel'], 'الآن'),
      mediaLabel: _asString(m['mediaLabel'], 'صورة'),
        imageUrls: _asStringList(m['imageUrls']),
      mediaKind: _asString(m['mediaKind'], 'image'),
      colorSeed: _asInt(m['colorSeed']) % 6,
      status: switch (m['status']) {
        'approved' => PostStatus.approved,
        'rejected' => PostStatus.rejected,
        _ => PostStatus.pending,
      },
      likes: _asInt(m['likes']),
      loves: _asInt(m['loves']),
      comments: const [],
    );
  }

  Future<GatheringPost> _hydratePost(GatheringPost post) async {
    var likes = post.likes;
    var loves = post.loves;
    var liked = false;
    var loved = false;
    var saved = false;
    var comments = post.comments;
    try {
      final reactions = await _children('reactions/${post.id}');
      likes = reactions.values.where((v) => _asMap(v)['like'] == true).length;
      loves = reactions.values.where((v) => _asMap(v)['love'] == true).length;
      final mine = _uid == null ? const {} : _asMap(reactions[_uid]);
      liked = mine['like'] == true;
      loved = mine['love'] == true;
    } catch (_) {}
    try {
      final raw = await _children('comments/${post.id}');
      comments = raw.entries.map((e) {
        final m = _asMap(e.value);
        return PostComment(
          id: e.key,
          author: _asString(m['author'], 'عضو'),
          text: _asString(m['text']),
          timeLabel: _asString(m['timeLabel'], 'الآن'),
        );
      }).toList();
    } catch (_) {}
    if (_uid != null) {
      try {
        saved = (await _ref('savedPosts/$_uid/${post.id}').get()).exists;
      } catch (_) {}
    }
    return post.copyWith(
      likes: likes,
      loves: loves,
      liked: liked,
      loved: loved,
      saved: saved,
      comments: comments,
    );
  }

  @override
  Future<List<GatheringPost>> loadPosts() async {
    try {
      final ids = <String>{};
      ids.addAll((await _children('feed')).keys);
      if (_uid != null) {
        try {
          ids.addAll((await _children('userPosts/$_uid')).keys);
        } catch (_) {}
      }
      if (_cachedUser?.role == UserRole.admin) {
        try {
          final pending = await _ref('posts')
              .orderByChild('status')
              .equalTo('pending')
              .get();
          ids.addAll(_asMap(pending.value).keys);
        } catch (_) {}
      }
      if (ids.isEmpty) return List.of(demoPosts);
      final posts = <GatheringPost>[];
      for (final id in ids) {
        try {
          final snap = await _ref('posts/$id').get();
          if (snap.exists) {
            posts.add(await _hydratePost(_parsePost(id, _asMap(snap.value))));
          }
        } catch (_) {}
      }
      return posts.isEmpty ? List.of(demoPosts) : posts;
    } catch (_) {
      return List.of(demoPosts);
    }
  }

  @override
  Future<List<PublisherRequest>> loadPublisherRequests() async {
    if (_uid == null) return const [];
    try {
      Map<String, dynamic> raw;
      if (_cachedUser?.role == UserRole.admin) {
        raw = await _children('publisherRequests');
      } else {
        final ids = (await _children('userPublisherRequests/$_uid')).keys;
        raw = {};
        for (final id in ids) {
          final snap = await _ref('publisherRequests/$id').get();
          if (snap.exists) raw[id] = snap.value;
        }
      }
      return raw.entries.map((e) {
        final m = _asMap(e.value);
        return PublisherRequest(
          id: e.key,
          userId: _asString(m['userId']),
          reason: _asString(m['reason']),
          timeLabel: _asString(m['timeLabel'], 'الآن'),
          status: switch (m['status']) {
            'approved' => RequestStatus.approved,
            'rejected' => RequestStatus.rejected,
            _ => RequestStatus.pending,
          },
        );
      }).toList();
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<List<AppNotification>> loadNotifications() async {
    if (_uid == null) return const [];
    try {
      final raw = await _children('notifications/$_uid');
      return raw.entries.map((e) {
        final m = _asMap(e.value);
        return AppNotification(
          id: e.key,
          title: _asString(m['title']),
          body: _asString(m['body']),
          timeLabel: _asString(m['timeLabel'], 'الآن'),
          iconName: _asString(m['iconName'], 'post'),
          read: _asBool(m['read']),
        );
      }).toList();
    } catch (_) {
      return const [];
    }
  }

  String _conversationId(String otherUid) {
    final pair = [_uid!, otherUid]..sort();
    return '${pair[0]}_${pair[1]}';
  }

  @override
  Future<List<Conversation>> loadConversations() async {
    if (_uid == null) return const [];
    try {
      final ids = (await _children('userConversations/$_uid')).keys;
      final conversations = <Conversation>[];
      for (final id in ids) {
        try {
          final meta = _asMap((await _ref('conversations/$id').get()).value);
          final participants = _asMap(meta['participants']).keys;
          final other = participants.firstWhere((p) => p != _uid,
              orElse: () => '');
          if (other.isEmpty) continue;
          final rawMessages = _asMap(meta['messages']);
          final messages = rawMessages.entries.map((e) {
            final m = _asMap(e.value);
            return ChatMessage(
              id: e.key,
              senderId: _asString(m['senderId']),
              text: _asString(m['text']),
              timeLabel: _asString(m['timeLabel'], 'الآن'),
              status: switch (m['status']) {
                'read' => MessageStatus.read,
                'sending' => MessageStatus.sending,
                _ => MessageStatus.sent,
              },
            );
          }).toList();
          final unread = messages
              .where((m) =>
                  m.senderId != _uid && m.status != MessageStatus.read)
              .length;
          conversations.add(Conversation(
            id: id,
            participantId: other,
            messages: messages,
            unread: unread,
          ));
        } catch (_) {}
      }
      return conversations;
    } catch (_) {
      return const [];
    }
  }

  // ---- Writes -------------------------------------------------------------

  @override
  Future<void> saveReaction(GatheringPost post) async {
    if (_uid == null) return;
    await _ref('reactions/${post.id}/$_uid')
        .set({'like': post.liked, 'love': post.loved});
  }

  @override
  Future<void> saveSaved(GatheringPost post) async {
    if (_uid == null) return;
    final ref = _ref('savedPosts/$_uid/${post.id}');
    if (post.saved) {
      await ref.set(true);
    } else {
      await ref.remove();
    }
  }

  @override
  Future<void> addComment(GatheringPost post, PostComment comment) async {
    if (_uid == null) return;
    await _ref('comments/${post.id}/${comment.id}').set({
      'authorId': _uid,
      'author': comment.author,
      'text': comment.text,
      'timeLabel': comment.timeLabel,
      'createdAt': ServerValue.timestamp,
    });
  }

  @override
  Future<void> saveFollow(AppUser user) async {
    if (_uid == null) return;
    final ref = _ref('follows/$_uid/following/${user.id}');
    if (user.isFollowing) {
      await ref.set(true);
    } else {
      await ref.remove();
    }
  }

  @override
  Future<void> createPublisherRequest(PublisherRequest request) async {
    if (_uid == null) return;
    await _ref('publisherRequests/${request.id}').set({
      'userId': _uid,
      'reason': request.reason,
      'timeLabel': request.timeLabel,
      'status': 'pending',
      'createdAt': ServerValue.timestamp,
    });
    await _ref('userPublisherRequests/$_uid/${request.id}').set(true);
  }

  @override
  Future<void> createPost(GatheringPost post) async {
    if (_uid == null) return;
    await _ref('posts/${post.id}').set({
      'authorId': _uid,
      'albumId': post.albumId,
      'title': post.title,
      'body': post.body,
      'timeLabel': post.timeLabel,
      'mediaLabel': post.mediaLabel,
      'imageUrls': post.imageUrls,
      'mediaKind': post.mediaKind,
      'colorSeed': post.colorSeed,
      'status': 'pending',
      'createdAt': ServerValue.timestamp,
    });
    await _ref('userPosts/$_uid/${post.id}').set(true);
  }

  @override
  Future<void> reviewPost(GatheringPost post) async {
    await _ref('posts/${post.id}/status').set(post.status.name);
    final feedRef = _ref('feed/${post.id}');
    if (post.status == PostStatus.approved) {
      await feedRef.set(true);
    } else {
      await feedRef.remove();
    }
  }

  @override
  Future<void> reviewRequest(PublisherRequest request) async {
    await _ref('publisherRequests/${request.id}/status')
        .set(request.status.name);
    if (request.status == RequestStatus.approved) {
      await _ref('users/${request.userId}/role').set('publisher');
    }
  }

  @override
  Future<void> setUserRole(AppUser user) async {
    await _ref('users/${user.id}/role').set(user.role.name);
  }

  @override
  Future<void> markNotificationsRead() async {
    if (_uid == null) return;
    final raw = await _children('notifications/$_uid');
    for (final id in raw.keys) {
      await _ref('notifications/$_uid/$id/read').set(true);
    }
  }

  @override
  Future<void> updateProfile(AppUser user) async {
    if (_uid == null || user.id != _uid) return;
    _cachedUser = user;
    await _ref('users/${user.id}').update(_userMap(user));
  }

  @override
  Future<void> sendMessage(String participantId, ChatMessage message) async {
    if (_uid == null) return;
    final id = _conversationId(participantId);
    final meta = await _ref('conversations/$id/participants').get();
    if (!meta.exists) {
      await _ref('conversations/$id/participants')
          .set({_uid!: true, participantId: true});
      await _ref('userConversations/$_uid/$id').set(true);
      await _ref('userConversations/$participantId/$id').set(true);
    }
    await _ref('conversations/$id/messages/${message.id}').set({
      'senderId': _uid,
      'recipientId': participantId,
      'text': message.text,
      'timeLabel': message.timeLabel,
      'status': 'sent',
      'createdAt': ServerValue.timestamp,
    });
    await _ref('conversations/$id/updatedAt').set(ServerValue.timestamp);
  }

  @override
  Future<void> markConversationRead(String participantId) async {
    if (_uid == null) return;
    final id = _conversationId(participantId);
    try {
      final raw = await _children('conversations/$id/messages');
      for (final entry in raw.entries) {
        final m = _asMap(entry.value);
        if (m['senderId'] != _uid && m['status'] != 'read') {
          await _ref('conversations/$id/messages/${entry.key}/status')
              .set('read');
        }
      }
    } catch (_) {}
  }

  @override
  Future<void> saveBlock(String userId, bool blocked) async {
    if (_uid == null) return;
    final ref = _ref('blocks/$_uid/$userId');
    if (blocked) {
      await ref.set(true);
    } else {
      await ref.remove();
    }
  }

  @override
  Future<void> reportUser(String userId) async {
    if (_uid == null) return;
    final id = 'rep${DateTime.now().millisecondsSinceEpoch}';
    await _ref('reports/$id').set({
      'reporterId': _uid,
      'reportedUserId': userId,
      'status': 'pending',
      'createdAt': ServerValue.timestamp,
    });
  }

  @override
  Future<void> saveSettings(
      {String? seasonalMode, bool? notificationsEnabled}) async {
    if (_uid == null) return;
    final values = <String, Object?>{
      if (seasonalMode != null) 'seasonalMode': seasonalMode,
      if (notificationsEnabled != null)
        'notificationsEnabled': notificationsEnabled,
    };
    if (values.isNotEmpty) {
      await _ref('userSettings/$_uid').update(values);
    }
  }
}
