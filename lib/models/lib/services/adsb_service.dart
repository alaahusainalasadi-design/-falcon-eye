import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/air_target.dart';

class AdsbService {
  // منطقة افتراضية واسعة تشمل العراق والمنطقة المحيطة
  Future<List<AirTarget>> fetchTargets({
    double lamin = 28.5,
    double lamax = 38.0,
    double lomin = 38.0,
    double lomax = 49.5,
  }) async {
    final uri = Uri.parse(
      'https://opensky-network.org/api/states/all'
      '?lamin=$lamin&lomin=$lomin&lamax=$lamax&lomax=$lomax',
    );

    final response = await http.get(uri).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception('فشل جلب بيانات الرادار (رمز الحالة: ${response.statusCode})');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final states = decoded['states'] as List<dynamic>?;
    if (states == null || states.isEmpty) {
      return [];
    }

    final targets = <AirTarget>[];
    for (final raw in states) {
      if (raw is List && raw.length > 10 && raw[5] != null && raw[6] != null) {
        targets.add(AirTarget.fromOpenSkyState(raw));
      }
    }
    return targets;
  }
}
