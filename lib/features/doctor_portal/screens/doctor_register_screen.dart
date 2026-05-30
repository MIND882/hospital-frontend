import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/doctor_cubit.dart';
import '../../../core/router/route_names.dart';

class DoctorRegisterScreen extends StatefulWidget {
  const DoctorRegisterScreen({super.key});
  @override
  State<DoctorRegisterScreen> createState() => _DoctorRegisterScreenState();
}

class _DoctorRegisterScreenState extends State<DoctorRegisterScreen> {
  final _pageCtrl = PageController();
  int _step = 0;

  // Step 1 — Personal
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;

  // Step 2 — Professional
  final _qualCtrl = TextEditingController();
  final _licCtrl = TextEditingController();
  final _feeCtrl = TextEditingController();
  int _experience = 0;
  final List<String> _specialties = [];

  // Step 3 — Clinic
  final _clinicNameCtrl = TextEditingController();
  final _clinicAddrCtrl = TextEditingController();
  final _clinicPhoneCtrl = TextEditingController();
  final List<String> _workingDays = [];
  String _startTime = '09:00';
  String _endTime = '18:00';

  static const _allSpecialties = [
    'General Medicine', 'Cardiologist', 'Dermatologist', 'Neurologist',
    'Orthopedic', 'Pediatrician', 'Gynecologist', 'ENT', 'Ophthalmologist',
    'Psychiatrist', 'Dentist', 'Urologist', 'Oncologist', 'Endocrinologist',
  ];
  static const _dayLabels = [
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'
  ];
  static const _dayValues = [
    'monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday'
  ];

