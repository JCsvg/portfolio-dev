import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

Widget embeddedDemo(String url) => HtmlElementView.fromTagName(
  key: ValueKey(url),
  tagName: 'iframe',
  onElementCreated: (element) {
    final frame = element as web.HTMLIFrameElement;
    frame.src = url;
    frame.style.border = '0';
    frame.style.width = '100%';
    frame.style.height = '100%';
  },
);
