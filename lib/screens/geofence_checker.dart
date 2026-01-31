import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:background_fetch/background_fetch.dart';

import '../utils/globals.dart';

class GeofenceChecker {

  // IMPORTANT: put your WORKING IP here
  static const String apiGeofenceUrl = "http://10.64.193.152:5000/geofence/check";

  static Future<void> initBackgroundTask() async {
    print(" BackgroundFetch Initializing…");

    await BackgroundFetch.configure(
      BackgroundFetchConfig(
        minimumFetchInterval: 3,
        startOnBoot: true,
        enableHeadless: true,
        stopOnTerminate: false,
      ),

      // Background task triggered
          (taskId) async {
        print(" BackgroundFetch Triggered → Running geofence");
        await checkGeofence();
        BackgroundFetch.finish(taskId);
      },

      // Timeout handler
          (taskId) async {
        print("⚠ BackgroundFetch Timeout");
        BackgroundFetch.finish(taskId);
      },
    );

    print(" BackgroundFetch Ready.");
  }


  // MAIN GEOFENCE CHECKER
  static Future<void> checkGeofence() async {
    try {
      geofenceStatus.value = "Checking geofence…";

      Position pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final response = await http.post(
        Uri.parse(apiGeofenceUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"lat": pos.latitude, "lng": pos.longitude}),
      );

      if (response.statusCode != 200) {
        geofenceStatus.value = "API Error ${response.statusCode}";
        return;
      }

      final json = jsonDecode(response.body);
      bool inside = json["inside"];
      String name = json["geofence_name"] ?? "Unknown";

      if (inside == true) {

          geofenceStatus.value = "Inside Geofence: $name";
          if (!lastInside) {
          String date = DateTime.now().toString().substring(0, 10);
          String time = DateTime.now().toString().substring(11, 19);

          await http.post(
            Uri.parse("http://10.0.22.241:4000/api/alert/add"),
            headers: {"Content-Type": "application/json"},
            body: jsonEncode({
              "tourist_id": touristIdGlobal,
              "latitude": pos.latitude,
              "longitude": pos.longitude,
              "locationname": name,
              "date": date,
              "time": time
            }),
          );

          // 2️. Deduct 5 rank
          await http.post(
            Uri.parse("http://10.0.22.241:4000/api/rank/decrease"),
            headers: {"Content-Type": "application/json"},
            body: jsonEncode({
              "tourist_id": touristIdGlobal
            }),
          );
        }
        lastInside=true;
      }
      else {
        lastInside=false;
        geofenceStatus.value = "Outside Geofence";


      }

    } catch (e) {
      geofenceStatus.value = "Error: $e";
    }
  }
}