import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../../../l10n/generated/app_localizations.dart';
import '../../../catalog/domain/catalog.dart';
import '../../domain/passport.dart';
import '../../domain/tour.dart';

/// Names, how-to texts, outlines and ink colours of the special stamps.
class SpecialStampInfo {
  const SpecialStampInfo._();

  static String name(AppLocalizations l, SpecialStamp s) => switch (s) {
        SpecialStamp.firstFlight => l.stampFirstFlight,
        SpecialStamp.europe => l.stampEurope,
        SpecialStamp.asia => l.stampAsia,
        SpecialStamp.africa => l.stampAfrica,
        SpecialStamp.northAmerica => l.stampNorthAmerica,
        SpecialStamp.southAmerica => l.stampSouthAmerica,
        SpecialStamp.oceania => l.stampOceania,
        SpecialStamp.equator => l.stampEquator,
        SpecialStamp.longHaul => l.stampLongHaul,
        SpecialStamp.nightLanding => l.stampNightLanding,
        SpecialStamp.homecoming => l.stampHomecoming,
        SpecialStamp.explorer10k => l.stampExplorer,
        SpecialStamp.aroundTheWorld => l.stampAroundTheWorld,
        SpecialStamp.frequentFlyer => l.stampFrequentFlyer,
        SpecialStamp.goldFlyer => l.stampGoldFlyer,
        SpecialStamp.worldTour => l.stampWorldTour,
      };

  static String how(AppLocalizations l, SpecialStamp s) => switch (s) {
        SpecialStamp.firstFlight => l.stampFirstFlightHow,
        SpecialStamp.europe => l.stampEuropeHow,
        SpecialStamp.asia => l.stampAsiaHow,
        SpecialStamp.africa => l.stampAfricaHow,
        SpecialStamp.northAmerica => l.stampNorthAmericaHow,
        SpecialStamp.southAmerica => l.stampSouthAmericaHow,
        SpecialStamp.oceania => l.stampOceaniaHow,
        SpecialStamp.equator => l.stampEquatorHow,
        SpecialStamp.longHaul => l.stampLongHaulHow,
        SpecialStamp.nightLanding => l.stampNightLandingHow,
        SpecialStamp.homecoming => l.stampHomecomingHow,
        SpecialStamp.explorer10k => l.stampExplorerHow,
        SpecialStamp.aroundTheWorld => l.stampAroundTheWorldHow,
        SpecialStamp.frequentFlyer => l.stampFrequentFlyerHow,
        SpecialStamp.goldFlyer => l.stampGoldFlyerHow,
        SpecialStamp.worldTour => l.stampWorldTourHow,
      };

  static StampShape shape(SpecialStamp s) => switch (s) {
        SpecialStamp.europe ||
        SpecialStamp.asia ||
        SpecialStamp.africa ||
        SpecialStamp.northAmerica ||
        SpecialStamp.southAmerica ||
        SpecialStamp.oceania =>
          StampShape.hexagon,
        SpecialStamp.firstFlight || SpecialStamp.longHaul || SpecialStamp.homecoming => StampShape.rounded,
        SpecialStamp.equator || SpecialStamp.nightLanding => StampShape.double,
        SpecialStamp.explorer10k || SpecialStamp.aroundTheWorld => StampShape.scalloped,
        SpecialStamp.frequentFlyer || SpecialStamp.goldFlyer => StampShape.oval,
        SpecialStamp.worldTour => StampShape.octagon,
      };

  static Color ink(SpecialStamp s) => switch (s) {
        SpecialStamp.europe => const Color(0xFF2F5D9E),
        SpecialStamp.asia => const Color(0xFFC0392B),
        SpecialStamp.africa => const Color(0xFFB7862E),
        SpecialStamp.northAmerica => const Color(0xFF2E7D6B),
        SpecialStamp.southAmerica => const Color(0xFF1E8449),
        SpecialStamp.oceania => const Color(0xFF6C4BA8),
        SpecialStamp.nightLanding => const Color(0xFF283E7A),
        SpecialStamp.goldFlyer || SpecialStamp.worldTour => const Color(0xFFB08A1E),
        _ => const Color(0xFF8E3B5E),
      };

  static bool _tzReady = false;

  /// A city's UTC offset at [at], from its IANA zone.
  static Duration? offsetAt(Level city, DateTime at) {
    final zone = city.place?.tz;
    if (zone == null) return null;
    try {
      if (!_tzReady) {
        tzdata.initializeTimeZones();
        _tzReady = true;
      }
      return tz.TZDateTime.from(at.toUtc(), tz.getLocation(zone)).timeZoneOffset;
    } catch (_) {
      return null;
    }
  }
}