  void _next() {
    if (_step < 2) {
      _pageCtrl.nextPage(
          duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
      setState(() => _step++);
    } else {
      _submit();
    }
  }

  void _back() {
    if (_step > 0) {
      _pageCtrl.previousPage(
          duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
      setState(() => _step--);
    } else {
      Navigator.pop(context);
    }
  }

  void _submit() {
    context.read<DoctorCubit>().register(
          fullName: _nameCtrl.text.trim(),
          email: _emailCtrl.text.trim(),
          password: _passCtrl.text,
          specialties: _specialties,
          qualification: _qualCtrl.text.trim(),
          experienceYears: _experience,
          consultationFee: int.tryParse(_feeCtrl.text) ?? 500,
          medicalLicenseNumber: _licCtrl.text.trim(),
          workingDays: _workingDays,
          workingHoursStart: _startTime,
          workingHoursEnd: _endTime,
          clinicName: _clinicNameCtrl.text.trim(),
          clinicAddress: _clinicAddrCtrl.text.trim(),
          clinicPhone: _clinicPhoneCtrl.text.trim(),
        );
  }

  bool get _step1Valid =>
      _nameCtrl.text.trim().length >= 2 &&
      _emailCtrl.text.contains('@') &&
      _passCtrl.text.length >= 8;

  bool get _step2Valid =>
      _qualCtrl.text.isNotEmpty &&
      _licCtrl.text.isNotEmpty &&
      _feeCtrl.text.isNotEmpty &&
      _specialties.isNotEmpty;

  bool get _step3Valid =>
      _clinicNameCtrl.text.isNotEmpty &&
      _clinicAddrCtrl.text.isNotEmpty &&
      _workingDays.isNotEmpty;

  bool get _currentValid =>
      _step == 0 ? _step1Valid : _step == 1 ? _step2Valid : _step3Valid;

  @override
  void initState() {
    super.initState();
    for (final c in [_nameCtrl, _emailCtrl, _passCtrl, _qualCtrl, _licCtrl,
        _feeCtrl, _clinicNameCtrl, _clinicAddrCtrl]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final c in [_nameCtrl, _emailCtrl, _passCtrl, _qualCtrl, _licCtrl,
        _feeCtrl, _clinicNameCtrl, _clinicAddrCtrl, _clinicPhoneCtrl]) {
      c.dispose();
    }
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DoctorCubit, DoctorState>(
      listener: (context, state) {
        if (state is DoctorRegistered) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => AlertDialog(
              backgroundColor: const Color(0xFF152238),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              title: const Text('Registration Successful! 🎉',
                  style: TextStyle(
                      fontFamily: 'Sora',
                      color: Colors.white,
                      fontWeight: FontWeight.w700)),
              content: Text(
                'Your profile is pending verification.\n\nSlots created: ${state.data['slots_created']}\n\nAdmin will verify in 24-48 hours.',
                style: const TextStyle(
                    fontFamily: 'Sora',
                    color: Color(0xFF7B8FA8),
                    fontSize: 13),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pushReplacementNamed(
                        context, RouteNames.doctorLogin);
                  },
                  child: const Text('Go to Login',
                      style: TextStyle(
                          fontFamily: 'Sora',
                          color: Color(0xFF6C63FF),
                          fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          );
        } else if (state is DoctorError) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(state.message,
                style: const TextStyle(fontFamily: 'Sora')),
            backgroundColor: const Color(0xFFFF6B6B),
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            margin: const EdgeInsets.all(16),
          ));
        }
      },
      builder: (context, state) {
        final loading = state is DoctorLoading;
        return Scaffold(
          backgroundColor: const Color(0xFF0A1628),
          body: SafeArea(
            child: Column(
              children: [
                // ── Header ─────────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: _back,
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: const Color(0xFF152238),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.arrow_back_ios_new_rounded,
                              color: Colors.white, size: 18),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Register Practice',
                                style: TextStyle(
                                    fontFamily: 'Sora',
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white)),
                            Text('Step ${_step + 1} of 3',
                                style: const TextStyle(
                                    fontFamily: 'Sora',
                                    fontSize: 12,
                                    color: Color(0xFF7B8FA8))),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // ── Progress ───────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: List.generate(3, (i) {
                      return Expanded(
                        child: Container(
                          height: 4,
                          margin: EdgeInsets.only(right: i < 2 ? 6 : 0),
                          decoration: BoxDecoration(
                            color: i <= _step
                                ? const Color(0xFF6C63FF)
                                : const Color(0xFF1E3354),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      );
                    }),
                  ),
                ),

                const SizedBox(height: 20),

                // ── Pages ──────────────────────────────────────────────────
                Expanded(
                  child: PageView(
                    controller: _pageCtrl,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _Step1(
                        nameCtrl: _nameCtrl,
                        emailCtrl: _emailCtrl,
                        passCtrl: _passCtrl,
                        obscure: _obscure,
                        onToggleObscure: () =>
                            setState(() => _obscure = !_obscure),
                      ),
                      _Step2(
                        qualCtrl: _qualCtrl,
                        licCtrl: _licCtrl,
                        feeCtrl: _feeCtrl,
                        experience: _experience,
                        specialties: _specialties,
                        allSpecialties: _allSpecialties,
                        onExperienceChanged: (v) =>
                            setState(() => _experience = v),
                        onSpecialtyTap: (s) {
                          setState(() {
                            _specialties.contains(s)
                                ? _specialties.remove(s)
                                : _specialties.add(s);
                          });
                        },
                      ),
                      _Step3(
                        clinicNameCtrl: _clinicNameCtrl,
                        clinicAddrCtrl: _clinicAddrCtrl,
                        clinicPhoneCtrl: _clinicPhoneCtrl,
                        workingDays: _workingDays,
                        dayLabels: _dayLabels,
                        dayValues: _dayValues,
                        startTime: _startTime,
                        endTime: _endTime,
                        onDayTap: (v) {
                          setState(() {
                            _workingDays.contains(v)
                                ? _workingDays.remove(v)
                                : _workingDays.add(v);
                          });
                        },
                        onStartTimeChanged: (v) =>
                            setState(() => _startTime = v),
                        onEndTimeChanged: (v) => setState(() => _endTime = v),
                      ),
                    ],
                  ),
                ),

                // ── CTA ────────────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: _currentValid ? 1.0 : 0.45,
                    child: SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                              colors: [Color(0xFF6C63FF), Color(0xFF9C95FF)]),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: _currentValid
                              ? [
                                  BoxShadow(
                                    color: const Color(0xFF6C63FF)
                                        .withValues(alpha: 0.35),
                                    blurRadius: 16,
                                    offset: const Offset(0, 6),
                                  )
                                ]
                              : [],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: loading || !_currentValid ? null : _next,
                            child: Center(
                              child: loading
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2.5),
                                    )
                                  : Text(
                                      _step < 2 ? 'Continue' : 'Register',
                                      style: const TextStyle(
                                        fontFamily: 'Sora',
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ── Step sub-widgets ──────────────────────────────────────────────────────────

class _Step1 extends StatelessWidget {
  final TextEditingController nameCtrl, emailCtrl, passCtrl;
  final bool obscure;
  final VoidCallback onToggleObscure;
  const _Step1(
      {required this.nameCtrl,
      required this.emailCtrl,
      required this.passCtrl,
      required this.obscure,
      required this.onToggleObscure});

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Personal Details',
              style: TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Colors.white)),
          const SizedBox(height: 4),
          const Text('Your professional information',
              style:
                  TextStyle(fontFamily: 'Sora', color: Color(0xFF7B8FA8), fontSize: 14)),
          const SizedBox(height: 28),
          const _RegLabel('Full Name'),
          const SizedBox(height: 8),
          _RegField(controller: nameCtrl, hint: 'Dr. Rajesh Sharma', icon: Icons.person_outline_rounded),
          const SizedBox(height: 16),
          const _RegLabel('Official Email'),
          const SizedBox(height: 8),
          _RegField(
              controller: emailCtrl,
              hint: 'dr.sharma@clinic.com',
              icon: Icons.mail_outline_rounded,
              keyboardType: TextInputType.emailAddress),
          const SizedBox(height: 16),
          const _RegLabel('Password'),
          const SizedBox(height: 8),
          _RegPasswordField(
              controller: passCtrl, obscure: obscure, onToggle: onToggleObscure),
        ]),
      );
}

