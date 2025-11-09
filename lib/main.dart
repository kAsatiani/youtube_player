import 'dart:async';
import 'package:flutter/material.dart';
import 'package:youtube_player/enums/subtitle_language.dart';
import 'package:youtube_player/widgets/iframe.dart';
import 'package:youtube_player/params/video_params.dart';
import 'package:youtube_player/widgets/dialog.dart';
import 'package:youtube_player/widgets/video_preview.dart';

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
  bool userHasAccepted = false;
  bool shouldShowDialog = true;

  void _handleAccept() {
    setState(() {
      userHasAccepted = true;
      shouldShowDialog = false;
    });
  }

  void _handleDecline() {
    setState(() {
      userHasAccepted = false;
      shouldShowDialog = false;
    });
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (shouldShowDialog) {
        _showCookieConsentDialog(context);
      }
    });
  }

  void _showCookieConsentDialog(BuildContext context) {
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      pageBuilder: (BuildContext context, Animation<double> animation,
          Animation<double> secondaryAnimation) {
        return CookieConsentDialog(
          onAccept: () {
            Navigator.of(context).pop();
            _handleAccept();
          },
          onDecline: () {
            Navigator.of(context).pop();
            _handleDecline();
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final url = "https://www.youtube.com/watch?v=PXb9BUq0Owk";

    return Scaffold(
      extendBody: true,
      body: userHasAccepted
          ? Iframe(
              videoParams: VideoParams(
                youtubeUrl: url,
                subtitleLanguage: SubtitleLanguage.english,
                autoplay: true,
              ),
            )
          : VideoPreview(
              youtubeUrl: url,
              onPlay: () => _showCookieConsentDialog(context),
            ),
    );
  }
}
