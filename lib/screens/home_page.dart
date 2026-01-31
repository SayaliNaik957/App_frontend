import 'dart:async';

import 'package:app_settings/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import 'package:separate_sih/screens/about_us_page.dart';
import 'package:separate_sih/screens/alerts_page.dart';
import 'package:separate_sih/screens/efir_page.dart';
import 'package:separate_sih/screens/login_page.dart';
import 'package:separate_sih/screens/my_profile_page.dart';

import 'package:separate_sih/utils/globals.dart';
import 'package:separate_sih/utils/api_service.dart';
import 'package:separate_sih/utils/socket_service.dart';

import 'package:separate_sih/widgets/background_slideshow.dart';
import 'package:separate_sih/widgets/glass_card.dart';
import 'package:separate_sih/widgets/water_level_indicator.dart';

import 'package:separate_sih/screens/geofence_checker.dart';

// ✅ Added Chatbot import (only new import)
import 'package:separate_sih/screens/chatbot_page.dart';

class HomePage extends StatefulWidget {
  final String touristId;
  HomePage({required this.touristId});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String touristName = "";

  @override
  void initState() {
    super.initState();
    SocketService.init(widget.touristId);
    _loadTouristProfile();
    _fetchUserData();
    touristIdGlobal = widget.touristId;

    Timer.periodic(Duration(seconds: 10), (timer) {
      if (!mounted) timer.cancel();
      GeofenceChecker.checkGeofence();
    });

    SocketService.alertStream.listen((alert) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.white),
              SizedBox(width: 10),
              Expanded(child: Text('${alert['title']}: ${alert['message']}')),
            ],
          ),
          duration: Duration(seconds: 5),
          action: SnackBarAction(
            label: 'VIEW',
            textColor: Colors.white,
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (c) => AlertsPage())),
          ),
        ),
      );
    });
  }

  Future<void> _fetchUserData() async {
    try {
      final userData = await ApiService.getUser(widget.touristId);
      if (userData.containsKey('safetyScore')) {
        safetyScore.value = userData['safetyScore'];
      }
    } catch (e) {
      print('Error fetching user data: $e');
    }
  }

  void _loadTouristProfile() async {
    final res = await ApiService.getUser(widget.touristId);
    if (res["ok"] == true) {
      setState(() {
        touristName = res["profile"]["name"] ?? "Unknown";
      });
    }
  }

  void _onSOSPressed() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Please turn ON GPS to send SOS")));
      AppSettings.openAppSettings(type: AppSettingsType.location);
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("Allow location access")));
        AppSettings.openAppSettings(type: AppSettingsType.location);
        return;
      }
    }

    final send = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Send SOS?"),
        content: Text("Are you sure you want to send SOS to checkpost?"),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text("Cancel")),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text("Send SOS")),
        ],
      ),
    );

    if (send != true) return;

    Position pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);

    bool ok = await ApiService().sendSOS(
      touristId: widget.touristId,
      name: touristName,
      lat: pos.latitude,
      lng: pos.longitude,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? "SOS sent successfully" : "Failed to send SOS")),
    );
  }

  @override
  void dispose() {
    SocketService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BackgroundSlideshow(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [Colors.indigo, Colors.purple]),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text('TS',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
              Spacer(),
              IconButton(
                icon: Icon(Icons.language),
                onPressed: () async {
                  final choice = await showDialog<String>(
                    context: context,
                    builder: (_) => SimpleDialog(
                      title: Text('Select Language'),
                      children: [
                        SimpleDialogOption(
                            child: Text('English'),
                            onPressed: () => Navigator.pop(context, 'en')),
                        SimpleDialogOption(
                            child: Text('Hindi'),
                            onPressed: () => Navigator.pop(context, 'hi')),
                      ],
                    ),
                  );
                  if (choice != null) {
                    appLocale.value = Locale(choice);
                    ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Language changed')));
                  }
                },
              ),
              PopupMenuButton<String>(
                icon: Icon(Icons.person),
                onSelected: (v) async {
                  if (v == 'logout') {
                    Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => LoginPage()),
                            (route) => false);
                  }
                  if (v == 'about') {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => AboutUsPage()));
                  }
                  if (v == 'profile') {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>
                                MyProfilePage(touristId: widget.touristId)));
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(value: 'profile', child: Text("My Profile")),
                  PopupMenuItem(value: 'about', child: Text("About Us")),
                  PopupMenuItem(value: 'logout', child: Text("Logout")),
                ],
              ),
            ],
          ),
        ),

        body: Stack(
          children: [
            SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  SizedBox(height: 10),
                  Center(
                    child: ValueListenableBuilder<int>(
                      valueListenable: safetyScore,
                      builder: (context, s, _) =>
                          WaterLevelIndicator(score: s.toDouble()),
                    ),
                  ),
                  SizedBox(height: 20),

                  // ⭐ Wrap of home boxes (Chatbot added here)
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      homeBox(
                        context,
                        Icons.location_on,
                        "Geofence",
                        "View geofence area",
                            () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => Scaffold(
                              appBar: AppBar(title: Text("Geofence Map")),
                              body: Center(child: Text("Map coming soon")),
                            ),
                          ),
                        ),
                      ),
                      homeBox(
                        context,
                        Icons.report,
                        "E-FIR",
                        "File an e-FIR",
                            () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  EFIRPage(touristId: widget.touristId)),
                        ),
                      ),
                      homeBox(
                        context,
                        Icons.notifications,
                        "Alerts",
                        "View alerts",
                            () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => AlertsPage()),
                        ),
                      ),
                      homeBox(
                        context,
                        Icons.info,
                        "About",
                        "Tourist help",
                            () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => AboutUsPage()),
                        ),
                      ),

                      // ✅ NEW Chatbot HomeBox — ONLY CHANGE ADDED
                      homeBox(
                        context,
                        Icons.chat,
                        "AI Chatbot",
                        "Ask anything",
                            () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ChatbotPage(touristId: widget.touristId),
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 160),
                ],
              ),
            ),

            Positioned(
              bottom: 40,
              left: 0,
              right: 0,
              child: Center(
                child: GestureDetector(
                  onTap: _onSOSPressed,
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                            color: Colors.red.withOpacity(0.4), blurRadius: 10)
                      ],
                    ),
                    child: Icon(Icons.sos, color: Colors.white, size: 55),
                  ),
                ),
              ),
            ),

            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: ValueListenableBuilder<String>(
                valueListenable: geofenceStatus,
                builder: (context, value, _) {
                  return Container(
                    padding: EdgeInsets.all(10),
                    color: Colors.black87,
                    child: Text(
                      value,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: value.contains("Inside")
                            ? Colors.greenAccent
                            : Colors.redAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget homeBox(BuildContext c, IconData icon, String title, String subtitle,
      VoidCallback onTap) {
    return SizedBox(
      width: (MediaQuery.of(c).size.width - 56) / 2,
      child: GlassCard(
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 28, color: Colors.indigo),
                SizedBox(height: 10),
                Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 6),
                Text(subtitle,
                    style: TextStyle(color: Colors.grey[700], fontSize: 12)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
