import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// Launches the *installed* Strava app (no API integration). Falls back to the
/// store / website if Strava isn't installed.
class StravaLauncher {
  const StravaLauncher();

  Future<bool> open() async {
    final candidates = <Uri>[
      Uri.parse('strava://'),
      // Android intent to the record screen if the app is present.
      Uri.parse('strava://record'),
    ];

    for (final uri in candidates) {
      try {
        if (await canLaunchUrl(uri)) {
          final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
          if (ok) return true;
        }
      } catch (e) {
        debugPrint('Strava launch attempt failed for $uri: $e');
      }
    }

    // Fallbacks: Play Store, then web.
    final fallbacks = <Uri>[
      Uri.parse('market://details?id=com.strava'),
      Uri.parse('https://play.google.com/store/apps/details?id=com.strava'),
      Uri.parse('https://www.strava.com'),
    ];
    for (final uri in fallbacks) {
      try {
        if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return true;
      } catch (_) {}
    }
    return false;
  }
}
