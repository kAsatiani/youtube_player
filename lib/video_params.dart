class VideoParams {
  final String youtubeUrl;
  final String subtitleLanguage;
  bool autoplay;
  int startTime;
  bool loadSubtitleAuto;

  VideoParams({
    required this.youtubeUrl,
    required this.subtitleLanguage,
    this.autoplay = true,
    this.startTime = 0,
    this.loadSubtitleAuto = true,
  });
}
