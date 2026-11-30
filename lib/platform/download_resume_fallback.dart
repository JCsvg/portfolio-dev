import 'package:url_launcher/url_launcher.dart';

import '../data/portfolio_data.dart';

Future<void> downloadResume() =>
    launchUrl(Uri.base.resolve(PortfolioData.resumeFile));
