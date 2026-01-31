import 'package:flutter/material.dart';
import 'package:separate_sih/widgets/glass_card.dart';
import 'package:separate_sih/utils/api_service.dart';

class MyProfilePage extends StatefulWidget {
  final String touristId;
  MyProfilePage({required this.touristId});

  @override
  _MyProfilePageState createState() => _MyProfilePageState();
}

class _MyProfilePageState extends State<MyProfilePage> {
  Map<String, dynamic>? profile;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    try {
      final res = await ApiService.getUser(widget.touristId);

      if (res["ok"] == true) {
        setState(() {
          profile = res["profile"];
          loading = false;
        });
      }
    } catch (e) {
      print("PROFILE ERROR: $e");
      setState(() => loading = false);
    }
  }

  String mask(String v) {
    final clean = v.replaceAll(" ", "");
    if (clean.length <= 4) return clean;
    return "*" * (clean.length - 4) + clean.substring(clean.length - 4);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: Colors.indigo),
          title: Text('My Profile', style: TextStyle(color: Colors.indigo))),
      body: loading
          ? Center(child: CircularProgressIndicator())
          : profile == null
          ? Center(child: Text("Failed to load profile"))
          : Padding(
        padding: EdgeInsets.all(16),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GlassCard(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // TOURIST ID
                      Text('Tourist ID',
                          style: TextStyle(
                              fontWeight: FontWeight.w700)),
                      SizedBox(height: 6),
                      Text(widget.touristId,
                          style: TextStyle(
                              letterSpacing: 1.2,
                              fontWeight: FontWeight.w700)),

                      SizedBox(height: 12),

                      // NAME
                      Text("Name: ${profile!['name']}"),
                      SizedBox(height: 6),

                      // CONTACT
                      Text("Contact: ${profile!['phone']}"),
                      SizedBox(height: 6),

                      // EMERGENCY CONTACT
                      Text("Emergency: ${profile!['emergency_phone'] ?? 'Not provided'}"),
                      SizedBox(height: 6),

                      // AGE
                      Text("Age: ${profile!['age']}"),
                      SizedBox(height: 6),


                      Text(
                        profile!["document_type"] == "aadhaar"
                            ? "Address: ${profile!['address']}"
                            : "Nationality: ${profile!['nationality']}",
                      ),
                      SizedBox(height: 6),

                      Text(
                        profile!["document_type"] == "aadhaar"
                            ? "Aadhaar: ${mask(profile!['document']['aadhaar_number'])}"
                            : "Passport: ${mask(profile!['document']['passport_number'])}",
                      ),
                    ]),
              ),

              SizedBox(height: 12),

              OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text('Close'))
            ]),
      ),
    );
  }
}
