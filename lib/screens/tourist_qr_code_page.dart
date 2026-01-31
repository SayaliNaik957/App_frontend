import 'package:flutter/material.dart';
import 'package:separate_sih/screens/home_page.dart';
import 'package:separate_sih/screens/registration_choice_page.dart';
import 'package:separate_sih/widgets/glass_card.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:app_settings/app_settings.dart';
import 'dart:async';

import '../utils/api_service.dart';
import '../utils/location_service.dart';






class TouristQRCodePage extends StatefulWidget {
  final DocType docType;
  final String touristId;
  final String name;
  final String age;
  final String aadhaarOrPassportMasked;
  final String addressOrNationality;
  final String contact;
  final String emergency;
  TouristQRCodePage({
    required this.docType,
    required this.touristId,
    required this.name,
    required this.age,
    required this.aadhaarOrPassportMasked,
    required this.addressOrNationality,
    this.contact='',
    this.emergency=''});
  String get payload => 'TID:${touristId}|NAME:${name}|AGE:${age}|ID:${aadhaarOrPassportMasked}|${docType==DocType.aadhaar? 'ADDR' : 'NAT'}:${addressOrNationality}|CONTACT:${contact}|EMERGENCY:${emergency}';
  @override _TouristQRCodePageState createState() => _TouristQRCodePageState();
}
class _TouristQRCodePageState extends State<TouristQRCodePage> {

  // prerequisites state (moved into the bottom sheet)

  Future<bool> _checkLocationEnabled() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      // Open phone's Location Settings (CORRECT METHOD)
      AppSettings.openAppSettings(type: AppSettingsType.location);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please turn ON GPS to continue")),
      );
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever ||
        permission == LocationPermission.denied) {

      AppSettings.openAppSettings(type: AppSettingsType.location);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Allow location permission to proceed")),
      );
      return false;
    }

    return true;
  }









  bool _locationOn = false;
  DateTime? _exitDate;
  TimeOfDay? _exitTime;
  bool _confirmed = false;


  void _openPrereqsSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              left: 16,
              right: 16,
              top: 18),
          child: StatefulBuilder(
            builder: (context, setSheetState) {
              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(4)),
                        )),
                    SizedBox(height: 12),

                    Text(
                      'Before scanning at checkpost — complete these (mandatory):',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    SizedBox(height: 12),

                    // 🔵 Sliding Switch for Location (SECOND CODE FUNCTIONALITY)
                    SwitchListTile(
                      title: Text('Turn ON Location'),
                      value: _locationOn,
                      onChanged: (v) async {
                        bool ok = await _checkLocationEnabled();
                        if (!ok) {
                          setSheetState(() => _locationOn = false);
                          setState(() => _locationOn = false);
                          return;
                        }




                        // location is truly ON
                        setSheetState(() => _locationOn = true);
                        setState(() => _locationOn = true);
                      },
                    ),


                    ListTile(
                      title: Text('Exit date'),
                      subtitle: Text(_exitDate == null
                          ? 'Not set'
                          : '${_exitDate!.toLocal().toString().split(' ')[0]}'),
                      trailing: TextButton(
                        child: Text('Pick'),
                        onPressed: () async {
                          final d = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime.now(),
                              lastDate: DateTime.now()
                                  .add(Duration(days: 365)));
                          if (d != null) {
                            setSheetState(() => _exitDate = d);
                            setState(() => _exitDate = d);
                          }
                        },
                      ),
                    ),

                    ListTile(
                      title: Text('Exit time'),
                      subtitle: Text(_exitTime == null
                          ? 'Not set'
                          : _exitTime!.format(context)),
                      trailing: TextButton(
                        child: Text('Pick'),
                        onPressed: () async {
                          final t = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay.now(),
                          );
                          if (t != null) {
                            setSheetState(() => _exitTime = t);
                            setState(() => _exitTime = t);
                          }
                        },
                      ),
                    ),

                    CheckboxListTile(
                      title: Text('Confirm — Are you sure to start your journey?'),
                      value: _confirmed,
                      onChanged: (v) {
                        setSheetState(() => _confirmed = v ?? false);
                        setState(() => _confirmed = v ?? false);
                      },
                    ),

                    SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () async {
                              if (!_locationOn || _exitDate == null || _exitTime == null || !_confirmed) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Complete required steps')),
                                );
                                return;
                              }

                              final exitDateStr = _exitDate!.toIso8601String().split('T')[0];
                              final exitTimeStr = _exitTime!.format(context);

                              bool ok = await ApiService().startJourney(
                                touristId: widget.touristId,
                                locationOn: true,
                                exitDate: exitDateStr,
                                exitTime: exitTimeStr,
                              );

                              if (ok) {
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(SnackBar(content: Text('Journey Started Successfully')));

                                // START LIVE 5-SECOND TRACKING
                                LocationService.startTracking(widget.touristId);

                                Navigator.of(context).pop();
                              } else {
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(SnackBar(content: Text('Error starting journey')));
                              }
                            },


                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.indigo),
                            child: Text('Submit Prerequisites', style: TextStyle(color: Colors.white)),
                          ),
                        ),



                      ],
                    ),

                    SizedBox(height: 12),

                    OutlinedButton.icon(
                      onPressed: () =>
                          Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(
                                  builder: (_) =>
                                      HomePage(touristId: widget.touristId)),
                                  (r) => false),
                      icon: Icon(Icons.home_outlined),
                      label: Text('Go to Homepage'),
                    ),
                    SizedBox(height: 24),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }






  @override Widget build(BuildContext context){ return Scaffold(appBar: AppBar(backgroundColor: Colors.transparent, elevation:0,
      iconTheme: IconThemeData(color: Colors.indigo),
      title: Text('Tourist ID & QR', style: TextStyle(color:Colors.indigo))),
      body:Padding(padding:EdgeInsets.all(16),
          child:SingleChildScrollView(
              child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,
          children:[ Text('Tourist ID',
              style:TextStyle(fontWeight:FontWeight.w800)),
            SizedBox(height:8),
            GlassCard(child:
          Text(widget.touristId,
              style:TextStyle(letterSpacing:1.2,fontWeight:FontWeight.w700))),
            SizedBox(height:12),
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(12),
                color: Colors.white,
              ),
              child: Center(
                child: QrImageView(
                  data: widget.payload,
                  version: QrVersions.auto,
                  size: 220,
                  gapless: false,
                  eyeStyle: QrEyeStyle(
                    eyeShape: QrEyeShape.square,
                    color: Colors.indigo,
                  ),
                  dataModuleStyle: QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.square,
                    color: Colors.black,
                  ),
                ),
              ),
            ),


    // START JOURNEY BUTTON that opens prerequisites bottom sheet
    SizedBox(height:12),
    SizedBox(width: double.infinity,
        child: ElevatedButton(onPressed: _openPrereqsSheet,
        child: Text('Start Journey', style: TextStyle(color: Colors.white)),
        style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo,
            padding: EdgeInsets.symmetric(vertical:14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))))),

    SizedBox(height:12),
    // Note: original 'Submit Prerequisites' and 'Simulate Checkpost Scan' moved into bottom sheet per request.

    SizedBox(height:12),
    OutlinedButton.icon(onPressed: ()=>Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder:(_)=>HomePage(touristId: widget.touristId)), (r)=>false),
        icon:Icon(Icons.home_outlined), label:Text('Go to Homepage'))
  ]))));
  }



}
