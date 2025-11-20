import 'package:youtube_player/controllers/youtube_controller.dart';

class YouTubeInAppWebViewController extends YouTubeController {
  YouTubeInAppWebViewController({required super.videoParams});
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
         
          iframe {
            width: 100%;
            height: 100%;
            border: none;
          }
        </style>
      </head>
      <body>
          <iframe
            src="$url"
            allow="autoplay"
            allowfullscreen="1"
          ></iframe>
      </body>
      </html>
    ''';
  }
}
