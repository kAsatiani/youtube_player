import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

const String text =
    'This video player uses cookies and similar technologies to improve your experience. Do you accept the use of cookies?';

class CookieConsentDialog extends StatelessWidget {
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  const CookieConsentDialog({
    super.key,
    required this.onAccept,
    required this.onDecline,
  });

  @override
  Widget build(BuildContext context) {
    return Platform.isIOS
        ? CupertinoCookieDialog(onAccept: onAccept, onDecline: onDecline)
        : AndroidCookieDialog(onAccept: onAccept, onDecline: onDecline);
  }
}

class CupertinoCookieDialog extends StatelessWidget {
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  const CupertinoCookieDialog({
    super.key,
    required this.onAccept,
    required this.onDecline,
  });

  @override
  Widget build(BuildContext context) {
    return CupertinoAlertDialog(
      title: const Text('Cookie Consent'),
      content: const Text(
        text,
      ),
      actions: <Widget>[
        CupertinoDialogAction(
          isDestructiveAction: true,
          onPressed: onDecline,
          child: const Text('Decline'),
        ),
        CupertinoDialogAction(
          isDefaultAction: true,
          onPressed: onAccept,
          child: const Text('Accept'),
        ),
      ],
    );
  }
}

class AndroidCookieDialog extends StatelessWidget {
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  const AndroidCookieDialog({
    super.key,
    required this.onAccept,
    required this.onDecline,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Cookie Consent'),
      content: const Text(
        text,
      ),
      actions: <Widget>[
        TextButton(
          onPressed: onDecline,
          child: const Text('Decline'),
        ),
        TextButton(
          onPressed: onAccept,
          child: const Text('Accept'),
        ),
      ],
    );
  }
}
