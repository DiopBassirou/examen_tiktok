class User {
  final String id;
  final String username;
  final String displayName;
  final String bio;
  final String avatarUrl;
  final int followers;
  final int following;
  final int totalLikes;
  final List<String> videos;

  User({
    required this.id,
    required this.username,
    required this.displayName,
    required this.bio,
    required this.avatarUrl,
    required this.followers,
    required this.following,
    required this.totalLikes,
    required this.videos,
  });
}