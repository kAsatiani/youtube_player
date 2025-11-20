import 'package:flutter/material.dart';
import 'package:youtube_player/enums/subtitle_language.dart';
import 'package:youtube_player/mixin/youtube_mixin.dart';
import 'package:youtube_player/params/video_params.dart';

class YouTubeController with YouTubeMixin {
  final VideoParams videoParams;
  late SubtitleLanguage subtitleLanguage;
  YouTubeController({required this.videoParams}) {
    subtitleLanguage = _getSubtitleLanguageFromParams(videoParams);
  }
  String get autoPlay => videoParams.autoplay ? "1" : "0";
  String get loadSubtitleAuto => videoParams.loadSubtitleAuto ? "1" : "0";

  SubtitleLanguage _getSubtitleLanguageFromParams(VideoParams videoParams) {
    if (videoParams.subtitleLanguage != null) {
      return videoParams.subtitleLanguage!;
    }

    // determine from device locale
    final dispatcher = WidgetsBinding.instance.platformDispatcher;
    final locales = dispatcher.locales;

    final Locale locale =
        locales.isNotEmpty ? locales.first : dispatcher.locale;

    final languageCode = locale.languageCode.trim();
    if (languageCode.isEmpty) {
      return SubtitleLanguage.english;
    }

    final countryCode = locale.countryCode?.trim();
    return SubtitleLanguage.fromLocale(languageCode, countryCode);
  }

  String getYoutubeLink() {
    final videoId = getVideoId(videoParams.youtubeUrl);

    final result = Uri.https('www.youtube.com', '/embed/$videoId', {
      'autoplay': autoPlay,
      'cc_load_policy': loadSubtitleAuto,
      'cc_lang_pref': subtitleLanguage.code,
      'hl': subtitleLanguage.code,
      'start': videoParams.startTime.toString(),
      'enablejsapi': '1',
      'origin': 'https://com.example.youtube_player',
    });

    return result.toString();
  }
}
