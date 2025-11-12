import 'package:flutter/material.dart';
import 'package:youtube_player/mixin/youtube_mixin.dart';

class VideoPreview extends StatelessWidget with YouTubeMixin {
  final String youtubeUrl;
  final VoidCallback onPlay;

  const VideoPreview({
    super.key,
    required this.youtubeUrl,
    required this.onPlay,
  });

  @override
  Widget build(BuildContext context) {
    final videoId = getVideoId(youtubeUrl);
    final thumbnailUrl = "https://img.youtube.com/vi/$videoId/hqdefault.jpg";

    return Scaffold(
      body: SafeArea(
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: GestureDetector(
            onTap: onPlay,
            child: Container(
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: NetworkImage(thumbnailUrl),
                  fit: BoxFit.cover,
                ),
              ),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.play_arrow,
                    color: Colors.white,
                    size: 40,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
