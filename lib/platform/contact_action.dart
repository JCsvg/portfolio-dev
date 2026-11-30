import 'package:url_launcher/url_launcher.dart';

import '../data/portfolio_data.dart';
import '../models/portfolio_models.dart';
import 'download_resume.dart';

void openContact(ContactItem contact) {
  if (contact.url == PortfolioData.resumeFile) {
    downloadResume();
  } else {
    launchUrl(Uri.parse(contact.url));
  }
}
