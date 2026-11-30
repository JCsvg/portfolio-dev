import 'package:web/web.dart' as web;

import '../data/portfolio_data.dart';

void downloadResume() {
  final anchor = web.HTMLAnchorElement()
    ..href = PortfolioData.resumeFile
    ..download = PortfolioData.resumeFile;
  web.document.body?.appendChild(anchor);
  anchor.click();
  anchor.remove();
}
