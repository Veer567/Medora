import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../l10n/app_localizations_en.dart';
import '../../data/pharmacy_finder_service.dart';

/// Resolves [AppLocalizations] from [context], falling back cleanly to the
/// English generated bundle in isolated headless widget tests that omit
/// `localizationsDelegates`.
AppLocalizations pharmacyL10n(BuildContext context) {
  return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
      AppLocalizationsEn();
}

String formatPharmacyStatusLabel(BuildContext context, NearbyPharmacy ph) {
  final AppLocalizations l10n = pharmacyL10n(context);
  if (ph.isOpenNow == true) return l10n.tagOpen;
  if (ph.isOpenNow == false) return l10n.tagClosed;
  return l10n.tagHoursUnknown;
}

String formatPharmacySubtitle(BuildContext context, NearbyPharmacy ph) {
  final AppLocalizations l10n = pharmacyL10n(context);
  final String dist = ph.distanceLabel.isNotEmpty
      ? '${ph.distanceLabel} (${l10n.distanceApproxSuffix})'
      : l10n.nearbySection.toLowerCase();
  final String hours = ph.hoursLabel.isNotEmpty
      ? ph.hoursLabel
      : formatPharmacyStatusLabel(context, ph);
  return '$dist · $hours';
}

String pharmacyDirectionsQuery(NearbyPharmacy ph) {
  if (ph.address.isNotEmpty) {
    return '${ph.name}, ${ph.address}';
  }
  if (ph.hasCoordinates) {
    return '${ph.latitude},${ph.longitude}';
  }
  return ph.name;
}
