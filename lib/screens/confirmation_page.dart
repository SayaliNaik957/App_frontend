
import 'package:flutter/material.dart';
import 'package:separate_sih/screens/registration_choice_page.dart';
import 'package:separate_sih/screens/tourist_qr_code_page.dart';
import 'package:separate_sih/widgets/glass_card.dart';
import 'package:separate_sih/utils/api_service.dart';

class ConfirmationPage extends StatefulWidget {
  final DocType docType;
  final String name, dob, age, aadhaar, passport, address, nationality;

  ConfirmationPage({
    required this.docType,
    required this.name,
    required this.dob,
    required this.age,
    required this.aadhaar,
    required this.passport,
    required this.address,
    required this.nationality,
  });

  @override
  _ConfirmationPageState createState() => _ConfirmationPageState();
}

class _ConfirmationPageState extends State<ConfirmationPage> {
  final _phone = TextEditingController();
  final _em = TextEditingController();

  String code = '+91';
  final List<String> codes = ['+91', '+1', '+44', '+61', '+81'];

  bool isGenerating = false;

  // ------------------------------
  // Masking function (correct)
  // ------------------------------
  String _mask(String value) {
    final cleaned = value.replaceAll(' ', '');
    if (cleaned.length <= 4) return cleaned;

    final last4 = cleaned.substring(cleaned.length - 4);
    final masked = '*' * (cleaned.length - 4);
    return masked + last4;
  }

  // ------------------------------
  // Convert dd/mm/yyyy → yyyy-mm-dd
  // ------------------------------
  /*String convertToMySQLDate(String ddmmyyyy) {
    try {
      final parts = ddmmyyyy.split('/');
      final day = parts[0].padLeft(2, '0');
      final month = parts[1].padLeft(2, '0');
      final year = parts[2];
      return "$year-$month-$day";
    } catch (e) {
      return ddmmyyyy;
    }
  */
  String convertToMySQLDate(String ddmmyyyy) {
    try { final parts = ddmmyyyy.split('/');
      final day = parts[0].padLeft(2, '0');
      final month = parts[1].padLeft(2, '0');
      final year = parts[2];
    return "$year-$month-$day";  }
     catch (e) {
     return ddmmyyyy;  } }// fallback



  // -----------------------------------------------------
  // Generate TID is handled on backend — good practice
  // -----------------------------------------------------

  void _generate() async {
    if (_phone.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please enter contact number')),
      );
      return;
    }

    setState(() => isGenerating = true);

