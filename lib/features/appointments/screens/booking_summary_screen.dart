import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/appointment_cubit.dart';
import '../bloc/appointment_state.dart';
import '../../../core/router/route_names.dart';

class BookingSummaryScreen extends StatefulWidget {
  final DoctorResult doctor;
  final SlotModel slot;
  final DateTime date;

  const BookingSummaryScreen({
    super.key,
    required this.doctor,
    required this.slot,
    required this.date,
  });

  @override
  State<BookingSummaryScreen> createState() => _BookingSummaryScreenState();
}

class _BookingSummaryScreenState extends State<BookingSummaryScreen> {
  String _paymentMethod = 'pay_at_clinic'; // 'advance' | 'pay_at_clinic'
  final String _reason = '';
  final _reasonCtrl = TextEditingController();
  final List<String> _selectedSymptoms = [];

  static const _symptomOptions = [
    'Fever', 'Headache', 'Cough', 'Chest pain',
    'Stomach ache', 'Back pain', 'Fatigue', 'Dizziness',
  ];

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  String _formatDate(DateTime d) {
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    const months = ['', 'January', 'February', 'March', 'April', 'May', 'June',
        'July', 'August', 'September', 'October', 'November', 'December'];
    return '${days[d.weekday - 1]}, ${d.day} ${months[d.month]} ${d.year}';
  }

  void _confirm() {
    context.read<AppointmentCubit>().bookAppointment(
          doctorId: widget.doctor.id,
          slotId: widget.slot.id,
          date: widget.date,
          paymentMethod: _paymentMethod,
          reason: _reasonCtrl.text.trim().isEmpty ? null : _reasonCtrl.text.trim(),
          symptoms: _selectedSymptoms,
        );
  }

  @override
  Widget build(BuildContext context) {
    final doc = widget.doctor;
    final platformFee = (doc.consultationFee * 0.20).round();
    final doctorShare = doc.consultationFee - platformFee;

    return BlocConsumer<AppointmentCubit, AppointmentState>(
      listener: (context, state) {
        if (state is BookingSuccess) {
          Navigator.pushReplacementNamed(
            context,
            RouteNames.bookingConfirmation,
            arguments: {'result': state.result},
          );
        } else if (state is PaymentRequired) {
          // TODO: launch Razorpay here with state.result.paymentDetails
          Navigator.pushReplacementNamed(
            context,
            RouteNames.payment,
            arguments: {'bookingResult': state.result},
          );
        } else if (state is AppointmentError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message,
                  style: const TextStyle(fontFamily: 'Sora')),
              backgroundColor: const Color(0xFFFF6B6B),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              margin: const EdgeInsets.all(16),
            ),
          );
        }
      },
      builder: (context, state) {
        final isLoading = state is AppointmentLoading;
        return Scaffold(
          backgroundColor: const Color(0xFF0B1F3A),
          body: SafeArea(
            child: Column(
              children: [
                // Header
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
                      const Text(
                        'Booking Summary',
                        style: TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Appointment info card ──────────────────────────
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: const Color(0xFF152A45),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            children: [
                              _SummaryRow(
                                icon: '🩺',
                                label: 'Doctor',
                                value: 'Dr. ${doc.name}',
                              ),
                              const SizedBox(height: 12),
                              _SummaryRow(
                                icon: '🏥',
                                label: 'Clinic',
                                value: doc.clinicName,
                              ),
                              const SizedBox(height: 12),
                              _SummaryRow(
                                icon: '📅',
                                label: 'Date',
                                value: _formatDate(widget.date),
                              ),
                              const SizedBox(height: 12),
                              _SummaryRow(
                                icon: '⏰',
                                label: 'Time',
                                value:
                                    '${widget.slot.display} – ${widget.slot.endTime}',
                              ),
                              const SizedBox(height: 12),
                              const _SummaryRow(
                                icon: '💊',
                                label: 'Type',
                                value: 'In-Person Consultation',
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // ── Reason ─────────────────────────────────────────
                        const _SectionLabel('Reason for visit (optional)'),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFF152A45),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: TextField(
                            controller: _reasonCtrl,
                            maxLines: 3,
                            style: const TextStyle(
                                fontFamily: 'Sora',
                                fontSize: 14,
                                color: Colors.white),
                            decoration: const InputDecoration(
                              hintText:
                                  'Briefly describe your concern...',
                              hintStyle: TextStyle(
                                  fontFamily: 'Sora',
                                  fontSize: 13,
                                  color: Color(0xFF4A6580)),
                              border: InputBorder.none,
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // ── Symptoms ───────────────────────────────────────
                        const _SectionLabel('Symptoms (select all that apply)'),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _symptomOptions.map((s) {
                            final sel = _selectedSymptoms.contains(s);
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  sel
                                      ? _selectedSymptoms.remove(s)
                                      : _selectedSymptoms.add(s);
                                });
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  color: sel
                                      ? const Color(0xFF6C63FF)
                                          .withOpacity(0.15)
                                      : const Color(0xFF152A45),
                                  borderRadius:
                                      BorderRadius.circular(10),
                                  border: Border.all(
                                    color: sel
                                        ? const Color(0xFF6C63FF)
                                        : const Color(0xFF2D4D6E),
                                  ),
                                ),
                                child: Text(
                                  s,
                                  style: TextStyle(
                                    fontFamily: 'Sora',
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: sel
                                        ? const Color(0xFF6C63FF)
                                        : const Color(0xFF8BA3C0),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),

                        const SizedBox(height: 20),

                        // ── Payment method ─────────────────────────────────
                        const _SectionLabel('Payment Method'),
                        const SizedBox(height: 10),
                        _PaymentOption(
                          title: 'Pay at Clinic',
                          subtitle: 'Pay ₹${doc.consultationFee} directly at reception',
                          icon: '🏥',
                          selected: _paymentMethod == 'pay_at_clinic',
                          onTap: () => setState(
                              () => _paymentMethod = 'pay_at_clinic'),
                        ),
                        const SizedBox(height: 10),
                        _PaymentOption(
                          title: 'Pay Online (Advance)',
                          subtitle: 'Secure payment via Razorpay',
                          icon: '💳',
                          selected: _paymentMethod == 'advance',
                          onTap: () => setState(
                              () => _paymentMethod = 'advance'),
                        ),

                        const SizedBox(height: 20),

                        // ── Fee breakdown ──────────────────────────────────
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFF152A45),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            children: [
                              _BreakdownRow(
                                label: 'Consultation Fee',
                                value: '₹${doc.consultationFee}',
                              ),
                              const SizedBox(height: 8),
                              _BreakdownRow(
                                label: 'Platform Fee (20%)',
                                value: '₹$platformFee',
                                valueColor: const Color(0xFF8BA3C0),
                              ),
                              const SizedBox(height: 8),
                              _BreakdownRow(
                                label: 'Doctor Share (80%)',
                                value: '₹$doctorShare',
                                valueColor: const Color(0xFF8BA3C0),
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 8),
                                child: Divider(
                                    color: Color(0xFF2D4D6E), height: 1),
                              ),
                              _BreakdownRow(
                                label: 'Total',
                                value: '₹${doc.consultationFee}',
                                bold: true,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 80),
                      ],
                    ),
                  ),
                ),

                // ── Confirm Button ─────────────────────────────────────────
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                  decoration: const BoxDecoration(
                    color: Color(0xFF0B1F3A),
                    border: Border(top: BorderSide(color: Color(0xFF1E3354))),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: const Color(0xFF00C6AE),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color:
                                const Color(0xFF00C6AE).withOpacity(0.35),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: isLoading ? null : _confirm,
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
                                    'Confirm Booking',
                                    style: TextStyle(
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
              ],
            ),
          ),
        );
      },
    );
  }
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: const TextStyle(
          fontFamily: 'Sora',
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      );
}

