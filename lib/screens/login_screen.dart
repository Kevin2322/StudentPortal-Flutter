// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:stradia_ace/providers/auth_provider.dart';
import 'package:stradia_ace/providers/student_provider.dart';
import 'package:stradia_ace/screens/otp_screen.dart';
import 'package:stradia_ace/screens/registration_screen.dart';
import 'package:stradia_ace/utils/app_colors.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stradia_ace/utils/app_fonts.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _mobileController = TextEditingController();
  bool _isMainLoading = false;

  @override
  void dispose() {
    _mobileController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final double screenWidth = size.width;
    // Base width of 375 for scaling
    final double scaleFactor = (screenWidth / 375.0).clamp(0.8, 1.2);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: Scaffold(
          backgroundColor: AppColors.darkBg,
          body: SingleChildScrollView(
            child: Container(
              width: double.infinity,
              height: size.height,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black,
                    AppColors.darkBlueGradient,
                    AppColors.deepAccent,
                  ],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
              ),
              child: Column(
                children: [
                  // Top Header Section (Non-Scrollable)
                  Expanded(
                    flex: 35,
                    child: SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 24.0 * scaleFactor,
                          vertical: 20 * scaleFactor,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            // Sign In Steps
                            Row(
                              children: [
                                Container(
                                  width: 30 * scaleFactor,
                                  height: 2,
                                  color: AppColors.primaryAccent,
                                ),
                                SizedBox(width: 8 * scaleFactor),
                                Text(
                                  'SIGN IN',
                                  style: AppFonts.main(
                                    color: Colors.white.withOpacity(0.6),
                                    fontSize: 11 * scaleFactor,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 20 * scaleFactor),
                            // Heading
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: RichText(
                                text: TextSpan(
                                  style: AppFonts.main(
                                    fontSize: 42 * scaleFactor,
                                    height: 1.1,
                                    fontWeight: FontWeight.w900,
                                  ),
                                  children: [
                                    const TextSpan(
                                      text: 'WELCOME\n',
                                      style: TextStyle(color: Colors.white),
                                    ),
                                    TextSpan(
                                      text: 'BACK, CHAMPION',
                                      style: TextStyle(
                                        color: AppColors.primaryAccent,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(height: 50 * scaleFactor),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Bottom Form Section (Non-Scrollable)
                  Expanded(
                    flex: 55,
                    child: Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(40),
                          topRight: Radius.circular(40),
                        ),
                      ),
                      child: SafeArea(
                        top: false,
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 28 * scaleFactor,
                            vertical: 32 * scaleFactor,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Mobile Verification Header
                              Row(
                                children: [
                                  Container(
                                    width: 32 * scaleFactor,
                                    height: 32 * scaleFactor,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.deepAccent,
                                    ),
                                    child: Icon(
                                      Icons.smartphone_rounded,
                                      color: Colors.white,
                                      size: 16 * scaleFactor,
                                    ),
                                  ),
                                  SizedBox(width: 12 * scaleFactor),
                                  Text(
                                    'MOBILE VERIFICATION',
                                    style: AppFonts.main(
                                      color: AppColors.deepAccent,
                                      fontSize: 14 * scaleFactor,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                  const Spacer(),
                                  Expanded(
                                    child: Container(
                                      height: 1.5,
                                      color: AppColors.deepAccent,
                                    ),
                                  ),
                                  SizedBox(width: 8 * scaleFactor),
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.deepAccent,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 15 * scaleFactor),

                              // Phone Input
                              Row(
                                children: [
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 16 * scaleFactor,
                                      vertical: 18 * scaleFactor,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(color: Colors.black12),
                                    ),
                                    child: Row(
                                      children: [
                                        Text(
                                          'IN',
                                          style: AppFonts.main(
                                            color: Colors.black54,
                                            fontSize: 14 * scaleFactor,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        SizedBox(width: 8 * scaleFactor),
                                        Text(
                                          '+91',
                                          style: AppFonts.main(
                                            color: Colors.black,
                                            fontSize: 16 * scaleFactor,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: 12 * scaleFactor),
                                  Expanded(
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 20 * scaleFactor,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: Colors.black12,
                                        ),
                                      ),
                                      child: TextField(
                                        controller: _mobileController,
                                        keyboardType: TextInputType.number,
                                        inputFormatters: [
                                          FilteringTextInputFormatter
                                              .digitsOnly,
                                        ],
                                        maxLength: 10,
                                        style: AppFonts.main(
                                          fontSize: 18 * scaleFactor,
                                          fontWeight: FontWeight.w900,
                                          color: Colors.black,
                                          letterSpacing: 2,
                                        ),
                                        decoration: const InputDecoration(
                                          border: InputBorder.none,
                                          counterText: '',
                                          hintText: '9876543210',
                                          hintStyle: TextStyle(
                                            color: Colors.black12,
                                          ),
                                          contentPadding: EdgeInsets.symmetric(
                                            vertical: 18,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                "WE'LL SEND A 6-DIGIT OTP FOR VERIFICATION",
                                style: AppFonts.main(
                                  color: Colors.black45,
                                  fontSize: 10 * scaleFactor,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1,
                                ),
                              ),
                              const Spacer(),

                              // GET OTP Button
                              Container(
                                width: double.infinity,
                                height: 60 * scaleFactor,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(25),
                                  gradient: const LinearGradient(
                                    colors: [
                                      AppColors.darkBg,
                                      AppColors.deepAccent,
                                    ],
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.deepAccent
                                          .withOpacity(0.3),
                                      blurRadius: 15,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: ElevatedButton(
                                  onPressed: _isMainLoading
                                      ? null
                                      : _handleLogin,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                        25,
                                      ),
                                    ),
                                  ),
                                  child: _isMainLoading
                                      ? const CircularProgressIndicator(
                                          color: Colors.white,
                                        )
                                      : Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              'GET OTP',
                                              style: AppFonts.main(
                                                color: Colors.white,
                                                fontSize: 18 * scaleFactor,
                                                fontWeight: FontWeight.w900,
                                                letterSpacing: 1.5,
                                              ),
                                            ),
                                            SizedBox(
                                              width: 8 * scaleFactor,
                                            ),
                                            Icon(
                                              Icons.arrow_forward_rounded,
                                              color: Colors.white,
                                              size: 20 * scaleFactor,
                                            ),
                                          ],
                                        ),
                                ),
                              ),

                              SizedBox(height: 16 * scaleFactor),
                              // Security Info
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.verified_user_outlined,
                                    color: Colors.green,
                                    size: 16 * scaleFactor,
                                  ),
                                  SizedBox(width: 8 * scaleFactor),
                                  Text(
                                    'ENCRYPTED · SECURE · PRIVATE',
                                    style: AppFonts.main(
                                      color: Colors.black45,
                                      fontSize: 11 * scaleFactor,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                ],
                              ),

                              const Spacer(),
                              // Divider
                              Row(
                                children: [
                                  Expanded(
                                    child: Container(
                                      height: 1,
                                      color: Colors.black12,
                                    ),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 16 * scaleFactor,
                                    ),
                                    child: Text(
                                      'OR',
                                      style: AppFonts.main(
                                        color: Colors.black26,
                                        fontSize: 12 * scaleFactor,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Container(
                                      height: 1,
                                      color: Colors.black12,
                                    ),
                                  ),
                                ],
                              ),
                              const Spacer(),

                              // Register Button
                              InkWell(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const RegistrationScreen(),
                                    ),
                                  );
                                },
                                child: Container(
                                  width: double.infinity,
                                  height: 60 * scaleFactor,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(25),
                                    border: Border.all(
                                      color: Colors.black,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      'NEW ATHLETE? REGISTER',
                                      style: AppFonts.main(
                                        color: Colors.black,
                                        fontSize: 14 * scaleFactor,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 1.2,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showReactivateDialog() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final studentProvider = Provider.of<StudentProvider>(context, listen: false);
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    bool otpSent = false;
    bool isSending = false;
    bool isVerifying = false;
    String? dialogError;
    final TextEditingController otpController = TextEditingController();

    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              elevation: 0,
              backgroundColor: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.rectangle,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Warning or Key Icon based on state
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: (otpSent ? Colors.green : Colors.amber).withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        otpSent ? Icons.vpn_key_rounded : Icons.warning_amber_rounded,
                        color: otpSent ? Colors.green : Colors.amber,
                        size: 40,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      otpSent ? 'ENTER OTP' : 'ACCOUNT DEACTIVATED',
                      style: AppFonts.main(
                        color: AppColors.textDark,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      otpSent
                          ? 'We have sent a 6-digit OTP code to ${_mobileController.text}. Please enter it below to verify and reactivate your account.'
                          : 'Your account is currently deactivated. Would you like to reactivate it and receive a verification OTP?',
                      textAlign: TextAlign.center,
                      style: AppFonts.main(
                        color: AppColors.textGrey,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        height: 1.5,
                      ),
                    ),
                    
                    if (otpSent) ...[
                      const SizedBox(height: 20),
                      // OTP Input Box
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        decoration: BoxDecoration(
                          color: AppColors.fieldBg,
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                            color: dialogError != null ? Colors.red : AppColors.fieldBorder,
                            width: 1.5,
                          ),
                        ),
                        child: TextField(
                          controller: otpController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(6),
                          ],
                          textAlign: TextAlign.center,
                          style: AppFonts.main(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: Colors.black,
                            letterSpacing: 8,
                          ),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            hintText: '000000',
                            hintStyle: TextStyle(
                              color: Colors.black12,
                              letterSpacing: 8,
                            ),
                          ),
                          onChanged: (val) {
                            if (dialogError != null) {
                              setState(() {
                                dialogError = null;
                              });
                            }
                          },
                        ),
                      ),
                    ],

                    if (dialogError != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        dialogError!,
                        textAlign: TextAlign.center,
                        style: AppFonts.main(
                          color: Colors.red,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],

                    const SizedBox(height: 24),
                    
                    // Dialog Actions
                    Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: (isSending || isVerifying)
                                ? null
                                : () {
                                    Navigator.pop(dialogContext);
                                  },
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                                side: BorderSide(
                                  color: Colors.black.withOpacity(0.12),
                                  width: 1.5,
                                ),
                              ),
                            ),
                            child: Text(
                              'CANCEL',
                              style: AppFonts.main(
                                color: AppColors.textGrey,
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(25),
                              gradient: const LinearGradient(
                                colors: [
                                  AppColors.darkBg,
                                  AppColors.deepAccent,
                                ],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.deepAccent.withOpacity(0.3),
                                  blurRadius: 15,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              onPressed: (isSending || isVerifying)
                                  ? null
                                  : () async {
                                      if (!otpSent) {
                                        // Send OTP clicked
                                        setState(() {
                                          isSending = true;
                                          dialogError = null;
                                        });

                                        final success = await authProvider.sendOtp(_mobileController.text);

                                        setState(() {
                                          isSending = false;
                                        });

                                        if (success) {
                                          setState(() {
                                            otpSent = true;
                                          });
                                          scaffoldMessenger.showSnackBar(
                                            SnackBar(
                                              content: Text('OTP sent to ${_mobileController.text}'),
                                              backgroundColor: AppColors.success,
                                              behavior: SnackBarBehavior.floating,
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                            ),
                                          );
                                        } else {
                                          setState(() {
                                            dialogError = authProvider.errorMessage ?? 'Failed to send OTP';
                                          });
                                        }
                                      } else {
                                        // Verify clicked
                                        if (otpController.text.length < 6) {
                                          setState(() {
                                            dialogError = 'Enter 6-digit OTP';
                                          });
                                          return;
                                        }

                                        setState(() {
                                          isVerifying = true;
                                          dialogError = null;
                                        });

                                        final successVerify = await authProvider.verifyOtp(
                                          _mobileController.text,
                                          otpController.text,
                                        );

                                        if (successVerify) {
                                          // Get student ID
                                          final prefs = await SharedPreferences.getInstance();
                                          final studentIdStr = prefs.getString('studentId');
                                          final studentId = int.tryParse(studentIdStr ?? '');

                                          if (studentId != null) {
                                            final successReact = await studentProvider.reactivateStudent(studentId);

                                            if (successReact) {
                                              // Reactivation succeeded! Clear local auth state to remain on Login
                                              await authProvider.logout();

                                              if (dialogContext.mounted) {
                                                Navigator.pop(dialogContext); // Close dialog
                                              }

                                              scaffoldMessenger.showSnackBar(
                                                SnackBar(
                                                  content: const Text('Account reactivated successfully! Please sign in.'),
                                                  backgroundColor: AppColors.success,
                                                  behavior: SnackBarBehavior.floating,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(12),
                                                  ),
                                                ),
                                              );
                                            } else {
                                              setState(() {
                                                isVerifying = false;
                                                dialogError = studentProvider.errorMessage ?? 'Failed to reactivate account';
                                              });
                                            }
                                          } else {
                                            setState(() {
                                              isVerifying = false;
                                              dialogError = 'Failed to retrieve student ID';
                                            });
                                          }
                                        } else {
                                          setState(() {
                                            isVerifying = false;
                                            dialogError = authProvider.errorMessage ?? 'Invalid OTP';
                                          });
                                        }
                                      }
                                    },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(25),
                                ),
                              ),
                              child: (isSending || isVerifying)
                                  ? const SizedBox(
                                      height: 16,
                                      width: 16,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      otpSent ? 'VERIFY' : 'ACTIVATE',
                                      style: AppFonts.main(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 1,
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _handleLogin() async {
    if (_mobileController.text.isNotEmpty) {
      if (_mobileController.text.length < 10) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Enter a valid 10 digit mobile number'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
        return;
      }

      setState(() {
        _isMainLoading = true;
      });

      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final studentProvider = Provider.of<StudentProvider>(context, listen: false);
      final scaffoldMessenger = ScaffoldMessenger.of(context);
      final navigator = Navigator.of(context);

      try {
        final checkResult = await studentProvider.checkMobileNumber(_mobileController.text);

        if (checkResult['success'] == true) {
          // Account deactivated! Show confirmation popup
          setState(() {
            _isMainLoading = false;
          });
          if (mounted) {
            _showReactivateDialog();
          }
        } else {
          // Normal flow - send OTP
          final success = await authProvider.sendOtp(_mobileController.text);

          setState(() {
            _isMainLoading = false;
          });

          if (success) {
            scaffoldMessenger.showSnackBar(
              SnackBar(
                content: Text('OTP sent to ${_mobileController.text}'),
                backgroundColor: AppColors.success,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            );
            if (mounted) {
              navigator.push(
                MaterialPageRoute(
                  builder: (context) =>
                      OtpScreen(mobileNumber: _mobileController.text),
                ),
              );
            }
          } else {
            scaffoldMessenger.showSnackBar(
              SnackBar(
                content: Text(authProvider.errorMessage ?? 'Failed to send OTP'),
                backgroundColor: AppColors.error,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            );
          }
        }
      } catch (e) {
        setState(() {
          _isMainLoading = false;
        });
        scaffoldMessenger.showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter your mobile number'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }
}
