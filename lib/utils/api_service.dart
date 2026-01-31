import 'dart:convert';
import 'dart:io';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

class ApiService {
  // 10.0.2.2 for Android emulator
  static const String baseUrl = 'http://10.223.97.152:4000/api';

  static Future<bool> sendOtp(String phone) async {
    final url = Uri.parse("$baseUrl/auth/send-otp");

    final res = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"phone": phone}),
    );

    final data = jsonDecode(res.body);

    if (res.statusCode == 404) return false;

    return data["ok"] == true;
  }

  static Future<Map<String, dynamic>> verifyOtp(
    String phone,
    String otp,
  ) async {
    final url = Uri.parse("$baseUrl/auth/verify-otp");

    final res = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"phone": phone, "otp": otp}),
    );

    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> registerUser(
    Map<String, dynamic> data,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/tourists/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );

    if (response.statusCode == 409 || response.statusCode == 400) {
      return jsonDecode(response.body);
    }

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    }

    throw Exception("Server error: ${response.body}");
  }

  static Future<Map<String, dynamic>> getUser(String touristId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/tourists/$touristId'),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('User not found');
      }
    } catch (e) {
      throw Exception('Connection error: $e');
    }
  }

  Future<bool> sendLocation({
    required String touristId,
    required double lat,
    required double lng,
  }) async {
    final url = Uri.parse("$baseUrl/location/update");

    final res = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "touristId": touristId,
        "latitude": lat,
        "longitude": lng,
      }),
    );

    return res.statusCode == 200;
  }

  Future<bool> startJourney({
    required String touristId,
    required bool locationOn,
    required String exitDate,
    required String exitTime,
  }) async {
    final pos = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    final url = Uri.parse("$baseUrl/prereqs/start");

    final res = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "touristId": touristId,
        "exit_date": exitDate,
        "exit_time": exitTime,
        "location_on": locationOn,
        "latitude": pos.latitude,
        "longitude": pos.longitude,
      }),
    );

    return res.statusCode == 200;
  }

  Future<bool> sendSOS({
    required String touristId,
    required String name,
    required double lat,
    required double lng,
  }) async {
    final url = Uri.parse("$baseUrl/sos/sendSOS");

    final res = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "touristId": touristId,
        "name": name,
        "latitude": lat,
        "longitude": lng,
      }),
    );

    return res.statusCode == 200;
  }

  static Future<List<dynamic>> getAlerts() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/alerts'));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to fetch alerts');
      }
    } catch (e) {
      throw Exception('Connection error: $e');
    }
  }

  Future<Map<String, dynamic>> submitEFIR({
    required String touristId,
    required String description,
    File? evidenceFile,
    double? lat,
    double? lng,
  }) async {
    final url = Uri.parse("$baseUrl/efir/submit");

    var request = http.MultipartRequest("POST", url);

    request.fields["touristId"] = touristId;
    request.fields["description"] = description;
    request.fields["latitude"] = lat?.toString() ?? "";
    request.fields["longitude"] = lng?.toString() ?? "";

    if (evidenceFile != null) {
      request.files.add(
        await http.MultipartFile.fromPath("evidence", evidenceFile.path),
      );
    }
    final response = await request.send();
    final resBody = await response.stream.bytesToString();

    return jsonDecode(resBody);
  }
}