class _SummaryRow extends StatelessWidget {
  final String icon;
  final String label;
  final String value;
  const _SummaryRow(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 10),
          Text(
            label,
            style: const TextStyle(
                fontFamily: 'Sora',
                fontSize: 12,
                color: Color(0xFF8BA3C0)),
          ),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              style: const TextStyle(
                fontFamily: 'Sora',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
              textAlign: TextAlign.right,
              maxLines: 2,
            ),
          ),
        ],
      );
}

class _PaymentOption extends StatelessWidget {
  final String title;
  final String subtitle;
  final String icon;
  final bool selected;
  final VoidCallback onTap;

  const _PaymentOption({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: selected
                ? const Color(0xFF00C6AE).withOpacity(0.08)
                : const Color(0xFF152A45),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? const Color(0xFF00C6AE)
                  : const Color(0xFF2D4D6E),
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Text(icon, style: const TextStyle(fontSize: 22)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: selected
                            ? const Color(0xFF00C6AE)
                            : Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 11,
                        color: Color(0xFF8BA3C0),
                      ),
                    ),
                  ],
                ),
              ),
              if (selected)
                const Icon(Icons.check_circle_rounded,
                    color: Color(0xFF00C6AE), size: 20),
            ],
          ),
        ),
      );
}

class _BreakdownRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final Color? valueColor;

  const _BreakdownRow({
    required this.label,
    required this.value,
    this.bold = false,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Sora',
              fontSize: bold ? 14 : 13,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
              color: bold ? Colors.white : const Color(0xFF8BA3C0),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Sora',
              fontSize: bold ? 16 : 13,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              color: bold
                  ? const Color(0xFF00C6AE)
                  : (valueColor ?? Colors.white),
            ),
          ),
        ],
      );
}