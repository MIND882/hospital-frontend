import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/repositories/appointment_repository.dart';

import 'appointment_state.dart';

class AppointmentCubit extends Cubit<AppointmentState> {
  final AppointmentRepository _repo;

  AppointmentCubit({required AppointmentRepository repo})
      : _repo = repo,
        super(AppointmentInitial());

  // ─── Search Doctors ──────────────────────────────────────────────────────

  Future<void> searchDoctors(SearchFilter filter, {int page = 1}) async {
    emit(AppointmentLoading());
    try {
      final result = await _repo.searchDoctors(filter, page: page);
      result.fold(
        (error) => emit(AppointmentError(error)),
        (data) {
          final doctors = (data['doctors'] as List? ?? [])
              .map((e) => DoctorResult.fromJson(e))
              .toList();
          final total = data['total'] ?? 0;
          emit(DoctorsLoaded(
            doctors: doctors,
            total: total,
            page: page,
            hasMore: doctors.length == (data['limit'] ?? 20) && doctors.length < total,
          ));
        },
      );
    } catch (e) {
      emit(AppointmentError('Search failed. Please try again.'));
    }
  }

  // ─── Get Doctor Slots ────────────────────────────────────────────────────

  Future<void> getDoctorSlots({
    required int doctorId,
    required DateTime date,
    String? timePreference,
  }) async {
    emit(AppointmentLoading());
    try {
      final result = await _repo.getDoctorSlots(
        doctorId: doctorId,
        date: date,
        timePreference: timePreference,
      );
      result.fold(
        (error) => emit(AppointmentError(error)),
        (data) {
          final slots = (data['slots'] as List? ?? [])
              .map((e) => SlotModel.fromJson(e))
              .toList();
          emit(SlotsLoaded(
            doctorId: doctorId,
            doctorName: data['doctor_name'] ?? '',
            date: data['date'] ?? '',
            slots: slots,
          ));
        },
      );
    } catch (e) {
      emit(AppointmentError('Failed to load slots. Please try again.'));
    }
  }

  // ─── Book Appointment ────────────────────────────────────────────────────

  Future<void> bookAppointment({
    required int doctorId,
    required int slotId,
    required DateTime date,
    required String paymentMethod, // 'advance' | 'pay_at_clinic'
    String? reason,
    List<String> symptoms = const [],
    String consultationType = 'in-person',
    bool isEmergency = false,
  }) async {
    emit(AppointmentLoading());
    try {
      final result = await _repo.bookAppointment(
        doctorId: doctorId,
        slotId: slotId,
        date: date,
        paymentMethod: paymentMethod,
        reason: reason,
        symptoms: symptoms,
        consultationType: consultationType,
        isEmergency: isEmergency,
      );
      result.fold(
        (error) => emit(AppointmentError(error)),
        (data) {
          final booking = BookingResult.fromJson(data);
          if (booking.paymentRequired) {
            emit(PaymentRequired(booking));
          } else {
            emit(BookingSuccess(booking));
          }
        },
      );
    } catch (e) {
      emit(AppointmentError('Booking failed. Please try again.'));
    }
  }

  // ─── My Appointments ─────────────────────────────────────────────────────

  Future<void> loadMyAppointments({
    required int userId,
    String? status,
    bool upcomingOnly = false,
  }) async {
    emit(AppointmentLoading());
    try {
      final result = await _repo.getUserAppointments(
        userId: userId,
        status: status,
        upcomingOnly: upcomingOnly,
      );
      result.fold(
        (error) => emit(AppointmentError(error)),
        (data) {
          final appointments = (data['appointments'] as List? ?? [])
              .map((e) => AppointmentModel.fromJson(e))
              .toList();
          emit(MyAppointmentsLoaded(
            appointments: appointments,
            total: data['total'] ?? 0,
          ));
        },
      );
    } catch (e) {
      emit(AppointmentError('Failed to load appointments.'));
    }
  }

  // ─── Appointment Detail ───────────────────────────────────────────────────

  Future<void> loadAppointmentDetail(String appointmentId) async {
    emit(AppointmentLoading());
    try {
      final result = await _repo.getAppointmentDetail(appointmentId);
      result.fold(
        (error) => emit(AppointmentError(error)),
        (data) => emit(AppointmentDetailLoaded(AppointmentDetail.fromJson(data))),
      );
    } catch (e) {
      emit(AppointmentError('Failed to load appointment details.'));
    }
  }

  // ─── Cancel Appointment ───────────────────────────────────────────────────

  Future<void> cancelAppointment(String appointmentId, {String? reason}) async {
    emit(AppointmentLoading());
    try {
      final result = await _repo.cancelAppointment(appointmentId, reason: reason);
      result.fold(
        (error) => emit(AppointmentError(error)),
        (_) => emit(AppointmentCancelled(appointmentId)),
      );
    } catch (e) {
      emit(AppointmentError('Cancellation failed. Please try again.'));
    }
  }

  // ─── Reschedule Appointment ───────────────────────────────────────────────

  Future<void> rescheduleAppointment({
    required String appointmentId,
    required int newSlotId,
    required DateTime newDate,
  }) async {
    emit(AppointmentLoading());
    try {
      final result = await _repo.rescheduleAppointment(
        appointmentId: appointmentId,
        newSlotId: newSlotId,
        newDate: newDate,
      );
      result.fold(
        (error) => emit(AppointmentError(error)),
        (data) => emit(AppointmentRescheduled(
          appointmentId: appointmentId,
          newDate: data['new_date'] ?? '',
          newTime: data['new_time'] ?? '',
        )),
      );
    } catch (e) {
      emit(AppointmentError('Rescheduling failed. Please try again.'));
    }
  }

  // ─── Stats ────────────────────────────────────────────────────────────────

  Future<void> loadStats() async {
    try {
      final result = await _repo.getStats();
      result.fold(
        (_) {},
        (data) => emit(AppointmentStatsLoaded(AppointmentStats.fromJson(data))),
      );
    } catch (_) {}
  }
}