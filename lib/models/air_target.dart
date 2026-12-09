import 'package:latlong2/latlong.dart';

class AirTarget {
  final String icao24;
  final String callsign;
  final String originCountry;
  final double latitude;
  final double longitude;
  final double? altitudeMeters;
  final double? velocityMs;
  final double? headingDeg;
  final bool onGround;

  const AirTarget({
    required this.icao24,
    required this.callsign,
    required this.originCountry,
    required this.latitude,
    required this.longitude,
    this.altitudeMeters,
    this.velocityMs,
    this.headingDeg,
    required this.onGround,
  });

  LatLng get position => LatLng(latitude, longitude);

  double get speedKnots => velocityMs == null ? 0 : velocityMs! * 1.94384;

  int get altitudeFeet =>
      altitudeMeters == null ? 0 : (altitudeMeters! * 3.28084).round();

  factory AirTarget.fromOpenSkyState(List<dynamic> s) {
    final rawCallsign = (s[1] as String?)?.trim() ?? '';
    return AirTarget(
      icao24: (s[0] as String?)?.trim() ?? 'UNKNOWN',
      callsign: rawCallsign.isEmpty ? 'NO-CALLSIGN' : rawCallsign,
      originCountry: (s[2] as String?)?.trim().isNotEmpty == true
          ? (s[2] as String).trim()
          : 'Unknown',
      longitude: (s[5] as num).toDouble(),
      latitude: (s[6] as num).toDouble(),
      altitudeMeters: (s[7] as num?)?.toDouble(),
      onGround: (s[8] as bool?) ?? false,
      velocityMs: (s[9] as num?)?.toDouble(),
      headingDeg: (s[10] as num?)?.toDouble(),
    );
  }
}
