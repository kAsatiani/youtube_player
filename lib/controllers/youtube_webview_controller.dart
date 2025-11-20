import 'package:flutter/foundation.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';
import 'package:youtube_player/controllers/youtube_controller.dart';

class YouTubeWebViewController extends YouTubeController {
  late WebViewController _controller;
  final VoidCallback? onPageFinished;
  final void Function(bool isFullscreen)? onFullscreenChange;
  YouTubeWebViewController({
    required super.videoParams,
    this.onPageFinished,
    this.onFullscreenChange,
  }) {
    _initializeController();
  }

  WebViewController get controller => _controller;

  void _initializeController() {
    late PlatformWebViewControllerCreationParams params;

    if (WebViewPlatform.instance is WebKitWebViewPlatform) {
      params = WebKitWebViewControllerCreationParams(
        allowsInlineMediaPlayback: true,
        mediaTypesRequiringUserAction: videoParams.autoplay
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
      ..addJavaScriptChannel(
        'FlutterFullscreen',
        onMessageReceived: (JavaScriptMessage message) {
          final isFullscreen = message.message == 'true';
          if (kDebugMode) {
            print('Fullscreen changed: $isFullscreen');
          }
          onFullscreenChange?.call(isFullscreen);
        },
      )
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
            onPageFinished?.call();
          },
        ),
      );

    if (_controller.platform is AndroidWebViewController) {
      AndroidWebViewController.enableDebugging(true);
      (_controller.platform as AndroidWebViewController)
          .setMediaPlaybackRequiresUserGesture(!videoParams.autoplay);
    }

    /// This is needed in order to play video otherwise we get error 153
    _controller.loadHtmlString(
      _getYouTubeIframeHtml(),
      baseUrl: 'https://com.example.youtube_player',
    );
  }

  String _getYouTubeIframeHtml() {
    final videoId = getVideoId(videoParams.youtubeUrl);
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
          #player {
            width: 100%;
            height: 100%;
          }
        </style>
        <script src="https://www.youtube.com/iframe_api"></script>
      </head>
      <body>
        <div id="player"></div>
        <script>
          var player;
          function onYouTubeIframeAPIReady() {
            player = new YT.Player('player', {
              height: '100%',
              width: '100%',
              videoId: '$videoId',
              playerVars: {
                'autoplay': $autoPlay,
                'cc_load_policy': $loadSubtitleAuto,
                'cc_lang_pref': '${subtitleLanguage.code}',
                'hl': '${subtitleLanguage.code}',
                'start': ${videoParams.startTime},
                'enablejsapi': 1,
                'origin': 'https://com.example.youtube_player',
              },
              events: {
                'onReady': onPlayerReady,
                'onStateChange': onPlayerStateChange
              }
            });
          }

          function onPlayerReady(event) {
            console.log('YouTube player ready');
            document.addEventListener('fullscreenchange', handleFullscreenChange);
            document.addEventListener('webkitfullscreenchange', handleFullscreenChange);
          }

          function onPlayerStateChange(event) {
            console.log('Player state changed:', event.data);
          }

          function handleFullscreenChange() {
            var isFullScreen = !!(document.fullscreenElement || document.webkitFullscreenElement || document.msFullscreenElement);
            console.log('Fullscreen changed:', isFullScreen);
            
            if (window.FlutterFullscreen) {
              FlutterFullscreen.postMessage(isFullScreen.toString());
            }
            
            if (isFullScreen && player ) {
              player.playVideo();
            }
          }
        </script>
      </body>
      </html>
    ''';

    if (kDebugMode) {
      print('Generated HTML for WebView:');
      print(html);
    }

    return html;
  }
}
