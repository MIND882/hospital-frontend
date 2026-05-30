import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/appointment_cubit.dart';
import '../bloc/appointment_state.dart';
import '../widgets/doctor_card.dart';
import '../../../core/router/route_names.dart';

class DoctorSearchScreen extends StatefulWidget {
  const DoctorSearchScreen({super.key});

  @override
  State<DoctorSearchScreen> createState() => _DoctorSearchScreenState();
}

class _DoctorSearchScreenState extends State<DoctorSearchScreen> {
  final _searchCtrl = TextEditingController();

  // Specialties
  static const _specialties = [
    'General', 'Cardiologist', 'Dermatologist', 'Neurologist',
    'Orthopedic', 'Pediatrician', 'Gynecologist', 'ENT',
    'Ophthalmologist', 'Psychiatrist', 'Dentist', 'Urologist',
  ];
  static const _specialtyIcons = {
    'General': '🩺', 'Cardiologist': '❤️', 'Dermatologist': '🧴',
    'Neurologist': '🧠', 'Orthopedic': '🦴', 'Pediatrician': '👶',
    'Gynecologist': '🌸', 'ENT': '👂', 'Ophthalmologist': '👁️',
    'Psychiatrist': '🧘', 'Dentist': '🦷', 'Urologist': '💧',
  };

  String _selectedSpecialty = 'General';
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  String? _timePreference;
  String _sortBy = 'distance';
  bool _searched = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _search() {
    FocusScope.of(context).unfocus();
    setState(() => _searched = true);
    context.read<AppointmentCubit>().searchDoctors(
          SearchFilter(
            specialty: _selectedSpecialty,
            preferredDate: _selectedDate,
            timePreference: _timePreference,
            sortBy: _sortBy,
            location: _searchCtrl.text.trim().isEmpty
                ? 'Mumbai'
                : _searchCtrl.text.trim(),
          ),
        );
  }

  String _formatDate(DateTime d) {
    const months = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${d.day} ${months[d.month]}';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
      builder: (context, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFF00C6AE),
            surface: Color(0xFF152A45),
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1F3A),
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E3354),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.arrow_back_ios_new_rounded,
                          color: Colors.white, size: 18),
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Text(
                      'Find a Doctor',
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Filters ────────────────────────────────────────────────────
            Container(
              margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFF152A45),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  // Location field
                  _FilterField(
                    controller: _searchCtrl,
                    hint: 'Area or city (e.g. Bandra, Mumbai)',
                    icon: Icons.location_on_outlined,
                  ),
                  const SizedBox(height: 12),

                  // Date & Time row
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: _pickDate,
                          child: _FilterChip(
                            icon: Icons.calendar_today_outlined,
                            label: _formatDate(_selectedDate),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _DropdownChip<String?>(
                          icon: Icons.access_time_rounded,
                          value: _timePreference,
                          hint: 'Any time',
                          items: const [
                            DropdownMenuItem(value: null, child: Text('Any time')),
                            DropdownMenuItem(
                                value: 'morning', child: Text('Morning')),
                            DropdownMenuItem(
                                value: 'afternoon', child: Text('Afternoon')),
                            DropdownMenuItem(
                                value: 'evening', child: Text('Evening')),
                          ],
                          onChanged: (v) =>
                              setState(() => _timePreference = v),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Sort row
                  Row(
                    children: [
                      const Text(
                        'Sort:',
                        style: TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 12,
                          color: Color(0xFF8BA3C0),
                        ),
                      ),
                      const SizedBox(width: 8),
                      for (final s in ['distance', 'rating', 'fee'])
                        GestureDetector(
                          onTap: () => setState(() => _sortBy = s),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: _sortBy == s
                                  ? const Color(0xFF00C6AE).withValues(alpha: 0.15)
                                  : const Color(0xFF1E3354),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: _sortBy == s
                                    ? const Color(0xFF00C6AE)
                                    : Colors.transparent,
                              ),
                            ),
                            child: Text(
                              s[0].toUpperCase() + s.substring(1),
                              style: TextStyle(
                                fontFamily: 'Sora',
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: _sortBy == s
                                    ? const Color(0xFF00C6AE)
                                    : const Color(0xFF8BA3C0),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // ── Specialty horizontal list ──────────────────────────────────
            SizedBox(
              height: 68,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _specialties.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, i) {
                  final sp = _specialties[i];
                  final selected = _selectedSpecialty == sp;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedSpecialty = sp),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: selected
                            ? const Color(0xFF00C6AE).withValues(alpha: 0.15)
                            : const Color(0xFF152A45),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected
                              ? const Color(0xFF00C6AE)
                              : Colors.transparent,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_specialtyIcons[sp] ?? '🩺',
                              style: const TextStyle(fontSize: 16)),
                          const SizedBox(width: 6),
                          Text(
                            sp,
                            style: TextStyle(
                              fontFamily: 'Sora',
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? const Color(0xFF00C6AE)
                                  : const Color(0xFF8BA3C0),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 14),

            // ── Search button ──────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: GestureDetector(
                onTap: _search,
                child: Container(
                  width: double.infinity,
                  height: 52,
                  decoration: BoxDecoration(
                    color: const Color(0xFF00C6AE),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00C6AE).withValues(alpha: 0.35),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Text(
                      'Search Doctors',
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ── Results ───────────────────────────────────────────────────
            Expanded(
              child: BlocBuilder<AppointmentCubit, AppointmentState>(
                builder: (context, state) {
                  if (state is AppointmentLoading) {
                    return const Center(
                      child: CircularProgressIndicator(
                          color: Color(0xFF00C6AE)),
                    );
                  }

                  if (state is AppointmentError) {
                    return _ErrorMsg(message: state.message, onRetry: _search);
                  }

                  if (state is DoctorsLoaded) {
                    if (state.doctors.isEmpty) {
                      return _EmptyResults(onReset: () {
                        setState(() {
                          _selectedSpecialty = 'General';
                          _timePreference = null;
                        });
                      });
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      itemCount: state.doctors.length + 1,
                      itemBuilder: (context, i) {
                        if (i == 0) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: Text(
                              '${state.total} doctors found',
                              style: const TextStyle(
                                fontFamily: 'Sora',
                                fontSize: 13,
                                color: Color(0xFF8BA3C0),
                              ),
                            ),
                          );
                        }
                        final doc = state.doctors[i - 1];
                        return DoctorCard(
  doctor: doc,
  onTap: () => Navigator.pushNamed(
    context,
    RouteNames.doctorDetail,
    arguments: {'doctor': doc},
  ),
);
                      },
                    );
                  }

                  if (!_searched) {
                    return const _SearchPrompt();
                  }

                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _FilterField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  const _FilterField(
      {required this.controller, required this.hint, required this.icon});

  @override
  Widget build(BuildContext context) => Container(
        height: 48,
        decoration: BoxDecoration(
          color: const Color(0xFF1E3354),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Icon(icon, color: const Color(0xFF4A6580), size: 18),
            ),
            Expanded(
              child: TextField(
                controller: controller,
                style: const TextStyle(
                    fontFamily: 'Sora', fontSize: 14, color: Colors.white),
                decoration: InputDecoration(
                  hintText: hint,
                  hintStyle: const TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 13,
                      color: Color(0xFF4A6580)),
                  border: InputBorder.none,
                ),
              ),
            ),
          ],
        ),
      );
}

class _FilterChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _FilterChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) => Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF1E3354),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF00C6AE), size: 16),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Sora',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      );
}

