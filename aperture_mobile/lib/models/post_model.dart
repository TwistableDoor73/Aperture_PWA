import 'photo_metadata_model.dart';
import 'user_model.dart';

class PostModel {
  final int id;
  final int userId;
  final String imageUrl;
  final String? description;
  final String? createdAt;
  final int likesCount;
  final int? commentsCount;
  final bool likedByCurrentUser;
  final UserModel? user;
  final PhotoMetadataModel? photoMetadata;

  const PostModel({
    required this.id,
    required this.userId,
    required this.imageUrl,
    this.description,
    this.createdAt,
    this.likesCount = 0,
    this.commentsCount,
    this.likedByCurrentUser = false,
    this.user,
    this.photoMetadata,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      userId: (json['user_id'] as num?)?.toInt() ?? 0,
      imageUrl: json['image_url']?.toString() ?? '',
      description: json['description']?.toString(),
      createdAt: json['created_at']?.toString(),
      likesCount: (json['likes_count'] as num?)?.toInt() ?? 0,
      commentsCount: (json['comments_count'] as num?)?.toInt(),
      likedByCurrentUser: json['liked_by_current_user'] == true,
      user: json['user'] is Map<String, dynamic>
          ? UserModel.fromJson(json['user'] as Map<String, dynamic>)
          : null,
      photoMetadata: json['photo_metadata'] is Map<String, dynamic>
          ? PhotoMetadataModel.fromJson(json['photo_metadata'] as Map<String, dynamic>)
          : null,
    );
  }

  PostModel copyWith({
    int? likesCount,
    bool? likedByCurrentUser,
  }) {
    return PostModel(
      id: id,
      userId: userId,
      imageUrl: imageUrl,
      description: description,
      createdAt: createdAt,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount,
      likedByCurrentUser: likedByCurrentUser ?? this.likedByCurrentUser,
      user: user,
      photoMetadata: photoMetadata,
    );
  }
}
