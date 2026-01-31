import 'package:flutter/material.dart';
import 'package:separate_sih/screens/main_wrapper.dart';
import 'package:separate_sih/utils/globals.dart';
import 'package:separate_sih/screens/geofence_checker.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // START BACKGROUND AUTO GEOFENCE
  await GeofenceChecker.initBackgroundTask();

  runApp(
    ValueListenableBuilder(
      valueListenable: appLocale,
      builder: (context, locale, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'TRAVION',
        locale: locale,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme:
          ColorScheme.fromSeed(seedColor: Colors.indigo),
        ),
        home: MainWrapper(),
      ),
    ),
  );
}