import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth_cubit.dart';
import '../../../core/router/route_names.dart';

class PhoneLoginScreen extends StatefulWidget {
  const PhoneLoginScreen({super.key});

  @override
  State<PhoneLoginScreen> createState() => _PhoneLoginScreenState();
}

class _PhoneLoginScreenState extends State<PhoneLoginScreen> {
  final _phoneController = TextEditingController();
  final _focusNode = FocusNode();
  final String _countryCode = '+91';
  bool _isValid = false;

  @override
  void initState() {
    super.initState();
    _phoneController.addListener(_validate);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(_focusNode);
    });
  }

  void _validate() {
    final digits = _phoneController.text.replaceAll(RegExp(r'\D'), '');
    setState(() => _isValid = digits.length == 10);
  }

  String get _fullPhone =>
      '$_countryCode${_phoneController.text.replaceAll(RegExp(r'\D'), '')}';

  void _sendOtp() {
    if (!_isValid) return;
    FocusScope.of(context).unfocus();
    context.read<AuthCubit>().sendOtp(_fullPhone);
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is OtpSent) {
          Navigator.pushNamed(
            context,
            RouteNames.otp,
            arguments: {
              'phone': state.phone,
              'isNewUser': state.isNewUser,
              'expiresInSeconds': state.expiresInSeconds,
              'channels': state.channels,
            },
          );
        } else if (state is AuthError) {
          _showSnack(context, state.message, isError: true);
        } else if (state is AuthRateLimited) {
          _showSnack(context, '⏱ Too many requests. Wait an hour.', isError: true);
        }
      },
      builder: (context, state) {
        final isLoading = state is AuthLoading;
        return Scaffold(
          backgroundColor: const Color(0xFF0B1F3A),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 32),

                  // Back button
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E3354),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Header
                  const Text(
                    'Welcome to\nMediBook 👋',
                    style: TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      height: 1.2,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Enter your mobile number to continue.',
                    style: TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 15,
                      color: Color(0xFF8BA3C0),
                    ),
                  ),

                  const SizedBox(height: 48),

                  // Phone Field Label
                  const Text(
                    'Mobile Number',
                    style: TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF8BA3C0),
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Phone Input Row
                  Container(
                    height: 58,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E3354),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _focusNode.hasFocus
                            ? const Color(0xFF00C6AE)
                            : Colors.transparent,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        // Country Code
                        GestureDetector(
                          onTap: () {}, // Future: country picker
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Row(
                              children: [
                                const Text('🇮🇳', style: TextStyle(fontSize: 20)),
                                const SizedBox(width: 6),
                                Text(
                                  _countryCode,
                                  style: const TextStyle(
                                    fontFamily: 'Sora',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: Color(0xFF8BA3C0),
                                  size: 18,
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Divider
                        Container(
                          width: 1,
                          height: 28,
                          color: const Color(0xFF2D4D6E),
                        ),
                        // Phone field
                        Expanded(
                          child: TextField(
                            controller: _phoneController,
                            focusNode: _focusNode,
                            keyboardType: TextInputType.phone,
                            maxLength: 10,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            style: const TextStyle(
                              fontFamily: 'Sora',
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                              letterSpacing: 2,
                            ),
                            decoration: const InputDecoration(
                              hintText: '9876543210',
                              hintStyle: TextStyle(
                                fontFamily: 'Sora',
                                color: Color(0xFF4A6580),
                                letterSpacing: 1,
                                fontSize: 16,
                              ),
                              border: InputBorder.none,
                              counterText: '',
                              contentPadding: EdgeInsets.symmetric(horizontal: 16),
                            ),
                            onSubmitted: (_) => _sendOtp(),
                          ),
                        ),
                        // Check icon
                        if (_isValid)
                          const Padding(
                            padding: EdgeInsets.only(right: 16),
                            child: Icon(
                              Icons.check_circle_rounded,
                              color: Color(0xFF00C6AE),
                              size: 22,
                            ),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),
                  const Text(
                    'We\'ll send you a 6-digit OTP via SMS & WhatsApp',
                    style: TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 12,
                      color: Color(0xFF4A6580),
                    ),
                  ),

                  const SizedBox(height: 40),

                  // CTA Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 200),
                      opacity: _isValid ? 1.0 : 0.5,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: const Color(0xFF00C6AE),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: _isValid
                              ? [
                                  BoxShadow(
                                    color: const Color(0xFF00C6AE).withValues(alpha: 0.35),
                                    blurRadius: 20,
                                    offset: const Offset(0, 8),
                                  ),
                                ]
                              : [],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: isLoading ? null : _sendOtp,
                            child: Center(
                              child: isLoading
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2.5,
                                      ),
                                    )
                                  : const Text(
                                      'Send OTP',
                                      style: TextStyle(
                                        fontFamily: 'Sora',
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Terms
                  Center(
                    child: RichText(
                      textAlign: TextAlign.center,
                      text: const TextSpan(
                        style: TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 12,
                          color: Color(0xFF4A6580),
                        ),
                        children: [
                          TextSpan(text: 'By continuing, you agree to our '),
                          TextSpan(
                            text: 'Terms of Service',
                            style: TextStyle(color: Color(0xFF00C6AE)),
                          ),
                          TextSpan(text: ' and '),
                          TextSpan(
                            text: 'Privacy Policy',
                            style: TextStyle(color: Color(0xFF00C6AE)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

void _showSnack(BuildContext context, String message, {bool isError = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        message,
        style: const TextStyle(fontFamily: 'Sora', fontSize: 13),
      ),
      backgroundColor: isError ? const Color(0xFFFF6B6B) : const Color(0xFF00C6AE),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
    ),
  );
}