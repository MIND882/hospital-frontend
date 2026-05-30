import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth_cubit.dart';
import '../../../core/router/route_names.dart';

class OtpScreen extends StatefulWidget {
  final String phone;
  final bool isNewUser;
  final int expiresInSeconds;
  final Map<String, bool> channels;

  const OtpScreen({
    super.key,
    required this.phone,
    required this.isNewUser,
    required this.expiresInSeconds,
    required this.channels,
  });

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  // 6 controllers — one per OTP digit
  final List<TextEditingController> _controllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  late int _secondsLeft;
  Timer? _timer;
  bool _canResend = false;

  @override
  void initState() {
    super.initState();
    _secondsLeft = widget.expiresInSeconds;
    _startTimer();

    // Auto focus first field
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(_focusNodes[0]);
    });
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft <= 0) {
        t.cancel();
        setState(() => _canResend = true);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  String get _timerText {
    final m = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final s = (_secondsLeft % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  String get _otp => _controllers.map((c) => c.text).join();

  bool get _isComplete => _otp.length == 6;

  void _onDigitChanged(String value, int index) {
    if (value.length == 1) {
      // Move forward
      if (index < 5) {
        FocusScope.of(context).requestFocus(_focusNodes[index + 1]);
      } else {
        // Last digit filled — auto submit
        _focusNodes[index].unfocus();
        if (_isComplete) _verifyOtp();
      }
    } else if (value.isEmpty && index > 0) {
      // Backspace — move backward
      FocusScope.of(context).requestFocus(_focusNodes[index - 1]);
    }
    setState(() {});
  }

  // Handle paste of full OTP
  void _handlePaste(String pasted) {
    final digits = pasted.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 6) {
      for (int i = 0; i < 6; i++) {
        _controllers[i].text = digits[i];
      }
      _focusNodes[5].requestFocus();
      setState(() {});
      Future.delayed(const Duration(milliseconds: 100), _verifyOtp);
    }
  }

  void _verifyOtp() {
    if (!_isComplete) return;
    context.read<AuthCubit>().verifyOtp(widget.phone, _otp);
  }

  void _resendOtp() {
    if (!_canResend) return;
    setState(() {
      _canResend = false;
      _secondsLeft = 300;
      for (var c in _controllers) {
        c.clear();
      }
    });
    _timer?.cancel();
    _startTimer();
    FocusScope.of(context).requestFocus(_focusNodes[0]);
    context.read<AuthCubit>().resendOtp(widget.phone);
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final maskedPhone =
        '${widget.phone.substring(0, widget.phone.length - 4)}****';

    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is OtpVerified) {
          if (state.isProfileComplete) {
            Navigator.pushNamedAndRemoveUntil(
              context,
              RouteNames.home,
              (_) => false,
            );
          } else {
            Navigator.pushReplacementNamed(
              context,
              RouteNames.completeProfile,
              arguments: {
                'phone': widget.phone,
                'accessToken': state.accessToken,
              },
            );
          }
        } else if (state is AuthError) {
          // Clear OTP on error
          for (final c in _controllers) {
            c.clear();
          }
          FocusScope.of(context).requestFocus(_focusNodes[0]);
          _showSnack(context, state.message, isError: true);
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

                  // Back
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
                    'Verify OTP 🔐',
                    style: TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  RichText(
                    text: TextSpan(
                      style: const TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 15,
                        color: Color(0xFF8BA3C0),
                        height: 1.5,
                      ),
                      children: [
                        const TextSpan(text: 'OTP sent to '),
                        TextSpan(
                          text: maskedPhone,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextSpan(
                          text:
                              '\nvia ${_channelText(widget.channels)}',
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 48),

                  // OTP Fields
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(6, (i) => _OtpDigitField(
                      controller: _controllers[i],
                      focusNode: _focusNodes[i],
                      onChanged: (v) => _onDigitChanged(v, i),
                      onPaste: _handlePaste,
                      isFilled: _controllers[i].text.isNotEmpty,
                    )),
                  ),

                  const SizedBox(height: 32),

                  // Timer / Resend
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Timer
                      Row(
                        children: [
                          const Icon(
                            Icons.timer_outlined,
                            size: 16,
                            color: Color(0xFF8BA3C0),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _canResend ? 'OTP expired' : 'Expires in $_timerText',
                            style: TextStyle(
                              fontFamily: 'Sora',
                              fontSize: 13,
                              color: _secondsLeft < 30
                                  ? const Color(0xFFFF6B6B)
                                  : const Color(0xFF8BA3C0),
                            ),
                          ),
                        ],
                      ),
                      // Resend
                      GestureDetector(
                        onTap: _canResend ? _resendOtp : null,
                        child: Text(
                          'Resend OTP',
                          style: TextStyle(
                            fontFamily: 'Sora',
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: _canResend
                                ? const Color(0xFF00C6AE)
                                : const Color(0xFF4A6580),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 48),

                  // Verify Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 200),
                      opacity: _isComplete ? 1.0 : 0.5,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: const Color(0xFF00C6AE),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: _isComplete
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
                            onTap: isLoading || !_isComplete ? null : _verifyOtp,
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
                                      'Verify & Continue',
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

                  const SizedBox(height: 24),

                  // Channel info
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (widget.channels['sms'] == true) ...[
                        const Icon(Icons.sms_outlined,
                            size: 14, color: Color(0xFF00C6AE)),
                        const SizedBox(width: 4),
                        const Text('SMS',
                            style: TextStyle(
                                fontFamily: 'Sora',
                                fontSize: 12,
                                color: Color(0xFF8BA3C0))),
                        const SizedBox(width: 12),
                      ],
                      if (widget.channels['whatsapp'] == true) ...[
                        const Icon(Icons.chat_bubble_outline,
                            size: 14, color: Color(0xFF25D366)),
                        const SizedBox(width: 4),
                        const Text('WhatsApp',
                            style: TextStyle(
                                fontFamily: 'Sora',
                                fontSize: 12,
                                color: Color(0xFF8BA3C0))),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _channelText(Map<String, bool> channels) {
    final active = <String>[];
    if (channels['sms'] == true) active.add('SMS');
    if (channels['whatsapp'] == true) active.add('WhatsApp');
    return active.isEmpty ? 'SMS' : active.join(' & ');
  }
}

// ── OTP Digit Field ─────────────────────────────────────────────────────────

class _OtpDigitField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onPaste;
  final bool isFilled;

  const _OtpDigitField({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onPaste,
    required this.isFilled,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 46,
      height: 56,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isFilled
              ? const Color(0xFF00C6AE).withValues(alpha: 0.15)
              : const Color(0xFF1E3354),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isFilled
                ? const Color(0xFF00C6AE)
                : focusNode.hasFocus
                    ? const Color(0xFF00C6AE).withValues(alpha: 0.5)
                    : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: TextField(
          controller: controller,
          focusNode: focusNode,
          keyboardType: TextInputType.number,
          maxLength: 1,
          textAlign: TextAlign.center,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          style: const TextStyle(
            fontFamily: 'Sora',
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
          decoration: const InputDecoration(
            border: InputBorder.none,
            counterText: '',
          ),
          onChanged: onChanged,
          // Handle paste
          onTap: () async {
            final clipboard = await Clipboard.getData('text/plain');
            if (clipboard?.text != null) {
              final pasted = clipboard!.text!.trim();
              if (pasted.length == 6) onPaste(pasted);
            }
          },
        ),
      ),
    );
  }
}

void _showSnack(BuildContext context, String message, {bool isError = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message,
          style: const TextStyle(fontFamily: 'Sora', fontSize: 13)),
      backgroundColor:
          isError ? const Color(0xFFFF6B6B) : const Color(0xFF00C6AE),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
    ),
  );
}