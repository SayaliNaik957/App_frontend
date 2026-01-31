import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:separate_sih/screens/confirmation_page.dart';
import 'package:separate_sih/screens/registration_choice_page.dart';


class DocumentUploadPage extends StatefulWidget {
  final DocType docType;
  const DocumentUploadPage({required this.docType});


  @override
  _DocumentUploadPageState createState() => _DocumentUploadPageState();
}
class _DocumentUploadPageState extends State<DocumentUploadPage> {
  ImageProvider? picked;



  Future<void> pickCamera() async {
    var status = await Permission.camera.request();

    if (status.isDenied || status.isPermanentlyDenied) {
      print("Camera permission denied");
      openAppSettings();  // optional
      return;
    }

    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.camera);

    if (pickedFile != null) {
      setState(() {
        picked = FileImage(File(pickedFile.path));
      });
      await extractText(pickedFile.path);
    }
  }


  Future<void> pickGallery() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);

      if (pickedFile != null) {
        setState(() {
          picked = FileImage(File(pickedFile.path));
        });
        await extractText(pickedFile.path);
      }
    } catch (e, stack) {
      print("Gallery ERROR ===== $e");
      print(stack);
    }
  }

  String ocrName = "";
  String ocrDob = "";
  String ocrAddress = "";
  String ocrDocNumber = "";
  String ocrNationality = "";

  Future<void> extractText(String imagePath) async {
    final inputImage = InputImage.fromFilePath(imagePath);
    final recognizer = TextRecognizer();
    final text = await recognizer.processImage(inputImage);

    final raw = text.text;
    final lines = raw.split('\n').map((e) => e.trim()).toList();

    if (widget.docType == DocType.aadhaar) {
      await extractAadhaar(lines, raw);
    } else {
      await extractPassport(lines, raw);
    }

    recognizer.close();
  }


  bool isValidAadhaar(String text) {
    final regex = RegExp(r'\b\d{4}\s\d{4}\s\d{4}\b');
    return regex.hasMatch(text);
  }

  bool isValidPassport(String text) {
    final cleaned = text.replaceAll(" ", "");
    final regex = RegExp(r'\b[A-Z][0-9]{7,8}\b');
    return regex.hasMatch(cleaned);
  }



  Future<void> extractAadhaar(List<String> lines, String raw) async {
    // Aadhaar Number: 4-4-4 format
    final aadhaarMatch = RegExp(r'\b\d{4}\s\d{4}\s\d{4}\b').firstMatch(raw);
    if (aadhaarMatch != null) {
      ocrDocNumber = aadhaarMatch.group(0)!;
    }

    // DOB / Date of Birth
    for (var line in lines) {
      if (line.contains("DOB") || line.contains("जन्म") ||
          line.contains("Birth")) {
        final dob = RegExp(r'([0-9]{2}[\/-][0-9]{2}[\/-][0-9]{4})')
            .firstMatch(line);

        if (dob != null) {
          ocrDob = dob.group(1)!.replaceAll('-', '/');
          break;
        }
      }
    }

    // Name extraction: Choose line ABOVE DOB block
    for (int i = 0; i < lines.length; i++) {
      if (lines[i].toLowerCase().contains("dob") ||
          lines[i].contains("जन्म")) {
        if (i > 0) {
          ocrName = lines[i - 1];
        }
        break;
      }
    }

    // Remove garbage names
    if (ocrName.contains("Government") ||
        ocrName.contains("भारत") ||
        ocrName.contains("Authority") ||
        ocrName.contains("Unique")) {
      ocrName = "";
    }

    // Address: everything under "To" section
    int toIndex = lines.indexWhere((e) =>
    e.startsWith("To") || e.startsWith("D/O") || e.contains("C/O"));
    if (toIndex != -1) {
      ocrAddress = lines.skip(toIndex).take(6).join(", ");
    }
  }








  String? extractDOBFromMRZ(String mrz) {
    if (mrz.length < 20) return null;

    final dobRaw = mrz.substring(13, 19); // YYMMDD

    final yy = int.parse(dobRaw.substring(0, 2));
    final mm = dobRaw.substring(2, 4);
    final dd = dobRaw.substring(4, 6);

    // Passport year rule: >30 => 1900s else 2000s
    final fullYear = yy > 30 ? "19$yy" : "20$yy";

    return "$dd/$mm/$fullYear";   // dd/mm/yyyy
  }




  Future<void> extractPassport(List<String> lines, String raw) async {




    // 1️⃣ Passport Number
    final passMatch = RegExp(r'\b[A-Z][0-9]{7}\b')
        .firstMatch(raw.replaceAll(" ", ""));
    if (passMatch != null) {
      ocrDocNumber = passMatch.group(0)!;
    }

    // 2️⃣ Try Normal DOB (rare in passport)
    for (var line in lines) {
      if (line.contains("DOB") || line.contains("Birth")) {
        final dob = RegExp(r'([0-9]{2}[\/-][0-9]{2}[\/-][0-9]{4})')
            .firstMatch(line);
        if (dob != null) {
          ocrDob = dob.group(1)!.replaceAll('-', '/');
        }
        break;
      }
    }

    // 3️⃣ Extract MRZ lines
    String? mrzLine2;
    for (var line in lines) {
      if (RegExp(r'^[A-Z0-9<]{30,}$').hasMatch(line)) {
        mrzLine2 = line;  // second MRZ line is enough
      }
    }

    // 4️⃣ Extract DOB from MRZ if normal DOB failed
    if ((ocrDob.isEmpty || ocrDob == " ") && mrzLine2 != null) {
      final mrzDob = extractDOBFromMRZ(mrzLine2);
      if (mrzDob != null) {
        ocrDob = mrzDob;
      }
    }

    // 5️⃣ Name from passport
    String surname = "";
    String given = "";

    for (int i = 0; i < lines.length; i++) {
      if (lines[i].toLowerCase().contains("surname")) {
        surname = lines[i + 1];
      }
      if (lines[i].toLowerCase().contains("given name")) {
        given = lines[i + 1];
      }
    }
    ocrName = "$surname $given".trim();

    // 6️⃣ Nationality
    ocrNationality = raw.contains("IND") ? "India" : "Foreign";

    // 7️⃣ Address (not in passport)
    ocrAddress = "N/A";
  }






  @override
  Widget build(BuildContext context) {
    final title = widget.docType == DocType.aadhaar
        ? 'Aadhaar Upload'
        : 'Passport Upload';
    return Scaffold(
      appBar: AppBar(
          backgroundColor: Colors.transparent, elevation: 0,
          iconTheme: IconThemeData(color: Colors.indigo),
          title: Text(title, style: TextStyle(color: Colors.indigo))),
      body: Padding(padding: EdgeInsets.all(16),
          child: Column(children: [
            Expanded(child: Center(
              child: picked == null ? Column(mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.document_scanner, size: 92,
                        color: Colors.grey[400]),
                    SizedBox(height: 12),
                    Text('No document selected',
                        style: TextStyle(color: Colors.grey[600]))
                  ]) :
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image(
                  image: picked!,
                  fit: BoxFit.cover,
                  width: double.infinity, // FIXED
                  height: 220,
                ),
              ),)),
            SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: pickCamera,
                    icon: Icon(Icons.camera_alt, color: Colors.indigo),
                    label: Text(
                        'Use Camera', style: TextStyle(color: Colors.indigo)),
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.white,
                      elevation: 2,
                      padding: EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),

                SizedBox(width: 10),

                Expanded(
                  child: TextButton.icon(
                    onPressed: pickGallery,
                    icon: Icon(Icons.photo, color: Colors.indigo),
                    label: Text('Upload from Gallery',
                        style: TextStyle(color: Colors.indigo)),
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.white,
                      elevation: 2,
                      padding: EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: 12), SizedBox(width: double.infinity,
              child: ElevatedButton(
                onPressed: () {

    String name = ocrName.isNotEmpty ? ocrName : "Unknown";
    String idNo = ocrDocNumber.isNotEmpty ? ocrDocNumber : "N/A";
    String dob = ocrDob.isNotEmpty ? ocrDob : "N/A";
    String address = ocrAddress.isNotEmpty ? ocrAddress : "N/A";


    String calculateAge(String dob) {
    try {
    final parts = dob.split('/');
    final birth = DateTime(
    int.parse(parts[2]),
    int.parse(parts[1]),
    int.parse(parts[0]),
    );

    final now = DateTime.now();
    int age = now.year - birth.year;

    if (now.month < birth.month ||
    (now.month == birth.month && now.day < birth.day)) {
    age--;
    }
    return age.toString();
    } catch (e) {
    return "0";
    }
    }

    // Validate Aadhaar
    if (widget.docType == DocType.aadhaar && !isValidAadhaar(ocrDocNumber)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Invalid Aadhaar document")),
      );
      return;
    }

// Validate Passport
    if (widget.docType == DocType.passport && !isValidPassport(ocrDocNumber)) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Invalid Passport document")),
                    );
                    return;
                  }
      final extractedAge = calculateAge(dob);

    // 4️⃣ Navigate to confirmation page with extracted values
    Navigator.of(context).push(
    MaterialPageRoute(
    builder: (_) => ConfirmationPage(
    docType: widget.docType,
    name: name,
    dob: dob,
    age: extractedAge,        // 🔥 Use CORRECT age
    aadhaar: widget.docType == DocType.aadhaar ? idNo : '',
    passport: widget.docType == DocType.passport ? idNo : '',
    address: address,
    nationality:
    widget.docType == DocType.passport ? "Foreign" : "India",
    ),
    ),
    );
    },

    style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  padding: EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: Text('Continue', style: TextStyle(color: Colors.white)),
              ),
            )
          ])),
    );

  }
}
