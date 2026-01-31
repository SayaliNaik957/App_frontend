import 'package:flutter/material.dart';

class AboutUsPage extends StatelessWidget {
  @override Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent,
          elevation:0, iconTheme: IconThemeData(color: Colors.indigo),
      title: Text('About Tourist Safety',
          style: TextStyle(color:Colors.indigo))),
      body:Padding(padding:EdgeInsets.all(16),
      child:SingleChildScrollView(
          child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,
          children:[ Text('Tourist Safety App',
              style:TextStyle(fontSize:18,fontWeight:FontWeight.w800)),
            SizedBox(height:8),
            Text('ABOUT APP'

                'Travion is a smart safety app designed to protect and guide Warkaris during the Pandharpur Wari. '
                'It shows live crowd conditions, safer walking routes, emergency alerts, and helps families stay connected throughout the journey. '
                'With real-time updates, geofenced warnings, and a quick SOS button, Travion makes the Wari safer, more organized,'
                'and worry-free for every pilgrim. Wherever you walk, Travion walks with you — ensuring every step is safe.',
                style:TextStyle(color:Colors.grey[700])), SizedBox(height:12),
            Text('How to use', style:TextStyle(fontWeight:FontWeight.w700)),
            SizedBox(height:6), Text('1. Register using Aadhaar or Passport  '
                '2.Confirm extracted details and add contact. '
                '3.Generate Tourist ID and present QR at checkpost.'
                '4.Complete mandatory prerequisites before entry (location, exit time, confirm journey).',

                style:TextStyle(color:Colors.grey[700])) ])))) ; }
