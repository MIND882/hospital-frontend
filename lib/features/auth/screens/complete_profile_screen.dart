import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth_cubit.dart';
import '../../../core/router/route_names.dart';

class CompleteProfileScreen extends StatefulWidget {
  final String phone;

  const CompleteProfileScreen({super.key, required this.phone});

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  String? _selectedGender;
  String? _selectedBloodGroup;

  static const _genders = ['male', 'female', 'other'];
  static const _bloodGroups = ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-'];

  bool get _isValid =>
      _nameController.text.trim().length >= 2 &&
      _ageController.text.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _nameController.addListener(() => setState(() {}));
    _ageController.addListener(() => setState(() {}));
  }

  void _submit() {
    if (!_isValid) return;
    FocusScope.of(context).unfocus();

    final age = int.tryParse(_ageController.text);
    context.read<AuthCubit>().completeProfile(
      phone: widget.phone,
      name: _nameController.text.trim(),
      age: age,
      gender: _selectedGender,
      bloodGroup: _selectedBloodGroup,
      email: _emailController.text.trim().isEmpty
          ? null
          : _emailController.text.trim(),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is ProfileCompleted) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            RouteNames.home,
            (_) => false,
          );
        } else if (state is AuthError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message,
                  style: const TextStyle(fontFamily: 'Sora')),
              backgroundColor: const Color(0xFFFF6B6B),
              behavior: SnackBarBehavior.floating,
              shape:
                  RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              margin: const EdgeInsets.all(16),
            ),
          );
        }
      },
      builder: (context, state) {
        final isLoading = state is AuthLoading;

        return Scaffold(
          backgroundColor: const Color(0xFF0B1F3A),
          body: SafeArea(
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 40),

                    // Progress indicator
                    Row(
                      children: [
                        const _ProgressDot(active: true, done: true),
                        _ProgressLine(),
                        const _ProgressDot(active: true, done: true),
                        _ProgressLine(),
                        const _ProgressDot(active: true, done: false),
                      ],
                    ),

                    const SizedBox(height: 32),

                    const Text(
                      'Complete\nYour Profile ✍️',
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        height: 1.2,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Help us personalize your healthcare experience.',
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 14,
                        color: Color(0xFF8BA3C0),
                      ),
                    ),

                    const SizedBox(height: 40),

                    // ── Full Name ──────────────────────────────────────────
                    const _FieldLabel('Full Name *'),
                    const SizedBox(height: 8),
                    _InputField(
                      controller: _nameController,
                      hint: 'Anand Chauhan',
                      icon: Icons.person_outline_rounded,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z ]')),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // ── Age ────────────────────────────────────────────────
                    const _FieldLabel('Age *'),
                    const SizedBox(height: 8),
                    _InputField(
                      controller: _ageController,
                      hint: '21',
                      icon: Icons.cake_outlined,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(3),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // ── Gender ─────────────────────────────────────────────
                    const _FieldLabel('Gender'),
                    const SizedBox(height: 8),
                    Row(
                      children: _genders.map((g) {
                        final selected = _selectedGender == g;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _selectedGender = selected ? null : g),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              decoration: BoxDecoration(
                                color: selected
                                    ? const Color(0xFF00C6AE).withValues(alpha: 0.15)
                                    : const Color(0xFF1E3354),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: selected
                                      ? const Color(0xFF00C6AE)
                                      : Colors.transparent,
                                  width: 1.5,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    g == 'male' ? '👨' : g == 'female' ? '👩' : '🧑',
                                    style: const TextStyle(fontSize: 22),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _capitalize(g),
                                    style: TextStyle(
                                      fontFamily: 'Sora',
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: selected
                                          ? const Color(0xFF00C6AE)
                                          : const Color(0xFF8BA3C0),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 20),

                    // ── Blood Group ────────────────────────────────────────
                    const _FieldLabel('Blood Group'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _bloodGroups.map((bg) {
                        final selected = _selectedBloodGroup == bg;
                        return GestureDetector(
                          onTap: () => setState(
                              () => _selectedBloodGroup = selected ? null : bg),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              color: selected
                                  ? const Color(0xFFFF6B6B).withValues(alpha: 0.15)
                                  : const Color(0xFF1E3354),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: selected
                                    ? const Color(0xFFFF6B6B)
                                    : Colors.transparent,
                                width: 1.5,
                              ),
                            ),
                            child: Text(
                              bg,
                              style: TextStyle(
                                fontFamily: 'Sora',
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: selected
                                    ? const Color(0xFFFF6B6B)
                                    : const Color(0xFF8BA3C0),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 20),

                    // ── Email (Optional) ───────────────────────────────────
                    const _FieldLabel('Email (Optional)'),
                    const SizedBox(height: 8),
                    _InputField(
                      controller: _emailController,
                      hint: 'anand@example.com',
                      icon: Icons.mail_outline_rounded,
                      keyboardType: TextInputType.emailAddress,
                    ),

                    const SizedBox(height: 40),

                    // CTA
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
                              onTap: isLoading || !_isValid ? null : _submit,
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
                                        'Save & Continue',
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

                    const SizedBox(height: 16),

                    // Skip
                    Center(
                      child: TextButton(
                        onPressed: () => Navigator.pushNamedAndRemoveUntil(
                          context,
                          RouteNames.home,
                          (_) => false,
                        ),
                        child: const Text(
                          'Skip for now',
                          style: TextStyle(
                            fontFamily: 'Sora',
                            fontSize: 13,
                            color: Color(0xFF4A6580),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

// ── Shared sub-widgets ────────────────────────────────────────────────────────

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: const TextStyle(
          fontFamily: 'Sora',
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: Color(0xFF8BA3C0),
          letterSpacing: 0.3,
        ),
      );
}

class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;

  const _InputField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.keyboardType,
    this.inputFormatters,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: const Color(0xFF1E3354),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Icon(icon, color: const Color(0xFF4A6580), size: 20),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              inputFormatters: inputFormatters,
              style: const TextStyle(
                fontFamily: 'Sora',
                fontSize: 15,
                color: Colors.white,
              ),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(
                  fontFamily: 'Sora',
                  color: Color(0xFF4A6580),
                  fontSize: 14,
                ),
                border: InputBorder.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressDot extends StatelessWidget {
  final bool active;
  final bool done;
  const _ProgressDot({required this.active, required this.done});

  @override
  Widget build(BuildContext context) => Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: done
              ? const Color(0xFF00C6AE)
              : active
                  ? const Color(0xFF00C6AE).withValues(alpha: 0.4)
                  : const Color(0xFF1E3354),
          border: Border.all(
            color: active ? const Color(0xFF00C6AE) : const Color(0xFF1E3354),
            width: 1.5,
          ),
        ),
      );
}

class _ProgressLine extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          height: 2,
          color: const Color(0xFF00C6AE).withValues(alpha: 0.3),
        ),
      );
}