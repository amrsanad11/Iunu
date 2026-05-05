import 'dart:async';

import 'package:webview_flutter/webview_flutter.dart';

class CookieHelper {
  static Future<String?> getTestCookie(String url) async {
    final controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted);

    final completer = Completer<String?>();

    controller
      ..setNavigationDelegate(NavigationDelegate(
        onPageFinished: (url) async {
          try {
            final rawCookie =
                await controller.runJavaScriptReturningResult('document.cookie;');

            String cookieString = rawCookie.toString();
            if (cookieString.startsWith('"') && cookieString.endsWith('"')) {
              cookieString = cookieString.substring(1, cookieString.length - 1);
            }

            final reg = RegExp(r'__test=([^;]+)');
            final match = reg.firstMatch(cookieString);
            if (match != null) {
              completer.complete(match.group(1));
            } else {
              completer.complete(null);
            }
          } catch (e) {
            completer.completeError(e);
          }
        },
      ))
      ..loadRequest(Uri.parse(url));

    return completer.future;
  }
}
