import 'dart:async';
import 'package:flutter/material.dart';
import 'package:separate_sih/screens/registration_choice_page.dart';
import '../utils/api_service.dart';
import 'home_page.dart';

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController phoneCtrl = TextEditingController();
  final TextEditingController otpCtrl = TextEditingController();

  bool showOtpField = false;
  bool otpSent = false;
  bool canResend = false;
  int timerCount = 30;
  Timer? _timer;

  String countryCode = "+91";
  final List<String> codes = ["+91", "+1", "+44", "+61", "+81", "+974"];


  void sendOtp() async {
    String phone = "$countryCode ${phoneCtrl.text.trim()}";

    if (phoneCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Enter mobile number")),
      );
      return;
    }

    bool ok = await ApiService.sendOtp(phone);

    if (ok) {
      setState(() {
        showOtpField = true;
        otpSent = true;
        canResend = false;
        timerCount = 30;
      });

      startOtpTimer();

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("OTP sent successfully")));
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Mobile not registered")));
    }
  }


  void startOtpTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(Duration(seconds: 1), (t) {
      if (timerCount == 0) {
        setState(() {
          canResend = true;
        });
        t.cancel();
      } else {
        setState(() {
          timerCount--;
        });
      }
    });
  }


  void verifyOtp() async {
    String phone = "$countryCode ${phoneCtrl.text.trim()}";
    String otp = otpCtrl.text.trim();

    if (otp.length != 4) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Enter valid 4-digit OTP")));
      return;
    }

    final response = await ApiService.verifyOtp(phone, otp);

    if (response["ok"] == true) {
      String touristId = response["touristId"];

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => HomePage(touristId: touristId)),
      );
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Invalid OTP")));
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xffeef1ff),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 18, vertical: 80),
            child: Column(
              children: [
                SizedBox(height: 25),
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/travionlogo.jpeg',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),

                SizedBox(height: 25),
                Text("Welcome Back!",
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.indigo,
                    )),
                SizedBox(height: 6),
                Text("Secure and seamless login",
                    style: TextStyle(color: Colors.black45)),
                SizedBox(height: 30),


                Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black12,
                          blurRadius: 12,
                          offset: Offset(0, 4))
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Mobile Number"),
                      SizedBox(height: 8),

                      Row(
                        children: [
                          DropdownButton<String>(
                            value: countryCode,
                            items: codes
                                .map((c) => DropdownMenuItem(
                                value: c, child: Text(c)))
                                .toList(),
                            onChanged: (v) =>
                                setState(() => countryCode = v!),
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                    color: Colors.indigo.shade100),
                                color: Color(0xfff5f7ff),
                              ),
                              child: TextField(
                                controller: phoneCtrl,
                                keyboardType: TextInputType.phone,
                                decoration: InputDecoration(
                                  prefixIcon: Icon(Icons.phone,
                                      color: Colors.indigo),
                                  hintText: "Enter your mobile number",
                                  border: InputBorder.none,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 20),


                      SizedBox(
                        width: double.infinity,
                        child: TextButton(
                          onPressed: sendOtp,
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.symmetric(vertical: 14),
                            foregroundColor: Colors.white,
                            backgroundColor: Colors.indigo,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text("Send OTP"),
                        ),
                      ),

                      if (showOtpField) ...[
                        SizedBox(height: 20),
                        Text("Enter OTP"),
                        SizedBox(height: 8),

                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                                color: Colors.indigo.shade100),
                            color: Color(0xfff5f7ff),
                          ),
                          child: TextField(
                            controller: otpCtrl,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              prefixIcon:
                              Icon(Icons.lock, color: Colors.indigo),
                              hintText: "Enter 4-digit OTP",
                              border: InputBorder.none,
                            ),
                          ),
                        ),

                        SizedBox(height: 10),

                        Center(
                          child: canResend
                              ? TextButton(
                            onPressed: sendOtp,
                            child: Text("Resend OTP",
                                style: TextStyle(
                                    color: Colors.deepPurple,
                                    fontWeight: FontWeight.bold)),
                          )
                              : Text("Resend OTP in ${timerCount}s",
                              style: TextStyle(color: Colors.grey)),
                        ),

                        SizedBox(height: 15),


                        SizedBox(
                          width: double.infinity,
                          child: TextButton(
                            onPressed: verifyOtp,
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.symmetric(vertical: 14),
                              foregroundColor: Colors.white,
                              backgroundColor: Colors.deepPurple,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14)),
                            ),
                            child: Text("Sign In"),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                SizedBox(height: 20),


                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Don't have an account? "),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => RegistrationChoicePage()),
                        );
                      },
                      child: Text("Register Here",
                          style: TextStyle(
                              color: Colors.indigo,
                              fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
