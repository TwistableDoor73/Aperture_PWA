class UserProfile {
  const UserProfile({
    required this.fullName,
    required this.username,
    required this.avatarUrl,
    required this.followers,
    required this.likes,
    required this.profileUrl,
  });

  final String fullName;
  final String username;
  final String avatarUrl;
  final int followers;
  final int likes;
  final String profileUrl;
}
