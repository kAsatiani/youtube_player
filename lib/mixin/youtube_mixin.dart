mixin YouTubeMixin {
  String getVideoId(String youtubeUrl) {
    final uri = Uri.parse(youtubeUrl);
    if (uri.host.contains('youtube.com')) {
      return uri.queryParameters['v'] ?? '';
    }
    throw Exception('Invalid YouTube URL');
  }
}
