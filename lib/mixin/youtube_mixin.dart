mixin YouTubeMixin {
  String getVideoId(String youtubeUrl) {
    final uri = Uri.parse(youtubeUrl);

    return switch (uri.host) {
      'www.youtube.com' || 'youtube.com' => uri.queryParameters['v'] ?? '',
      'youtu.be' => uri.pathSegments.isNotEmpty ? uri.pathSegments[0] : '',
      _ => throw Exception('Invalid YouTube URL'),
    };
  }
}
