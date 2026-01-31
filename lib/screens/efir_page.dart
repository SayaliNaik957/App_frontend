import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import '../utils/api_service.dart';

class EFIRPage extends StatefulWidget {
  final String touristId;
  EFIRPage({required this.touristId});

  @override
  _EFIRPageState createState() => _EFIRPageState();
}

class _EFIRPageState extends State<EFIRPage> {
  final descriptionCtrl = TextEditingController();
  File? selectedFile;
  ImageProvider? picked;

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.camera);

    if (picked != null) {
      setState(() => selectedFile = File(picked.path));
    }
  }

  Future<void> pickVideo() async {
    final picker = ImagePicker();
    final picked = await picker.pickVideo(source: ImageSource.camera);

    if (picked != null) {
      setState(() => selectedFile = File(picked.path));
    }
  }



  Future<void> pickGallery() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);

      if (pickedFile != null) {
        final file = File(pickedFile.path);

        setState(() {
          selectedFile = file;        // needed for API upload
          picked = FileImage(file);   // needed for UI preview
        });
      }
    } catch (e, stack) {
      print("Gallery ERROR ===== $e");
      print(stack);
    }
  }




  Future<Position?> getLocation() async {
    bool service = await Geolocator.isLocationServiceEnabled();
    if (!service) return null;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) return null;

    return await Geolocator.getCurrentPosition();
  }

  void submitEFIR() async {
    if (descriptionCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Enter incident description")),
      );
      return;
    }

    final position = await getLocation();
    if (position == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Turn ON location to submit E-FIR")),
      );
      return;
    }

    // CONFIRMATION POPUP
    bool? confirm = await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Submit E-FIR?"),
        content: Text("Are you sure you want to submit an emergency report?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text("Cancel")),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text("Submit")),
        ],
      ),
    );

    if (confirm != true) return;

    final res = await ApiService().submitEFIR(
      touristId: widget.touristId,
      description: descriptionCtrl.text,
      evidenceFile: selectedFile,
      lat: position.latitude,
      lng: position.longitude,
    );

    if (res["ok"] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("E-FIR submitted successfully")),
      );
      descriptionCtrl.clear();
      setState(() => selectedFile = null);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed: ${res["error"]}")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("File E-FIR"),
        backgroundColor: Colors.indigo,
      ),

      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("When should you file E-FIR?",
                style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text("• Theft / lost items\n• Assault / harassment\n• Safety threat\n• Suspicious activity\n• Emergency assistance"),

            SizedBox(height: 20),
            TextField(
              controller: descriptionCtrl,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: "Describe the incident...",
                border: OutlineInputBorder(),
              ),
            ),

            SizedBox(height: 20),





            if (selectedFile != null)
              Container(
                height: 160,
                width: double.infinity,
                decoration: BoxDecoration(
                    border: Border.all(color: Colors.black26)),
                child: selectedFile!.path.endsWith(".mp4")
                    ? Center(child: Text("Video Selected"))
                    : Image.file(selectedFile!, fit: BoxFit.cover),
              ),










            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: pickImage,
                  icon: Icon(Icons.camera_alt),
                  label: Text("Photo"),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.white),
                ),
                SizedBox(width: 10),
                ElevatedButton.icon(
                  onPressed: pickVideo,
                  icon: Icon(Icons.videocam),
                  label: Text("Video"),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.white),
                ),
                SizedBox(width: 10),


                ElevatedButton.icon(
                  onPressed: pickGallery,
                  icon: Icon(Icons.videocam),
                  label: Text("Upload from Gallery"),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 16)),


                )],
            ),

            SizedBox(height: 20),
            ElevatedButton(
              onPressed: submitEFIR,
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  padding: EdgeInsets.symmetric(vertical: 16)),
              child: Text("Submit E-FIR", style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }
}
