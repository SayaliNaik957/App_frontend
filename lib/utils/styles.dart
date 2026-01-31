import 'package:flutter/material.dart';

ButtonStyle blueTextButtonStyle() => TextButton.styleFrom(
  foregroundColor: Colors.white,
  backgroundColor: Colors.indigo,
  textStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
  padding: EdgeInsets.symmetric(vertical: 14, horizontal: 18),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
);

Widget primaryIcon(IconData icon, {double size = 22}) => Container(
  width: 44,
  height: 44,
  decoration: BoxDecoration(color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)]),
  child: Icon(icon, color: Colors.indigo, size: size),
);
