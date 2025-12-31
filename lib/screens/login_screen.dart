import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen(
      {super.key,
      required void Function(bool value) onThemeToggle,
      required void Function(String langCode) onLanguageChange});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController otpController = TextEditingController();

  bool isLoading = false;
  bool isOtpMode = false;
  String verificationId = '';
  String phoneNumberError = '';

  @override
  void initState() {
    super.initState();
    phoneController.addListener(_updatePhoneNumberError);
    otpController.addListener(_updateOtpButtonState);
  }

  @override
  void dispose() {
    phoneController.removeListener(_updatePhoneNumberError);
    otpController.removeListener(_updateOtpButtonState);
    phoneController.dispose();
    otpController.dispose();
    super.dispose();
  }

  void _updatePhoneNumberError() {
    setState(() {
      phoneNumberError =
          isPhoneNumberValid() ? '' : 'Phone number must be 11 digits';
    });
  }

  void _updateOtpButtonState() {
    setState(() {});
  }

  bool isPhoneNumberValid() {
    return phoneController.text.length == 11 &&
        RegExp(r'^[0-9]+$').hasMatch(phoneController.text);
  }

  Future<void> verifyPhoneNumber() async {
    if (!isPhoneNumberValid()) {
      setState(() {
        phoneNumberError = 'Please enter a valid 11-digit phone number.';
      });
      return;
    }

    setState(() {
      isLoading = true;
      phoneNumberError = '';
    });

    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: '+2${phoneController.text.trim()}',
        verificationCompleted: (PhoneAuthCredential credential) async {
          await _auth.signInWithCredential(credential);
          setState(() {
            isLoading = false;
          });
          Navigator.pushReplacementNamed(context, '/userInfo');
        },
        verificationFailed: (FirebaseAuthException e) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Verification Failed: ${e.message}')),
          );
          setState(() {
            isLoading = false;
          });
        },
        codeSent: (String verId, int? resendToken) {
          setState(() {
            verificationId = verId;
            isOtpMode = true;
            isLoading = false;
          });
        },
        codeAutoRetrievalTimeout: (String verId) {
          verificationId = verId;
        },
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> signInWithOTP() async {
    if (!RegExp(r'^\d{6}$').hasMatch(otpController.text)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid 6-digit OTP')),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: otpController.text.trim(),
      );
      await _auth.signInWithCredential(credential);

      Navigator.pushReplacementNamed(context, '/userInfo');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Login successful!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/images/auth/2341.png_860.png',
                  height: 200,
                ),
                const SizedBox(height: 32),
                if (!isOtpMode)
                  Column(
                    children: [
                      const Text(
                        'Enter your phone number:',
                        style: TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          prefixText: '+2 ',
                          prefixStyle: const TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          hintText: 'Please enter phone number',
                          labelText: 'Phone Number',
                          errorText: phoneNumberError.isNotEmpty
                              ? phoneNumberError
                              : null,
                          border: const OutlineInputBorder(),
                        ),
                        maxLength: 11,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: isLoading || !isPhoneNumberValid()
                            ? null
                            : verifyPhoneNumber,
                        child: isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white)
                            : const Text('Send OTP'),
                      ),
                    ],
                  )
                else
                  Column(
                    children: [
                      const Text(
                        'Enter the 6-digit OTP sent to your phone:',
                        style: TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: otpController,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        decoration: const InputDecoration(
                          labelText: 'Enter OTP',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: isLoading ||
                                otpController.text.length != 6 ||
                                !RegExp(r'^\d{6}$').hasMatch(otpController.text)
                            ? null
                            : signInWithOTP,
                        child: isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white)
                            : const Text('Verify OTP'),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          if (isLoading)
            Container(
              color: Colors.black54,
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),
    );
  }
}
