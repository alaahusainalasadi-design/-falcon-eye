import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/air_target.dart';
import '../services/adsb_service.dart';

class RadarScreen extends StatefulWidget {
  const RadarScreen({super.key});

  @override
  State<RadarScreen> createState() => _RadarScreenState();
}

class _RadarScreenState extends State<RadarScreen> {
  final AdsbService _service = AdsbService();
  final MapController _mapController = MapController();

  List<AirTarget> _targets = [];
  AirTarget? _selectedTarget;
  bool _isLoading = true;
  String? _errorMessage;
  Timer? _refreshTimer;

  static const LatLng _defaultCenter = LatLng(33.3152, 44.3661); // بغداد

  @override
  void initState() {
    super.initState();
    _loadTargets();
    _refreshTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      _loadTargets(silent: true);
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadTargets({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final results = await _service.fetchTargets();
      if (!mounted) return;
      setState(() {
        _targets = results;
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        if (!silent) {
          _errorMessage = e.toString();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0F14),
      appBar: AppBar(
        backgroundColor: const Color(0xFF111922),
        title: Row(
          children: [
            const Icon(Icons.radar, color: Color(0xFF00E676)),
            const SizedBox(width: 8),
            const Text(
              'FALCON EYE',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
                color: Colors.white,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF1B2836),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF00E676).withValues(alpha: 0.4)),
              ),
              child: Text(
                'الأهداف: ${_targets.length}',
                style: const TextStyle(color: Color(0xFF00E676), fontSize: 13),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () => _loadTargets(),
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: const MapOptions(
              initialCenter: _defaultCenter,
              initialZoom: 6.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.falconeye.tracker',
              ),
              MarkerLayer(
                markers: _targets.map((target) {
                  final isSelected = _selectedTarget?.icao24 == target.icao24;
                  final angleRad = ((target.headingDeg ?? 0) * pi) / 180;
                  return Marker(
                    point: target.position,
                    width: 44,
                    height: 44,
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedTarget = target;
                        });
                      },
                      child: Transform.rotate(
                        angle: angleRad,
                        child: Icon(
                          Icons.navigation,
                          size: isSelected ? 34 : 26,
                          color: target.onGround
                              ? Colors.amber
                              : (isSelected ? Colors.cyanAccent : const Color(0xFF00E676)),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          if (_isLoading && _targets.isEmpty)
            const Center(
              child: CircularProgressIndicator(color: Color(0xFF00E676)),
            ),
          if (_errorMessage != null && _targets.isEmpty)
            Positioned(
              top: 16,
              left: 16,
              right: 16,
              child: Card(
                color: const Color(0xFF2A1215),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                ),
              ),
            ),
          if (_selectedTarget != null)
            Positioned(
              bottom: 16,
              left: 16,
              right: 16,
              child: _buildTargetCard(_selectedTarget!),
            ),
        ],
      ),
    );
  }

  Widget _buildTargetCard(AirTarget target) {
    return Card(
      color: const Color(0xFF111922).withValues(alpha: 0.95),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFF00E676), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  target.callsign,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '(${target.icao24})',
                  style: const TextStyle(color: Colors.white60, fontSize: 13),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white70, size: 20),
                  onPressed: () => setState(() => _selectedTarget = null),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'الدولة: ${target.originCountry} | الحالة: ${target.onGround ? 'على الأرض' : 'في الجو'}',
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text(
              'الارتفاع: ${target.altitudeFeet} قدم | السرعة: ${target.speedKnots.toStringAsFixed(0)} عقدة',
              style: const TextStyle(color: Color(0xFF00E676), fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text(
              'الإحداثيات: ${target.latitude.toStringAsFixed(4)}, ${target.longitude.toStringAsFixed(4)}',
              style: const TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
