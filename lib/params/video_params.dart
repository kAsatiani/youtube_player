import 'package:youtube_player/enums/subtitle_language.dart';

class VideoParams {
  final String youtubeUrl;
  final SubtitleLanguage? subtitleLanguage;
  bool autoplay;
  int startTime;
  bool loadSubtitleAuto;

  VideoParams({
    required this.youtubeUrl,
    this.subtitleLanguage,
    this.autoplay = true,
    this.startTime = 0,
    this.loadSubtitleAuto = true,
  });
}
