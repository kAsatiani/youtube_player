import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:youtube_player/video_params.dart';

Future main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const MaterialApp(home: MyApp()));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late String subtitleLanguage;
  final String fallback = 'en';

  String _preferredSubtitleLanguage() {
    final dispatcher = WidgetsBinding.instance.platformDispatcher;
    final locales = dispatcher.locales;

    final Locale locale = locales.isNotEmpty
        ? locales.first
        : dispatcher.locale;

    return _localeToYouTubeLanguage(locale);
  }

  String _localeToYouTubeLanguage(Locale locale) {
    final languageCode = locale.languageCode.trim();
    if (languageCode.isEmpty) {
      return fallback;
    }

    final countryCode = locale.countryCode?.trim();
    if (countryCode != null && countryCode.isNotEmpty) {
      return '${languageCode.toLowerCase()}-${countryCode.toUpperCase()}';
    }

    return languageCode.toLowerCase();
  }

  @override
  void initState() {
    super.initState();
    subtitleLanguage = _preferredSubtitleLanguage();
  }

  @override
  Widget build(BuildContext context) {
    final url = "https://www.youtube.com/watch?v=AyoipgSGhTc";
    return Scaffold(
      extendBody: true,
      body: Iframe(
        videoParams: VideoParams(
          youtubeUrl: url,
          subtitleLanguage: subtitleLanguage,
          autoplay: true,
        ),
      ),
    );
  }
}

class Iframe extends StatefulWidget {
  const Iframe({super.key, required this.videoParams});

  final VideoParams videoParams;
  @override
  State<Iframe> createState() => _IframeState();
}

class _IframeState extends State<Iframe> {
  String get autoPlay => widget.videoParams.autoplay ? "1" : "0";
  String get loadSubtitleAuto =>
      widget.videoParams.loadSubtitleAuto ? "1" : "0";

  String getYoutubeLink() {
    final uri = Uri.parse(widget.videoParams.youtubeUrl);

    final String videoId = switch (uri.host) {
      'www.youtube.com' || 'youtube.com' => uri.queryParameters['v'] ?? '',
      'youtu.be' => uri.pathSegments.isNotEmpty ? uri.pathSegments[0] : '',
      _ => throw Exception('Invalid YouTube URL'),
    };

    final result = Uri.https('www.youtube.com', '/embed/$videoId', {
      'autoplay': autoPlay,
      'cc_load_policy': loadSubtitleAuto,
      'cc_lang_pref': widget.videoParams.subtitleLanguage,
      'hl': widget.videoParams.subtitleLanguage,
      'start': widget.videoParams.startTime.toString(),
    });
    return result.toString();
  }

  String getYouTubeIframeHtml() {
    final url = getYoutubeLink();
    return '''
      <!DOCTYPE html>
      <html>
      <head>
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <meta name="referrer" content="strict-origin-when-cross-origin">
        <style>
          * {
            margin: 0;
            padding: 0;
          }
          body, html {
            height: 100%;
            overflow: hidden;
          }
          .video-container {
            width: 100%;
            height: 100%;
          }
          iframe {
            width: 100%;
            height: 100%;
            border: none;
          }
        </style>
      </head>
      <body>
        <div class="video-container">
          <iframe
            src="$url"
            allow="autoplay"
            allowfullscreen
          ></iframe>
        </div>
      </body>
      </html>
    ''';
  }

  Future<PackageInfo> get _packageInfo async {
    return await PackageInfo.fromPlatform();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: FutureBuilder(
            future: _packageInfo,
            builder: (context, asyncSnapshot) {
              if (asyncSnapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              }
              if (asyncSnapshot.hasError) {
                return Center(child: Text('Error: ${asyncSnapshot.error}'));
              }
              final packageInfo = asyncSnapshot.data!;
              return InAppWebView(
                key: GlobalKey(),
                initialData: InAppWebViewInitialData(
                  data: getYouTubeIframeHtml(),
                  baseUrl: WebUri("https://${packageInfo.packageName}"),
                ),
                initialSettings: InAppWebViewSettings(
                  isInspectable: kDebugMode,
                  mediaPlaybackRequiresUserGesture:
                      !widget.videoParams.autoplay,
                  allowsInlineMediaPlayback: true,
                ),

                onEnterFullscreen: (controller) {
                  SystemChrome.setPreferredOrientations([
                    DeviceOrientation.landscapeLeft,
                    DeviceOrientation.landscapeRight,
                  ]);
                },
                onExitFullscreen: (controller) {
                  SystemChrome.setPreferredOrientations([
                    DeviceOrientation.portraitUp,
                    DeviceOrientation.portraitDown,
                    DeviceOrientation.landscapeLeft,
                    DeviceOrientation.landscapeRight,
                  ]);
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