    try {
// ------------------------------------------
// Prepare proper (unmasked) payload
// ------------------------------------------
      final userData = {
        "name": widget.name,
        "document_type":
        widget.docType == DocType.aadhaar ? "aadhaar" : "passport",
        "document_number": widget.docType == DocType.aadhaar
            ? widget.aadhaar.replaceAll(' ', '')
            : widget.passport.replaceAll(' ', ''),
        "dob": (widget.dob.trim().isEmpty ||
            widget.dob.trim().toLowerCase() == "n/a")
            ? null
            : convertToMySQLDate(widget.dob),
        "age": int.tryParse(widget.age) ?? 0,
        "nationality": widget.nationality,
        "address": widget.address,
        "phone": "$code ${_phone.text}",
        "emergency_phone":
        _em.text.trim().isEmpty ? null : "$code ${_em.text.trim()}",
      };


// ------------------------------------------
// Call Backend
// ------------------------------------------
    final response = await ApiService.registerUser(userData);

// ------------------------------------------
// CASE: Duplicate Aadhaar / Passport Found
// ------------------------------------------
    if (response["ok"] == false && response["touristId"] != null) {
    final existingTid = response["touristId"];
    final errorMsg = response["error"] ?? "Already registered";

    if (!mounted) return;

    showDialog(
    context: context,
    builder: (_) => AlertDialog(
    title: Text(errorMsg),
    content: Text("Showing your existing Tourist QR Code."),
    actions: [
    TextButton(
    onPressed: () {
    Navigator.of(context).pop();

    Navigator.push(
    context,
    MaterialPageRoute(
    builder: (_) => TouristQRCodePage(
    docType: widget.docType,
    touristId: existingTid,
    name: widget.name,
    age: widget.age,
    aadhaarOrPassportMasked: widget.docType == DocType.aadhaar
    ? _mask(widget.aadhaar)
        : _mask(widget.passport),
    addressOrNationality: widget.docType == DocType.aadhaar
    ? widget.address
        : widget.nationality,
    contact: "$code ${_phone.text}",
    emergency: _em.text.trim().isEmpty
    ? "Not Provided"
        : "$code ${_em.text.trim()}",
    ),
    ),
    );
    },
    child: Text("OK"),
    )
    ],
    ),
    );

    return; // STOP normal flow
    }

// ------------------------------------------
// CASE: Backend did not return touristId
// ------------------------------------------
    if (response["touristId"] == null) {
    throw Exception("Backend touristId missing");
    }

    final tid = response["touristId"];

    if (!mounted) return;

// ------------------------------------------
// Success dialog for new registration
// ------------------------------------------
    showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => AlertDialog(
    content: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
    Container(
    width: 84,
    height: 84,
    decoration: BoxDecoration(
    shape: BoxShape.circle,
    color: Colors.green[50],
    ),
    child: Center(
    child: Icon(Icons.check_circle, color: Colors.green, size: 60),
    ),
    ),
    SizedBox(height: 10),
    Text(
    'Tourist ID created successfully!',
    textAlign: TextAlign.center,
    style: TextStyle(fontWeight: FontWeight.w700),
    ),
    ],
    ),
    actions: [
    TextButton(
    child: Text('OK'),
    onPressed: () {
    Navigator.of(context).pop();

    // Move to QR page
    Navigator.push(
    context,
    MaterialPageRoute(
    builder: (_) => TouristQRCodePage(
    docType: widget.docType,
    touristId: tid,
    name: widget.name,
    age: widget.age,
    aadhaarOrPassportMasked: widget.docType == DocType.aadhaar
    ? _mask(widget.aadhaar)
        : _mask(widget.passport),
    addressOrNationality: widget.docType == DocType.aadhaar
    ? widget.address
        : widget.nationality,
    contact: "$code ${_phone.text}",
    emergency: _em.text.trim().isEmpty
    ? "Not Provided"
        : "$code ${_em.text}",
    ),
    ),
    );
    },
    ),
    ],
    ),
    );


    } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('Registration failed: $e')),
    );
    } finally {
    if (mounted) setState(() => isGenerating = false);
    }
  }


  // ------------------------------------------
  // UI
  // ------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.indigo),
        title: Text('Confirm Details', style: TextStyle(color: Colors.indigo)),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Confirm extracted details',
                  style:
                  TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              SizedBox(height: 10),

              // -------------------------
              // GlassCard — Details
              // -------------------------
              GlassCard(
                child: Column(children: [
                  _rw('Name', widget.name),
                  Divider(),
                  _rw(
                      widget.docType == DocType.aadhaar
                          ? 'Aadhaar'
                          : 'Passport',
                      widget.docType == DocType.aadhaar
                          ? _mask(widget.aadhaar)
                          : _mask(widget.passport)),
                  Divider(),
                  _rw('DOB', widget.dob),
                  Divider(),
                  _rw('Age', widget.age),

                ]),
              ),

              SizedBox(height: 12),

              // PHONE
              Row(children: [
                DropdownButton<String>(
                  value: code,
                  items: codes
                      .map((c) =>
                      DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setState(() => code = v!),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    decoration:
                    InputDecoration(labelText: 'Contact number'),
                  ),
                )
              ]),

              SizedBox(height: 8),

              // Emergency PHONE
              Row(children: [
                DropdownButton<String>(
                  value: code,
                  items: codes
                      .map((c) =>
                      DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setState(() => code = v!),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _em,
                    keyboardType: TextInputType.phone,
                    decoration:
                    InputDecoration(labelText: 'Emergency number '),
                  ),
                )
              ]),

              SizedBox(height: 12),

              // BUTTONS
              Row(children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context)
                        .pushAndRemoveUntil(
                        MaterialPageRoute(
                            builder: (_) => RegistrationChoicePage()),
                            (r) => false),
                    style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12))),
                    child: Text('Rescan'),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: isGenerating ? null : _generate,
                    icon: isGenerating
                        ? SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                        : Icon(Icons.qr_code, color: Colors.white),
                    label: Text(
                      isGenerating ? 'Processing...' : 'Generate ID',
                      style: TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo,
                        padding: EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12))),
                  ),
                ),
              ]),

              SizedBox(height: 8),


            ],
          ),
        ),
      ),
    );
  }

  // Row widget
  Widget _rw(String l, String v) => Padding(
    padding: EdgeInsets.symmetric(vertical: 8),
    child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(l, style: TextStyle(fontWeight: FontWeight.w700)),
          Flexible(child: Text(v, textAlign: TextAlign.right))
        ]),
  );
}
