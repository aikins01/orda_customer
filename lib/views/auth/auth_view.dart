import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:orda_customer/commands/auth_command.dart';
import 'package:orda_customer/components/orda_button.dart';
import 'package:orda_customer/components/orda_loading_indicator.dart';
import 'package:orda_customer/components/orda_textfield.dart';
import 'package:orda_customer/models/country.dart';
import 'package:orda_customer/services/navigation_service.dart';
import 'package:orda_customer/utils/constants.dart';
import 'package:orda_customer/utils/soft_edge/control_point.dart';
import 'package:orda_customer/utils/soft_edge/control_point_type.dart';
import 'package:orda_customer/utils/soft_edge/edge_blur.dart';
import 'package:orda_customer/utils/soft_edge/edge_type.dart';
import 'package:orda_customer/utils/soft_edge/soft_edge_blur.dart';
import 'package:nb_utils/nb_utils.dart' show LineIcons, toast;
import 'package:google_fonts/google_fonts.dart';
import 'package:orda_customer/views/index_views/layout_view.dart';

enum AuthStep { phone, verification, details }

class AuthView extends ConsumerStatefulWidget {
  const AuthView({super.key});

  @override
  ConsumerState<AuthView> createState() => _AuthViewState();
}

class _AuthViewState extends ConsumerState<AuthView> {
  AuthStep _currentStep = AuthStep.phone;
  bool _isLoading = false;
  String _phoneInput = '';
  String _nameInput = '';
  String _emailInput = '';
  bool _userExists = false;
  String? _registrationToken;
  final Country _selectedCountry = Country.all.firstWhere(
    (c) => c.code == 'GH',
  );
  final _verificationControllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final _otpFocusNodes = List.generate(6, (_) => FocusNode());
  final _otpRawInputController = TextEditingController();

  final _formData = {'phone': '', 'name': '', 'email': ''};

  final _errors = <String, String>{};
  String? _receivedOtp;
  Timer? _resendTimer;
  int _resendCountdown = 0;
  bool _canResend = false;

  @override
  void dispose() {
    for (var controller in _verificationControllers) {
      controller.dispose();
    }
    for (var focusNode in _otpFocusNodes) {
      focusNode.dispose();
    }
    _otpRawInputController.dispose();
    _resendTimer?.cancel();
    super.dispose();
  }

