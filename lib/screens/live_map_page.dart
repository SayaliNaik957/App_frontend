import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

import '../utils/location_service.dart';

class LiveMapPage extends StatefulWidget {
  final String touristId;

  LiveMapPage({required this.touristId});

  @override
  _LiveMapPageState createState() => _LiveMapPageState();
}

class _LiveMapPageState extends State<LiveMapPage> {
  GoogleMapController? _controller;
  Position? currentPosition;

  Set<Polygon> _geofencePolygons = {};


  bool _insideGeofence = false;
  String? _currentGeofenceName;

  static const String baseUrl = 'http://YOUR_SERVER_IP:3000';

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    LocationService.startTracking(widget.touristId);

    await _loadGeofences();

    _updateUserLocation();
  }

  Future<void> _loadGeofences() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/geofence/list'));
      if (res.statusCode != 200) {
        print('Failed to load geofences, status: ${res.statusCode}');
        return;
      }

      final List data = jsonDecode(res.body);
      final polygons = <Polygon>{};

      for (final fence in data) {
        final String? geojsonStr = fence['polygon_geojson'];
        if (geojsonStr == null) continue;

        final geojson = jsonDecode(geojsonStr);
        List coords;

        if (geojson['type'] == 'Feature' &&
            geojson['geometry'] != null &&
            geojson['geometry']['type'] == 'Polygon') {
          coords = geojson['geometry']['coordinates'][0];
        } else if (geojson['type'] == 'Polygon') {
          coords = geojson['coordinates'][0];
        } else {
          continue;
        }

        final points = coords.map<LatLng>((c) {
          final double lng = (c[0] as num).toDouble();
          final double lat = (c[1] as num).toDouble();
          return LatLng(lat, lng); // GeoJSON is [lng, lat]
        }).toList();

        polygons.add(
          Polygon(
            polygonId: PolygonId(fence['id'].toString()),
            points: points,
            strokeColor: Colors.red,
            fillColor: Colors.red.withOpacity(0.1),
            strokeWidth: 2,
          ),
        );
      }

      setState(() => _geofencePolygons = polygons);
    } catch (e) {
      print('Failed to load geofences: $e');
    }
  }

  Future<void> _updateUserLocation() async {
    if (!mounted) return;

    final pos = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    setState(() => currentPosition = pos);

    _controller?.animateCamera(
      CameraUpdate.newLatLng(
        LatLng(pos.latitude, pos.longitude),
      ),
    );

    _checkGeofence(pos);

    Future.delayed(const Duration(seconds: 2), _updateUserLocation);
  }

  Future<void> _checkGeofence(Position pos) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/geofence/check'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'lat': pos.latitude,
          'lng': pos.longitude,
        }),
      );

      if (res.statusCode != 200) {
        print('Geofence check failed, status: ${res.statusCode}');
        return;
      }

      final data = jsonDecode(res.body);
      final bool inside = data['inside'] == true;
      final String? name = data['geofence_name'];

      if (inside && (!_insideGeofence || name != _currentGeofenceName)) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('You entered geofence: ${name ?? ''}')),
          );
        }
      } else if (!inside && _insideGeofence) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content:
              Text('You left geofence: ${_currentGeofenceName ?? ''}'),
            ),
          );
        }
      }

      if (!mounted) return;

      setState(() {
        _insideGeofence = inside;
        _currentGeofenceName = name;
      });
    } catch (e) {
      print('Geofence check error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Live Map Tracking")),
      body: currentPosition == null
          ? Center(child: CircularProgressIndicator())
          : GoogleMap(
        initialCameraPosition: CameraPosition(
          target: LatLng(
            currentPosition!.latitude,
            currentPosition!.longitude,
          ),
          zoom: 17,
        ),
        myLocationEnabled: true,
        onMapCreated: (c) => _controller = c,
        markers: {
          Marker(
            markerId: MarkerId("me"),
            position: LatLng(
              currentPosition!.latitude,
              currentPosition!.longitude,
            ),
            infoWindow: InfoWindow(title: "You"),
          )
        },
        polygons: _geofencePolygons,
      ),
    );
  }
}