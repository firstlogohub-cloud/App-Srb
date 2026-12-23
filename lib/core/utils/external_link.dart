import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

const _allowedSchemes = {'tel', 'https'};

Future<bool> openExternalLink(String link) async {
  final uri = Uri.tryParse(link);
  if (uri == null || !_allowedSchemes.contains(uri.scheme)) return false;
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on PlatformException {
    return false;
  } on MissingPluginException {
    return false;
  }
}