class _Step2 extends StatelessWidget {
  final TextEditingController qualCtrl, licCtrl, feeCtrl;
  final int experience;
  final List<String> specialties, allSpecialties;
  final ValueChanged<int> onExperienceChanged;
  final ValueChanged<String> onSpecialtyTap;

  const _Step2({
    required this.qualCtrl,
    required this.licCtrl,
    required this.feeCtrl,
    required this.experience,
    required this.specialties,
    required this.allSpecialties,
    required this.onExperienceChanged,
    required this.onSpecialtyTap,
  });

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Professional Details',
              style: TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Colors.white)),
          const SizedBox(height: 4),
          const Text('Your qualifications & expertise',
              style: TextStyle(
                  fontFamily: 'Sora', color: Color(0xFF7B8FA8), fontSize: 14)),
          const SizedBox(height: 28),
          const _RegLabel('Qualification'),
          const SizedBox(height: 8),
          _RegField(
              controller: qualCtrl,
              hint: 'MBBS, MD (Cardiology)',
              icon: Icons.school_outlined),
          const SizedBox(height: 16),
          const _RegLabel('Medical License Number'),
          const SizedBox(height: 8),
          _RegField(
              controller: licCtrl,
              hint: 'MCI-12345678',
              icon: Icons.verified_outlined),
          const SizedBox(height: 16),
          const _RegLabel('Consultation Fee (₹)'),
          const SizedBox(height: 8),
          _RegField(
              controller: feeCtrl,
              hint: '500',
              icon: Icons.currency_rupee_rounded,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly]),
          const SizedBox(height: 16),
          _RegLabel('Experience: $experience years'),
          Slider(
            value: experience.toDouble(),
            min: 0,
            max: 50,
            divisions: 50,
            activeColor: const Color(0xFF6C63FF),
            inactiveColor: const Color(0xFF1E3354),
            onChanged: (v) => onExperienceChanged(v.round()),
          ),
          const SizedBox(height: 16),
          const _RegLabel('Specialties (select all that apply)'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: allSpecialties.map((s) {
              final sel = specialties.contains(s);
              return GestureDetector(
                onTap: () => onSpecialtyTap(s),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: sel
                        ? const Color(0xFF6C63FF).withValues(alpha: 0.15)
                        : const Color(0xFF152238),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                        color: sel
                            ? const Color(0xFF6C63FF)
                            : const Color(0xFF2D4A6E)),
                  ),
                  child: Text(s,
                      style: TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: sel
                              ? const Color(0xFF6C63FF)
                              : const Color(0xFF7B8FA8))),
                ),
              );
            }).toList(),
          ),
        ]),
      );
}

class _Step3 extends StatelessWidget {
  final TextEditingController clinicNameCtrl, clinicAddrCtrl, clinicPhoneCtrl;
  final List<String> workingDays;
  final List<String> dayLabels, dayValues;
  final String startTime, endTime;
  final ValueChanged<String> onDayTap;
  final ValueChanged<String> onStartTimeChanged, onEndTimeChanged;

