import 'package:flutter/material.dart';
import 'package:separate_sih/utils/session_helper.dart';
import 'package:separate_sih/screens/home_page.dart';
import 'package:separate_sih/screens/login_page.dart';
import 'package:separate_sih/screens/splash_screen.dart';

class SplashDecider extends StatefulWidget {
  @override
  State<SplashDecider> createState() => _SplashDeciderState();
}

class _SplashDeciderState extends State<SplashDecider> {
  @override
  void initState() {
    super.initState();
    decide();
  }

  void decide() async {
    final id = await SessionHelper.getTouristId();
    await Future.delayed(Duration(milliseconds: 800)); // smooth splash

    if (id != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => HomePage(touristId: id)),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => LoginPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SplashScreen();
  }
}
