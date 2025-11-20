import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:youtube_player/controllers/youtube_webview_controller.dart';
import 'package:youtube_player/params/video_params.dart';

class Iframe extends StatefulWidget {
  const Iframe({super.key, required this.videoParams});

  final VideoParams videoParams;

  @override
  State<Iframe> createState() => _IframeState();
}

class _IframeState extends State<Iframe> {
  late YouTubeWebViewController _youtubeWebViewController;
  bool loading = true;
  bool _isFullScreen = false;
  final GlobalKey _webViewKey = GlobalKey();

  @override
  void initState() {
    super.initState();

    _youtubeWebViewController = YouTubeWebViewController(
      videoParams: widget.videoParams,
      onPageFinished: () {
        setState(() {
          loading = false;
        });
      },
      onFullscreenChange: (isFullscreen) async {
        _isFullScreen = isFullscreen;
        if (isFullscreen) {
          await _lockLandscape();
          if (kDebugMode) {
            print('Locked orientation to landscape (fullscreen entered)');
          }
        } else {
          await _restoreOrientations();
          if (kDebugMode) {
            print('Restored dynamic orientations (fullscreen exited)');
          }
        }
      },
    );
  }

  Future<void> _lockLandscape() async {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  Future<void> _restoreOrientations() async {
    await SystemChrome.setPreferredOrientations(DeviceOrientation.values);
  }

  @override
  void dispose() {
    if (_isFullScreen) {
      _restoreOrientations();
    }
    super.dispose();
  }

  final dummyText = List.filled(60,
          'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed non risus. Suspendisse lectus tortor, dignissim sit amet, adipiscing nec, ultricies sed, dolor. Cras elementum ultrices diam. Maecenas ligula massa, varius a, semper congue, euismod non, mi. Vivamus lacinia odio vitae vestibulum vestibulum. Cras venenatis euismod malesuada. Integer feugiat, augue in dapibus faucibus, nunc sem fermentum urna, non facilisis nunc lorem a justo. Donec at dui nec ipsum efficitur viverra. Proin rutrum, quam nec fermentum dapibus, libero arcu cursus augue, vitae placerat nibh tortor vitae elit.')
      .join('\n\n');
  @override
  Widget build(BuildContext context) {
    return Scaffold(body: OrientationBuilder(builder: (context, orientation) {
      final isLandscape = orientation == Orientation.landscape;
      Widget videoWidget = WebViewWidget(
        /// needed in order to avoid video pause when rotating device
        key: _webViewKey,
        controller: _youtubeWebViewController.controller,
      );

      if (loading) {
        return const Center(child: CircularProgressIndicator());
      }
      if (isLandscape) {
        return videoWidget;
      }

      return SafeArea(
        child: CustomScrollView(slivers: [
          SliverToBoxAdapter(
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: videoWidget,
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                dummyText,
                style: const TextStyle(fontSize: 16),
              ),
            ),
          )
        ]),
      );
    }));
  }
}
