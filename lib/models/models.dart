const adminEmail='cybenode.site@gmail.com';
bool isAdminEmail(String? email)=>email?.trim().toLowerCase()==adminEmail;
enum UserRole { visitor, member, publisher, admin }

enum PostStatus { pending, approved, rejected }

enum RequestStatus { pending, approved, rejected }

extension UserRoleLabel on UserRole {
  String get label => switch (this) {
        UserRole.visitor => 'زائر',
        UserRole.member => 'عضو',
        UserRole.publisher => 'ناشر معتمد',
        UserRole.admin => 'المدير / CEO',
      };
}

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    required this.role,
    required this.followers,
    required this.following,
    this.bio = '',
    this.isFollowing = false,
    this.photoSeed = 0,
    this.coverSeed = 0,
    this.isPrivate = false,
    this.socialLinks = const {},
    this.photoUrl = '',
  });

  final String id;
  final String name;
  final String username;
  final String email;
  final UserRole role;
  final int followers;
  final int following;
  final String bio;
  final bool isFollowing;
  final int photoSeed;
  final int coverSeed;
  final bool isPrivate;
  final Map<String, String> socialLinks;
  final String photoUrl;

  AppUser copyWith({
    String? name,
    UserRole? role,
    bool? isFollowing,
    String? bio,
    int? photoSeed,
    int? coverSeed,
    bool? isPrivate,
    Map<String, String>? socialLinks,
    int? followers,
    int? following,
    String? photoUrl,
  }) {
    return AppUser(
      id: id,
      name: name ?? this.name,
      username: username,
      email: email,
      role: role ?? this.role,
      followers: followers ?? this.followers,
      following: following ?? this.following,
      bio: bio ?? this.bio,
      isFollowing: isFollowing ?? this.isFollowing,
      photoSeed: photoSeed ?? this.photoSeed,
      coverSeed: coverSeed ?? this.coverSeed,
      isPrivate: isPrivate ?? this.isPrivate,
      socialLinks: socialLinks ?? this.socialLinks,
      photoUrl: photoUrl ?? this.photoUrl,
    );
  }
}

class Album {
  const Album({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.postsCount,
    required this.colorSeed,
    this.ownerId = 'mahmoud',
  });

  final String id;
  final String title;
  final String subtitle;
  final int postsCount;
  final int colorSeed;
  final String ownerId;
}

class PostComment {
  const PostComment({
    required this.id,
    required this.author,
    required this.text,
    required this.timeLabel,
  });

  final String id;
  final String author;
  final String text;
  final String timeLabel;
}

class GatheringPost {
  const GatheringPost({
    required this.id,
    required this.authorId,
    required this.albumId,
    required this.title,
    required this.body,
    required this.timeLabel,
    required this.mediaLabel,
    required this.mediaKind,
    required this.colorSeed,
    required this.status,
    required this.likes,
    required this.loves,
    required this.comments,
    this.liked = false,
    this.loved = false,
    this.saved = false,
    this.imageUrls = const [],
  });

  final String id;
  final String authorId;
  final String albumId;
  final String title;
  final String body;
  final String timeLabel;
  final String mediaLabel;
  final String mediaKind; // image | video
  final int colorSeed;
  final PostStatus status;
  final int likes;
  final int loves;
  final List<PostComment> comments;
  final bool liked;
  final bool loved;
  final bool saved;
  final List<String> imageUrls;

  GatheringPost copyWith({
    PostStatus? status,
    int? likes,
    int? loves,
    List<PostComment>? comments,
    bool? liked,
    bool? loved,
    bool? saved,
    List<String>? imageUrls,
  }) {
    return GatheringPost(
      id: id,
      authorId: authorId,
      albumId: albumId,
      title: title,
      body: body,
      timeLabel: timeLabel,
      mediaLabel: mediaLabel,
      mediaKind: mediaKind,
      colorSeed: colorSeed,
      status: status ?? this.status,
      likes: likes ?? this.likes,
      loves: loves ?? this.loves,
      comments: comments ?? this.comments,
      liked: liked ?? this.liked,
      loved: loved ?? this.loved,
      saved: saved ?? this.saved,
      imageUrls: imageUrls ?? this.imageUrls,
    );
  }
}

class PublisherRequest {
  const PublisherRequest({
    required this.id,
    required this.userId,
    required this.reason,
    required this.timeLabel,
    required this.status,
  });

  final String id;
  final String userId;
  final String reason;
  final String timeLabel;
  final RequestStatus status;

  PublisherRequest copyWith({RequestStatus? status}) {
    return PublisherRequest(
      id: id,
      userId: userId,
      reason: reason,
      timeLabel: timeLabel,
      status: status ?? this.status,
    );
  }
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.timeLabel,
    required this.iconName,
    this.read = false,
  });

  final String id;
  final String title;
  final String body;
  final String timeLabel;
  final String iconName;
  final bool read;

  AppNotification copyWith({bool? read}) {
    return AppNotification(
      id: id,
      title: title,
      body: body,
      timeLabel: timeLabel,
      iconName: iconName,
      read: read ?? this.read,
    );
  }
}


class MediaItem {
  const MediaItem({
    required this.id,
    required this.kind,
    required this.label,
    required this.colorSeed,
    this.durationLabel = '',
  });
  final String id;
  final String kind; // image | video
  final String label;
  final int colorSeed;
  final String durationLabel;
}

enum MessageStatus { sending, sent, read }

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.text,
    required this.timeLabel,
    this.status = MessageStatus.sent,
  });
  final String id;
  final String senderId;
  final String text;
  final String timeLabel;
  final MessageStatus status;
  ChatMessage copyWith({MessageStatus? status}) => ChatMessage(
        id: id,
        senderId: senderId,
        text: text,
        timeLabel: timeLabel,
        status: status ?? this.status,
      );
}

class Conversation {
  const Conversation({
    required this.id,
    required this.participantId,
    required this.messages,
    this.unread = 0,
  });
  final String id;
  final String participantId;
  final List<ChatMessage> messages;
  final int unread;
  ChatMessage? get lastMessage => messages.isEmpty ? null : messages.last;
  Conversation copyWith({List<ChatMessage>? messages, int? unread}) =>
      Conversation(
        id: id,
        participantId: participantId,
        messages: messages ?? this.messages,
        unread: unread ?? this.unread,
      );
}

enum NotificationPermissionState { unknown, granted, denied }
