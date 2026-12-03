import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

/// Abstraction for launching external intents (dialer, maps, email app, links).
abstract class ExternalLinksGateway {
  Future<bool> openUri(Uri uri);
}

class UrlLauncherExternalLinksGateway implements ExternalLinksGateway {
  const UrlLauncherExternalLinksGateway();

  @override
  Future<bool> openUri(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}

final externalLinksGatewayProvider = Provider<ExternalLinksGateway>((Ref ref) {
  return const UrlLauncherExternalLinksGateway();
});

Future<bool> callPhoneNumber(ExternalLinksGateway links, String phone) {
  final String digits = phone.replaceAll(RegExp(r'[^0-9+]'), '');
  if (digits.isEmpty) {
    return Future<bool>.value(false);
  }
  return links.openUri(Uri(scheme: 'tel', path: digits));
}

Future<bool> openPharmacyDirections(ExternalLinksGateway links, String query) {
  final Uri mapsUri = Uri.https(
    'www.google.com',
    '/maps/search/',
    <String, String>{'api': '1', 'query': query},
  );
  return links.openUri(mapsUri);
}

Future<bool> composeEmail({
  required ExternalLinksGateway links,
  required String toEmail,
  required String subject,
  required String body,
}) {
  final String query =
      'subject=${Uri.encodeComponent(subject)}&body=${Uri.encodeComponent(body)}';
  return links.openUri(Uri(scheme: 'mailto', path: toEmail, query: query));
}
