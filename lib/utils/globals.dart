import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

final ValueNotifier<Locale> appLocale = ValueNotifier(Locale('en'));
final ValueNotifier<int> safetyScore = ValueNotifier<int>(92);
ValueNotifier<String> geofenceStatus = ValueNotifier<String>("Checking geofence...");
String touristIdGlobal = "";
bool lastInside = false;
