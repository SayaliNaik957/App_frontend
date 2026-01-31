import 'package:flutter/material.dart';
import 'package:separate_sih/screens/splash_decider.dart';
import 'package:separate_sih/utils/globals.dart';

class MainWrapper extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SplashDecider(),

        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: ValueListenableBuilder<String>(
            valueListenable: geofenceStatus,
            builder: (context, value, _) {
              return Container(
                padding: EdgeInsets.all(8),
                color: Colors.black87,
                child: Text(
                  value,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: value.contains("Inside")
                        ? Colors.greenAccent
                        : Colors.redAccent,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            },
          ),
        )
      ],
    );
  }
}
