import 'package:flutter/material.dart';
import 'package:separate_sih/screens/document_upload_page.dart';
import 'package:separate_sih/widgets/glass_card.dart';
import 'package:separate_sih/utils/styles.dart';

enum DocType { aadhaar, passport }

class RegistrationChoicePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(elevation:0, backgroundColor: Colors.transparent, title: Text('Register', style: TextStyle(color: Colors.indigo)),
          iconTheme: IconThemeData(color: Colors.indigo)),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(height: 8), Text('Choose document to register with',
              style: TextStyle(fontSize:20,fontWeight:FontWeight.w700,color:Colors.indigo)), SizedBox(height:14),
          Center(child: Column(children:[
            _docTile(context, 'Aadhaar Card', Icons.badge, DocType.aadhaar),
            SizedBox(height:14), _docTile(context, 'Passport',
                Icons.travel_explore, DocType.passport)
          ])),

        ]),
      ),
    );
  }

  Widget _docTile(BuildContext context, String title, IconData icon, DocType type) {
    return GlassCard(
      child: Row(
        children: [
          // ICON + TEXT
          Expanded(
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.indigo.withOpacity(0.1),
                        Colors.purple.withOpacity(0.08),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: Colors.indigo, size: 30),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: TextStyle(
                              fontWeight: FontWeight.w800,
                              overflow: TextOverflow.ellipsis)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          SizedBox(
            height: 45,
            child: TextButton(
              onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => DocumentUploadPage(docType: type))),
              style: blueTextButtonStyle(),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text("Use"),
                  SizedBox(width: 6),
                  Icon(Icons.arrow_forward, size: 16, color: Colors.white), // Changed icon color to white
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
