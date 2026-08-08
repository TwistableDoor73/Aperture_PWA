class PhotoItem {
  final String id;
  final int postId;
  final String title;
  final String author;
  final String authorAvatar;
  final String imageUrl;
  final String videoUrl;
  final String category;
  final int likes;
  final int views;
  final String cameraModel;
  final String lens;
  final String iso;
  final String aperture;
  final String shutterSpeed;
  final String resolution;
  final String fileSize;
  final bool likedByCurrentUser;

  const PhotoItem({
    required this.id,
    required this.postId,
    required this.title,
    required this.author,
    required this.authorAvatar,
    required this.imageUrl,
    this.videoUrl = '',
    required this.category,
    required this.likes,
    required this.views,
    this.cameraModel = 'Sony Alpha A7 IV',
    this.lens = 'FE 24-70mm F2.8 GM',
    this.iso = 'ISO 100',
    this.aperture = 'f/2.8',
    this.shutterSpeed = '1/500s',
    this.resolution = '6000 x 4000 (24.0 MP)',
    this.fileSize = '18.4 MB',
    this.likedByCurrentUser = false,
  });

  factory PhotoItem.fromJson(Map<String, dynamic> json) {
    final parsedPostId = (json['postId'] ?? json['id']) is int
        ? (json['postId'] ?? json['id']) as int
        : int.tryParse((json['postId'] ?? json['id'] ?? '0').toString()) ?? 0;

    return PhotoItem(
      id: (json['id'] ?? '').toString(),
      postId: parsedPostId,
      title: json['title'] ?? 'Untitled',
      author: json['author'] ?? 'TwistableDoor73',
      authorAvatar: json['authorAvatar'] ?? 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?q=80&w=400&auto=format&fit=crop',
      imageUrl: json['imageUrl'] ?? 'https://images.unsplash.com/photo-1513694203232-719a280e022f?q=80&w=1200&auto=format&fit=crop',
      videoUrl: json['videoUrl'] ?? '',
      category: json['category'] ?? 'General',
      likes: json['likes'] ?? 0,
      views: json['views'] ?? 0,
      cameraModel: json['cameraModel'] ?? 'Sony Alpha A7 IV',
      lens: json['lens'] ?? 'FE 24-70mm F2.8 GM',
      iso: json['iso'] ?? 'ISO 100',
      aperture: json['aperture'] ?? 'f/2.8',
      shutterSpeed: json['shutterSpeed'] ?? '1/500s',
      resolution: json['resolution'] ?? '6000 x 4000',
      fileSize: json['fileSize'] ?? '18.4 MB',
      likedByCurrentUser: json['likedByCurrentUser'] == true,
    );
  }

  PhotoItem copyWith({
    int? likes,
    bool? likedByCurrentUser,
  }) {
    return PhotoItem(
      id: id,
      postId: postId,
      title: title,
      author: author,
      authorAvatar: authorAvatar,
      imageUrl: imageUrl,
      videoUrl: videoUrl,
      category: category,
      likes: likes ?? this.likes,
      views: views,
      cameraModel: cameraModel,
      lens: lens,
      iso: iso,
      aperture: aperture,
      shutterSpeed: shutterSpeed,
      resolution: resolution,
      fileSize: fileSize,
      likedByCurrentUser: likedByCurrentUser ?? this.likedByCurrentUser,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'postId': postId,
      'title': title,
      'author': author,
      'authorAvatar': authorAvatar,
      'imageUrl': imageUrl,
      'videoUrl': videoUrl,
      'category': category,
      'likes': likes,
      'views': views,
      'cameraModel': cameraModel,
      'lens': lens,
      'iso': iso,
      'aperture': aperture,
      'shutterSpeed': shutterSpeed,
      'resolution': resolution,
      'fileSize': fileSize,
      'likedByCurrentUser': likedByCurrentUser,
    };
  }
}
