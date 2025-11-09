import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';
import 'package:youtube_player/mixin/youtube_mixin.dart';
import 'package:youtube_player/params/video_params.dart';
import 'package:youtube_player/enums/subtitle_language.dart';

class Iframe extends StatefulWidget {
  const Iframe({super.key, required this.videoParams});

  final VideoParams videoParams;

  @override
  State<Iframe> createState() => _IframeState();
}

class _IframeState extends State<Iframe> with YouTubeMixin {
  late final WebViewController _controller;
  late final PlatformWebViewControllerCreationParams params;
  late final SubtitleLanguage _subtitleLanguage;

  String get autoPlay => widget.videoParams.autoplay ? "1" : "0";
  String get loadSubtitleAuto =>
      widget.videoParams.loadSubtitleAuto ? "1" : "0";

  SubtitleLanguage _getSubtitleLanguage() {
    if (widget.videoParams.subtitleLanguage != null) {
      return widget.videoParams.subtitleLanguage!;
    }

    // determine from device locale
    return _getLanguageFromLocale();
  }

  SubtitleLanguage _getLanguageFromLocale() {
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

  @override
  void initState() {
    super.initState();

    _subtitleLanguage = _getSubtitleLanguage();

    /// added platform-specific WebView controller creation parameters for video autoplay support
    late final PlatformWebViewControllerCreationParams params;
    if (WebViewPlatform.instance is WebKitWebViewPlatform) {
      params = WebKitWebViewControllerCreationParams(
        allowsInlineMediaPlayback: true,
        mediaTypesRequiringUserAction: widget.videoParams.autoplay
            ? const <PlaybackMediaTypes>{}
            : const <PlaybackMediaTypes>{
                PlaybackMediaTypes.video,
                PlaybackMediaTypes.audio
              },
      );
    } else {
      params = const PlatformWebViewControllerCreationParams();
    }

    _controller = WebViewController.fromPlatformCreationParams(params);

    _controller
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onWebResourceError: (WebResourceError error) {
            if (kDebugMode) {
              print('WebView error: ${error.description}');
              print('Error URL: ${error.url}');
              print('Error code: ${error.errorCode}');
            }
          },
          onNavigationRequest: (NavigationRequest request) {
            if (kDebugMode) {
              print('Navigation request to: ${request.url}');
            }
            return NavigationDecision.navigate;
          },
          onPageStarted: (String url) {
            if (kDebugMode) {
              print('Page started loading: $url');
            }
          },
          onPageFinished: (String url) {
            if (kDebugMode) {
              print('Page finished loading: $url');
            }
          },
        ),
      );

    if (_controller.platform is AndroidWebViewController) {
      AndroidWebViewController.enableDebugging(true);
      (_controller.platform as AndroidWebViewController)
          .setMediaPlaybackRequiresUserGesture(!widget.videoParams.autoplay);
    }

    /// this is need in order to play video otherwise we get error 153
    _controller.loadHtmlString(getYouTubeIframeHtml(),
        baseUrl: 'https://com.example.youtube_player');
  }

  String getYoutubeLink() {
    final videoId = getVideoId(widget.videoParams.youtubeUrl);

    final result = Uri.https('www.youtube-nocookie.com', '/embed/$videoId', {
      'autoplay': autoPlay,
      'cc_load_policy': loadSubtitleAuto,
      'cc_lang_pref': _subtitleLanguage.code,
      'hl': _subtitleLanguage.code,
      'start': widget.videoParams.startTime.toString(),
    });

    return result.toString();
  }

  String getYouTubeIframeHtml() {
    final url = getYoutubeLink();
    final html = '''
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
            allow="autoplay; encrypted-media; picture-in-picture; fullscreen"
            allowfullscreen
            frameborder="0"
          ></iframe>
        </div>
      </body>
      </html>
    ''';

    if (kDebugMode) {
      print('Generated HTML for WebView:');
      print(html);
    }

    return html;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: WebViewWidget(controller: _controller),
        ),
      ),
    );
  }
}