  void _startResendTimer() {
    _resendCountdown = 60;
    _canResend = false;
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_resendCountdown > 0) {
          _resendCountdown--;
        } else {
          _canResend = true;
          _resendTimer?.cancel();
        }
      });
    });
  }

  void _fillOtpFromCode(String code) {
    final cleanCode = code.replaceAll(RegExp(r'\D'), '');
    
    if (cleanCode.length >= 6) {
      for (int i = 0; i < 6 && i < cleanCode.length; i++) {
        _verificationControllers[i].text = cleanCode[i];
      }
      setState(() {});
      if (cleanCode.length >= 6) {
        _handleVerification();
      }
    } else if (cleanCode.length > 0) {
      for (int i = 0; i < cleanCode.length && i < 6; i++) {
        _verificationControllers[i].text = cleanCode[i];
      }
      final nextIndex = cleanCode.length < 6 ? cleanCode.length : 5;
      if (nextIndex < 6) {
        _otpFocusNodes[nextIndex].requestFocus();
      }
      setState(() {});
    }
  }

  Future<void> _checkClipboardForCode() async {
    try {
      final clipboardData = await Clipboard.getData(Clipboard.kTextPlain);
      if (clipboardData?.text != null) {
        final clipText = clipboardData!.text!;
        final codeMatch = RegExp(r'\b\d{6}\b').firstMatch(clipText);
        if (codeMatch != null) {
          _fillOtpFromCode(codeMatch.group(0)!);
          return;
        }
        
        final separatedMatch = RegExp(r'\b\d{3}[-\s]\d{3}\b').firstMatch(clipText);
        if (separatedMatch != null) {
          _fillOtpFromCode(separatedMatch.group(0)!);
          return;
        }
        
        final digitsOnly = clipText.replaceAll(RegExp(r'\D'), '');
        if (digitsOnly.length == 6) {
          _fillOtpFromCode(digitsOnly);
        }
      }
    } catch (e) {
      debugPrint('Error checking clipboard: $e');
    }
  }

  void _handlePhoneChange(String value) {
    setState(() {
      _phoneInput = value;
      _formData['phone'] = value;
      _errors.remove('phone');
    });
  }

  Future<void> _handlePhoneSubmit() async {
    final rawPhone = _phoneInput.replaceAll(RegExp(r'\D'), '');
    if (rawPhone.length < 9) {
      setState(() => _errors['phone'] = 'Please enter a valid phone number');
      return;
    }

    final formattedPhone = '+${_selectedCountry.dialCode}$rawPhone';
    setState(() {
      _isLoading = true;
      _formData['phone'] = formattedPhone;
      _errors.remove('phone');
    });

    try {
      final authCommand = ref.read(authCommandProvider);
      final response = await authCommand.requestOTP(formattedPhone);

      if (response != null && response['status'] == 'success') {
        setState(() {
          _userExists = response['user_exists'] ?? false;
          _currentStep = AuthStep.verification;
          _isLoading = false;
        });
        _startResendTimer();
        Future.delayed(const Duration(milliseconds: 500), _checkClipboardForCode);
        toast(response['message'] ?? 'OTP sent successfully');
      } else {
        setState(() {
          _isLoading = false;
          _errors['phone'] = response?['message'] ?? 'Failed to send OTP';
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errors['phone'] = 'An error occurred. Please try again.';
      });
    }
  }

  Future<void> _handleRegister() async {
    if (_nameInput.isEmpty) {
      setState(() => _errors['name'] = 'Please enter your name');
      return;
    }

    if (_emailInput.isEmpty) {
      setState(() => _errors['email'] = 'Please enter your email');
      return;
    }

    final nameParts = _nameInput.trim().split(' ');
    final firstName = nameParts.first;
    final lastName = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';

    setState(() {
      _isLoading = true;
      _errors.clear();
    });

    try {
      final authCommand = ref.read(authCommandProvider);
      final response = await authCommand.registerNewUser(
        email: _emailInput.trim(),
        firstName: firstName,
        lastName: lastName,
        phoneNumber: _formData['phone'] ?? '',
      );

      if (response != null && response['status'] == 'success') {
        setState(() => _isLoading = false);
        NavigationService().navigateToScreen(
          page: const MainLayoutView(),
          isNewTask: true,
        );
        toast(response['message'] ?? 'Registration successful!');
      } else {
        setState(() {
          _isLoading = false;
          if (response?['detail']?.toString().contains(
                'Invalid or expired registration token',
              ) ==
              true) {
            _errors['general'] =
                'Session expired. Please verify your phone again.';
          } else {
            _errors['general'] = response?['message'] ?? 'Registration failed';
          }
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errors['general'] = 'An error occurred. Please try again.';
      });
    }
  }

  Future<void> _handleVerification() async {
    String otp = '';
    for (var controller in _verificationControllers) {
      otp += controller.text;
    }

    if (otp.length < 6) {
      toast('Please enter a valid verification code');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authCommand = ref.read(authCommandProvider);
      final response = await authCommand.verifyOTP(
        _formData['phone'] ?? '',
        otp,
      );

      if (response != null && response['status'] == 'success') {
        final userExists = response['user_exists'] ?? false;

        if (userExists) {
          setState(() => _isLoading = false);
          NavigationService().navigateToScreen(
            page: const MainLayoutView(),
            isNewTask: true,
          );
          toast(response['message'] ?? 'Login successful!');
        } else {
          setState(() {
            _registrationToken = response['registration_token'];
            _currentStep = AuthStep.details;
            _isLoading = false;
          });
          toast(
            response['message'] ??
                'Phone verified! Please complete your registration.',
          );
        }
      } else {
        setState(() => _isLoading = false);
        toast(
          response?['message'] ??
              'Invalid verification code. Please try again.',
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      toast('Verification failed. Please try again.');
    }
  }

  Widget _buildPhoneStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'MY PHONE NUMBER IS',
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: Colors.black,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 5),
        OrdaTextfield(
          hintText: 'Mobile number',
          fieldType: OrdaTextFieldType.phone,
          selectedCountry: _selectedCountry,
          onCountryTap: () {},
          onChanged: _handlePhoneChange,
          onSubmitted: _handlePhoneSubmit,
          backgroundColor: Colors.white,
        ),
        if (_errors['phone'] != null) ...[
          const SizedBox(height: 8),
          Text(
            _errors['phone']!,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: Colors.red),
          ),
        ],
        const SizedBox(height: 15),
        Text(
          'We need your mobile number to verify your account and to be able to get in touch.',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: Colors.black, height: 1.5),
        ),
        const SizedBox(height: 16),
        RichText(
          text: TextSpan(
            text: 'By continuing you agree to our ',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: const Color(0xFF666666)),
            children: const [
              TextSpan(
                text: 'Terms of Use',
                style: TextStyle(
                  decoration: TextDecoration.underline,
                  decorationColor: Color(0xFF666666),
                ),
              ),
              TextSpan(text: ' and our '),
              TextSpan(
                text: 'Privacy Policy',
                style: TextStyle(
                  decoration: TextDecoration.underline,
                  decorationColor: Color(0xFF666666),
                ),
              ),
              TextSpan(text: '.'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDetailsStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 60),
        Text(
          'MY DETAILS ARE',
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: Colors.black,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 24),
        OrdaTextfield(
          hintText: 'Full Name',
          fieldType: OrdaTextFieldType.name,
          prefixIcon: LineIcons.user,
          backgroundColor: Colors.white,
          onChanged: (value) {
            setState(() {
              _nameInput = value;
              _errors.remove('name');
            });
          },
        ),
        const SizedBox(height: 16),
        OrdaTextfield(
          hintText: 'Email Address',
          fieldType: OrdaTextFieldType.email,
          keyboardType: TextInputType.emailAddress,
          prefixIcon: LineIcons.envelope,
          backgroundColor: Colors.white,
          onChanged: (value) {
            setState(() {
              _emailInput = value;
              _errors.remove('email');
            });
          },
        ),
        if (_errors['name'] != null ||
            _errors['email'] != null ||
            _errors['general'] != null) ...[
          const SizedBox(height: 8),
          if (_errors['name'] != null)
            Text(
              _errors['name']!,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: Colors.red),
            ),
          if (_errors['email'] != null)
            Text(
              _errors['email']!,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: Colors.red),
            ),
          if (_errors['general'] != null)
            Text(
              _errors['general']!,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: Colors.red),
            ),
        ],
        const SizedBox(height: 15),
        Text(
          'We need these details to create your account and personalize your experience.',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: Colors.black, height: 1.5),
        ),
      ],
    );
  }

  Widget _buildVerificationStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 60),
        Text(
          'MY PIN CODE IS',
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: Colors.black,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 5),
        Stack(
          children: [
            // hidden field for SMS autofill and full paste detection
            Positioned.fill(
              child: TextField(
                controller: _otpRawInputController,
                style: const TextStyle(
                  color: Colors.transparent,
                  fontSize: 0.1,
                ),
                cursorColor: Colors.transparent,
                cursorWidth: 0,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  fillColor: Colors.transparent,
                  filled: false,
                  contentPadding: EdgeInsets.zero,
                ),
                onChanged: (value) {
                  if (value.length >= 6) {
                    _fillOtpFromCode(value);
                  }
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(6, (index) {
                return GestureDetector(
                  onTap: () {
                    _otpFocusNodes[index].requestFocus();
                  },
                  onLongPress: () async {
                    await _checkClipboardForCode();
                  },
                  child: KeyboardListener(
                    focusNode: FocusNode(),
                    onKeyEvent: (event) {
                      if (event is KeyDownEvent &&
                          event.logicalKey == LogicalKeyboardKey.backspace &&
                          _verificationControllers[index].text.isEmpty &&
                          index > 0) {
                        _otpFocusNodes[index - 1].requestFocus();
                        _verificationControllers[index - 1].clear();
                      }
                    },
                    child: OrdaTextfield(
                      controller: _verificationControllers[index],
                      focusNode: _otpFocusNodes[index],
                      hintText: '',
                      fieldType: OrdaTextFieldType.otp,
                      backgroundColor: Colors.white,
                      onPaste: _fillOtpFromCode,
                      onChanged: (value) {
                        setState(() {});
                        if (value.isNotEmpty && index < 5) {
                          _otpFocusNodes[index + 1].requestFocus();
                        } else if (value.isEmpty && index > 0) {
                          _otpFocusNodes[index - 1].requestFocus();
                        }

                        if (_verificationControllers.every(
                          (controller) => controller.text.isNotEmpty,
                        )) {
                          _handleVerification();
                        }
                      },
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
        const SizedBox(height: 15),
        Text(
          'Check your SMS messages. We\'ve sent you the PIN at ${_formData['phone']}',
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: Colors.black, height: 1.5),
        ),
        const SizedBox(height: 16),
        Center(
          child: _isLoading
              ? const OrdaLoadingIndicator(
                  size: 16,
                  color: ordaPrimary,
                  strokeWidth: 4,
                )
              : TextButton(
                  onPressed: _canResend
                      ? () async {
                          setState(() => _isLoading = true);
                          try {
                            final authCommand = ref.read(authCommandProvider);
                            final response = await authCommand.resendOTP(
                              _formData['phone'] ?? '',
                            );

                            if (response != null &&
                                response['status'] == 'success') {
                              _startResendTimer();
                              final message =
                                  response['message'] as String? ?? '';
                              final otpRegex = RegExp(r'[A-Z0-9\-]+');
                              final match = otpRegex.firstMatch(message);
                              if (match != null) {
                                _receivedOtp = match.group(0);
                                debugPrint('Extracted OTP: $_receivedOtp');
                              }
                              toast('OTP resent successfully');
                            } else {
                              toast('Failed to resend OTP. Please try again.');
                            }
                          } catch (e) {
                            debugPrint('Resend OTP error: $e');
                            toast('Failed to resend OTP. Please try again.');
                          } finally {
                            setState(() => _isLoading = false);
                          }
                        }
                      : null,
                  child: Text(
                    _canResend
                        ? 'Didn\'t receive SMS?'
                        : 'Resend in ${_resendCountdown}s',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: _canResend
                          ? const Color(0xFF666666)
                          : Colors.grey[400],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildCurrentStep() {
    switch (_currentStep) {
      case AuthStep.phone:
        return _buildPhoneStep();
      case AuthStep.verification:
        return _buildVerificationStep();
      case AuthStep.details:
        return _buildDetailsStep();
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final cardHeight = _currentStep == AuthStep.details
        ? screenHeight * 0.9
        : screenHeight * 0.7;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/auth-bg.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SoftEdgeBlur(
              edges: [
                EdgeBlur(
                  type: EdgeType.topEdge,
                  size: 5,
                  sigma: 30,
                  tileMode: TileMode.clamp,
                  controlPoints: [
                    ControlPoint(position: 0.0, type: ControlPointType.visible),
                    ControlPoint(
                      position: 1.0,
                      type: ControlPointType.transparent,
                    ),
                  ],
                ),
              ],
              child: Container(
                height: cardHeight,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.white.withValues(alpha: 0.0), Colors.white],
                    stops: const [0.0, 0.15],
                  ),
                ),
                child: Stack(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
                      child: _buildCurrentStep(),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_currentStep != AuthStep.phone)
            Positioned(
              top: 60,
              left: 5,
              child: IconButton(
                onPressed: () {
                  setState(() {
                    if (_currentStep == AuthStep.verification) {
                      _currentStep = AuthStep.phone;
                    } else if (_currentStep == AuthStep.details) {
                      _currentStep = AuthStep.verification;
                    }
                  });
                },
                icon: const Icon(
                  LineIcons.arrow_left,
                  color: Colors.black,
                  size: 24,
                ),
              ),
            ),
          if (_currentStep == AuthStep.phone && _phoneInput.length >= 9)
            Positioned(
              bottom:
                  MediaQuery.of(context).viewInsets.bottom +
                  (MediaQuery.of(context).viewInsets.bottom > 0 ? 20 : 40),
              left: 24,
              right: 24,
              child: OrdaButton(
                onPressed: _handlePhoneSubmit,
                isLoading: _isLoading,
                isFullWidth: true,
                size: OrdaButtonSize.lg,
                child: const Text('Continue'),
              ),
            ),
          if (_currentStep == AuthStep.details &&
              _nameInput.isNotEmpty &&
              _emailInput.isNotEmpty)
            Positioned(
              bottom:
                  MediaQuery.of(context).viewInsets.bottom +
                  (MediaQuery.of(context).viewInsets.bottom > 0 ? 20 : 40),
              left: 24,
              right: 24,
              child: OrdaButton(
                onPressed: _handleRegister,
                isLoading: _isLoading,
                isFullWidth: true,
                size: OrdaButtonSize.lg,
                child: const Text('Complete'),
              ),
            ),
        ],
      ),
    );
  }
}