class _DropdownChip<T> extends StatelessWidget {
  final IconData icon;
  final T value;
  final String hint;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;
  const _DropdownChip({
    required this.icon,
    required this.value,
    required this.hint,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF1E3354),
          borderRadius: BorderRadius.circular(12),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<T>(
            value: value,
            hint: Text(
              hint,
              style: const TextStyle(
                  fontFamily: 'Sora', fontSize: 13, color: Color(0xFF4A6580)),
            ),
            icon: const Icon(Icons.keyboard_arrow_down_rounded,
                color: Color(0xFF4A6580), size: 18),
            dropdownColor: const Color(0xFF1E3354),
            style: const TextStyle(
                fontFamily: 'Sora', fontSize: 13, color: Colors.white),
            items: items,
            onChanged: onChanged,
            isDense: true,
          ),
        ),
      );
}

class _SearchPrompt extends StatelessWidget {
  const _SearchPrompt();

  @override
  Widget build(BuildContext context) => const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('🔍', style: TextStyle(fontSize: 52)),
            SizedBox(height: 16),
            Text(
              'Search for doctors',
              style: TextStyle(
                fontFamily: 'Sora',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Select specialty, date & location\nthen tap Search.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Sora',
                fontSize: 13,
                color: Color(0xFF8BA3C0),
                height: 1.5,
              ),
            ),
          ],
        ),
      );
}

class _EmptyResults extends StatelessWidget {
  final VoidCallback onReset;
  const _EmptyResults({required this.onReset});

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🏥', style: TextStyle(fontSize: 52)),
            const SizedBox(height: 16),
            const Text(
              'No doctors found',
              style: TextStyle(
                fontFamily: 'Sora',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Try a different specialty or date.',
              style: TextStyle(
                fontFamily: 'Sora',
                fontSize: 13,
                color: Color(0xFF8BA3C0),
              ),
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: onReset,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF00C6AE).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: const Color(0xFF00C6AE).withValues(alpha: 0.3)),
                ),
                child: const Text(
                  'Reset Filters',
                  style: TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF00C6AE),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
}

class _ErrorMsg extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorMsg({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('😕', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 14),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontFamily: 'Sora', fontSize: 13, color: Color(0xFF8BA3C0)),
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: onRetry,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF00C6AE),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text('Retry',
                    style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white)),
              ),
            ),
          ],
        ),
      );
}