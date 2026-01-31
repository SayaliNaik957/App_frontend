import 'dart:async';
import 'package:flutter/material.dart';
import 'package:separate_sih/screens/login_page.dart';

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: 3600), () {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginPage()));
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: Padding(padding: EdgeInsets.symmetric(horizontal: 24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
              ),
              child: ClipOval(
                child: Image.asset(
                  'assets/travionlogo.jpeg',
                  fit: BoxFit.fill,
                ),
              ),
            ),

            SizedBox(height:20), Text('Travion',
                style: TextStyle(fontSize:26,fontWeight:FontWeight.w800,color:Colors.indigo)),
            SizedBox(height:6), Text('Secure your travels', style: TextStyle(color:Colors.grey[700])),
            SizedBox(height:22),
            ]),
      )
      ));
  }
}
