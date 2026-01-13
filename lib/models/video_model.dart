class Video {
  final String id;
  final String title;
  final String description;
  final String videoUrl;
  final String thumbnailUrl;
  final String music;
  final String creator;
  final String creatorAvatar;
  final int likes;
  final int comments;
  final int shares;
  final int views;
  final DateTime timestamp;
  final List<String> hashtags;
  final Duration duration;
  bool isLiked;

  Video({
    required this.id,
    required this.title,
    required this.description,
    required this.videoUrl,
    required this.thumbnailUrl,
    required this.music,
    required this.creator,
    required this.creatorAvatar,
    required this.likes,
    required this.comments,
    required this.shares,
    required this.views,
    required this.timestamp,
    required this.hashtags,
    required this.duration,
    this.isLiked = false,
  });

  Video copyWith({
    bool? isLiked,
    int? likes,
    int? comments,
    int? shares,
  }) {
    return Video(
      id: id,
      title: title,
      description: description,
      videoUrl: videoUrl,
      thumbnailUrl: thumbnailUrl,
      music: music,
      creator: creator,
      creatorAvatar: creatorAvatar,
      likes: likes ?? this.likes,
      comments: comments ?? this.comments,
      shares: shares ?? this.shares,
      views: views,
      timestamp: timestamp,
      hashtags: hashtags,
      duration: duration,
      isLiked: isLiked ?? this.isLiked,
    );
  }
}