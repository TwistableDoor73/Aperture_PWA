class UserModel {
  final int id;
  final String username;
  final String name;
  final String? email;
  final String? mobile;
  final String? bio;
  final String? avatar;
  final int postsCount;
  final int followersCount;
  final int followingCount;
  final bool isFollowedByAuthUser;

  const UserModel({
    required this.id,
    required this.username,
    required this.name,
    this.email,
    this.mobile,
    this.bio,
    this.avatar,
    this.postsCount = 0,
    this.followersCount = 0,
    this.followingCount = 0,
    this.isFollowedByAuthUser = false,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      username: json['username']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString(),
      mobile: json['mobile']?.toString(),
      bio: json['bio']?.toString(),
      avatar: json['avatar']?.toString(),
      postsCount: (json['posts_count'] as num?)?.toInt() ?? 0,
      followersCount: (json['followers_count'] as num?)?.toInt() ?? 0,
      followingCount: (json['following_count'] as num?)?.toInt() ?? 0,
      isFollowedByAuthUser: json['is_followed_by_auth_user'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'name': name,
      'email': email,
      'mobile': mobile,
      'bio': bio,
      'avatar': avatar,
      'posts_count': postsCount,
      'followers_count': followersCount,
      'following_count': followingCount,
      'is_followed_by_auth_user': isFollowedByAuthUser,
    };
  }

  UserModel copyWith({
    int? postsCount,
    int? followersCount,
    int? followingCount,
    bool? isFollowedByAuthUser,
    String? bio,
    String? avatar,
  }) {
    return UserModel(
      id: id,
      username: username,
      name: name,
      email: email,
      mobile: mobile,
      bio: bio ?? this.bio,
      avatar: avatar ?? this.avatar,
      postsCount: postsCount ?? this.postsCount,
      followersCount: followersCount ?? this.followersCount,
      followingCount: followingCount ?? this.followingCount,
      isFollowedByAuthUser: isFollowedByAuthUser ?? this.isFollowedByAuthUser,
    );
  }
}
