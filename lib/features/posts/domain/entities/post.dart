class Post {
  const Post({
    required this.localId,
    required this.userId,
    required this.title,
    required this.body,
    required this.isLocal,
    this.remoteId,
  });

  final String localId;
  final int? remoteId;
  final int userId;
  final String title;
  final String body;
  final bool isLocal;
}