  const _Step3({
    required this.clinicNameCtrl,
    required this.clinicAddrCtrl,
    required this.clinicPhoneCtrl,
    required this.workingDays,
    required this.dayLabels,
    required this.dayValues,
    required this.startTime,
    required this.endTime,
    required this.onDayTap,
    required this.onStartTimeChanged,
    required this.onEndTimeChanged,
  });

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Clinic Details',
              style: TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Colors.white)),
          const SizedBox(height: 4),
          const Text('Where you practice',
              style: TextStyle(
                  fontFamily: 'Sora', color: Color(0xFF7B8FA8), fontSize: 14)),
          const SizedBox(height: 28),
          const _RegLabel('Clinic Name'),
          const SizedBox(height: 8),
          _RegField(
              controller: clinicNameCtrl,
              hint: 'City Heart Clinic',
              icon: Icons.local_hospital_outlined),
          const SizedBox(height: 16),
          const _RegLabel('Clinic Address'),
          const SizedBox(height: 8),
          _RegField(
              controller: clinicAddrCtrl,
              hint: '12, MG Road, Bandra, Mumbai',
              icon: Icons.location_on_outlined),
          const SizedBox(height: 16),
          const _RegLabel('Clinic Phone (optional)'),
          const SizedBox(height: 8),
          _RegField(
              controller: clinicPhoneCtrl,
              hint: '022-12345678',
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone),
          const SizedBox(height: 20),
          const _RegLabel('Working Days'),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (i) {
              final val = dayValues[i];
              final sel = workingDays.contains(val);
              return GestureDetector(
                onTap: () => onDayTap(val),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: sel
                        ? const Color(0xFF6C63FF)
                        : const Color(0xFF152238),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(dayLabels[i],
                        style: TextStyle(
                            fontFamily: 'Sora',
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: sel
                                ? Colors.white
                                : const Color(0xFF7B8FA8))),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 20),
          const _RegLabel('Working Hours'),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _TimeDropdown(
                  label: 'Start',
                  value: startTime,
                  onChanged: onStartTimeChanged,
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text('to',
                    style: TextStyle(
                        fontFamily: 'Sora',
                        color: Color(0xFF7B8FA8))),
              ),
              Expanded(
                child: _TimeDropdown(
                  label: 'End',
                  value: endTime,
                  onChanged: onEndTimeChanged,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
        ]),
      );
}

class _TimeDropdown extends StatelessWidget {
  final String label, value;
  final ValueChanged<String> onChanged;
  const _TimeDropdown(
      {required this.label, required this.value, required this.onChanged});

  static List<String> get _times {
    final list = <String>[];
    for (int h = 6; h <= 22; h++) {
      list.add('${h.toString().padLeft(2, '0')}:00');
      list.add('${h.toString().padLeft(2, '0')}:30');
    }
    return list;
  }

  @override
  Widget build(BuildContext context) => Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF152238),
          borderRadius: BorderRadius.circular(12),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: value,
            dropdownColor: const Color(0xFF152238),
            style: const TextStyle(
                fontFamily: 'Sora', fontSize: 13, color: Colors.white),
            icon: const Icon(Icons.keyboard_arrow_down_rounded,
                color: Color(0xFF4A6280), size: 18),
            items: _times
                .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                .toList(),
            onChanged: (v) => onChanged(v!),
            isDense: true,
          ),
        ),
      );
}

// Shared form helpers
class _RegLabel extends StatelessWidget {
  final String text;
  const _RegLabel(this.text);
  @override
  Widget build(BuildContext context) => Text(text,
      style: const TextStyle(
          fontFamily: 'Sora',
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: Color(0xFF7B8FA8)));
}

class _RegField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  const _RegField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.keyboardType,
    this.inputFormatters,
  });
  @override
  Widget build(BuildContext context) => Container(
        height: 52,
        decoration: BoxDecoration(
          color: const Color(0xFF152238),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Icon(icon, color: const Color(0xFF4A6280), size: 18),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              inputFormatters: inputFormatters,
              style: const TextStyle(
                  fontFamily: 'Sora', fontSize: 14, color: Colors.white),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(
                    fontFamily: 'Sora', color: Color(0xFF4A6280), fontSize: 13),
                border: InputBorder.none,
              ),
            ),
          ),
        ]),
      );
}

class _RegPasswordField extends StatelessWidget {
  final TextEditingController controller;
  final bool obscure;
  final VoidCallback onToggle;
  const _RegPasswordField(
      {required this.controller,
      required this.obscure,
      required this.onToggle});
  @override
  Widget build(BuildContext context) => Container(
        height: 52,
        decoration: BoxDecoration(
          color: const Color(0xFF152238),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 14),
            child: Icon(Icons.lock_outline_rounded,
                color: Color(0xFF4A6280), size: 18),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              obscureText: obscure,
              style: const TextStyle(
                  fontFamily: 'Sora', fontSize: 14, color: Colors.white),
              decoration: const InputDecoration(
                hintText: '8+ characters',
                hintStyle: TextStyle(
                    fontFamily: 'Sora', color: Color(0xFF4A6280), fontSize: 13),
                border: InputBorder.none,
              ),
            ),
          ),
          IconButton(
            icon: Icon(
                obscure
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: const Color(0xFF4A6280),
                size: 18),
            onPressed: onToggle,
          ),
        ]),
      );
}