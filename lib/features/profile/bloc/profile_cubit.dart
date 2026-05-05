import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/repositories/profile_repository.dart';

part 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final ProfileRepository _repo;

  ProfileCubit(this._repo) : super(ProfileInitial());

  ProfileData? _cache;

  // ── Load ────────────────────────────────────────────────────────────────────

  Future<void> loadProfile() async {
    emit(ProfileLoading());
    try {
      final data = await _repo.getProfile();
      _cache = data;
      emit(ProfileLoaded(data));
    } catch (e) {
      emit(ProfileError(_friendlyError(e)));
    }
  }

  Future<void> refreshProfile() async {
    if (_cache != null) emit(ProfileLoaded(_cache!));
    try {
      final data = await _repo.getProfile();
      _cache = data;
      emit(ProfileLoaded(data));
    } catch (e) {
      if (_cache != null) emit(ProfileActionError(_cache!, _friendlyError(e)));
    }
  }

  // ── Profile Update ──────────────────────────────────────────────────────────

  Future<void> updateProfile({
    String? name,
    int? age,
    String? gender,
    String? bloodGroup,
    String? email,
  }) async {
    if (_cache == null) return;
    emit(ProfileActionLoading(_cache!));
    try {
      await _repo.updateProfile(
        name: name,
        age: age,
        gender: gender,
        bloodGroup: bloodGroup,
        email: email,
      );
      final updated = await _repo.getProfile();
      _cache = updated;
      emit(ProfileActionSuccess(updated, 'Profile updated successfully'));
    } catch (e) {
      emit(ProfileActionError(_cache!, _friendlyError(e)));
    }
  }

  // ── Addresses ───────────────────────────────────────────────────────────────

  Future<void> addAddress({
    required String label,
    required String addressLine1,
    String? addressLine2,
    required String city,
    required String state,
    required String pincode,
    double? lat,
    double? lng,
    bool isDefault = false,
  }) async {
    if (_cache == null) return;
    emit(ProfileActionLoading(_cache!));
    try {
      await _repo.addAddress(
        label: label,
        addressLine1: addressLine1,
        addressLine2: addressLine2,
        city: city,
        state: state,
        pincode: pincode,
        lat: lat,
        lng: lng,
        isDefault: isDefault,
      );
      final updated = await _repo.getProfile();
      _cache = updated;
      emit(ProfileActionSuccess(updated, 'Address added'));
    } catch (e) {
      emit(ProfileActionError(_cache!, _friendlyError(e)));
    }
  }

  Future<void> deleteAddress(int addressId) async {
    if (_cache == null) return;
    emit(ProfileActionLoading(_cache!));
    try {
      await _repo.deleteAddress(addressId);
      final updated = await _repo.getProfile();
      _cache = updated;
      emit(ProfileActionSuccess(updated, 'Address deleted'));
    } catch (e) {
      emit(ProfileActionError(_cache!, _friendlyError(e)));
    }
  }

  Future<void> setDefaultAddress(int addressId) async {
    if (_cache == null) return;
    // Optimistic — flip locally immediately
    final optimistic = _cache!.copyWith(
      addresses: _cache!.addresses
          .map((a) => AddressData(
                id: a.id,
                label: a.label,
                addressLine1: a.addressLine1,
                addressLine2: a.addressLine2,
                city: a.city,
                state: a.state,
                pincode: a.pincode,
                fullAddress: a.fullAddress,
                lat: a.lat,
                lng: a.lng,
                isDefault: a.id == addressId,
              ))
          .toList(),
    );
    _cache = optimistic;
    emit(ProfileLoaded(optimistic));

    try {
      await _repo.setDefaultAddress(addressId);
    } catch (e) {
      // Revert on failure
      final reverted = await _repo.getProfile();
      _cache = reverted;
      emit(ProfileActionError(reverted, _friendlyError(e)));
    }
  }

  // ── Family Members ──────────────────────────────────────────────────────────

  Future<void> addFamilyMember({
    required String name,
    required String relation,
    int? age,
    String? gender,
    String? bloodGroup,
    String? phone,
    List<String>? allergies,
    String? medicalNotes,
  }) async {
    if (_cache == null) return;
    emit(ProfileActionLoading(_cache!));
    try {
      await _repo.addFamilyMember(
        name: name,
        relation: relation,
        age: age,
        gender: gender,
        bloodGroup: bloodGroup,
        phone: phone,
        allergies: allergies,
        medicalNotes: medicalNotes,
      );
      final updated = await _repo.getProfile();
      _cache = updated;
      emit(ProfileActionSuccess(updated, '$name added to family'));
    } catch (e) {
      emit(ProfileActionError(_cache!, _friendlyError(e)));
    }
  }

  Future<void> deleteFamilyMember(int memberId) async {
    if (_cache == null) return;
    emit(ProfileActionLoading(_cache!));
    try {
      await _repo.deleteFamilyMember(memberId);
      final updated = await _repo.getProfile();
      _cache = updated;
      emit(ProfileActionSuccess(updated, 'Family member removed'));
    } catch (e) {
      emit(ProfileActionError(_cache!, _friendlyError(e)));
    }
  }

  // ── Insurance ───────────────────────────────────────────────────────────────

  Future<void> updateInsurance({
    required String provider,
    required String number,
  }) async {
    if (_cache == null) return;
    emit(ProfileActionLoading(_cache!));
    try {
      await _repo.updateInsurance(provider: provider, number: number);
      final updated = await _repo.getProfile();
      _cache = updated;
      emit(ProfileActionSuccess(updated, 'Insurance updated'));
    } catch (e) {
      emit(ProfileActionError(_cache!, _friendlyError(e)));
    }
  }

  // ── Allergies ───────────────────────────────────────────────────────────────

  Future<void> updateAllergies(List<String> allergies) async {
    if (_cache == null) return;
    emit(ProfileActionLoading(_cache!));
    try {
      await _repo.updateAllergies(allergies);
      final updated = await _repo.getProfile();
      _cache = updated;
      emit(ProfileActionSuccess(updated, '${allergies.length} allergies saved'));
    } catch (e) {
      emit(ProfileActionError(_cache!, _friendlyError(e)));
    }
  }

  // ── Notification Preferences ────────────────────────────────────────────────

  Future<void> updateNotificationPrefs({
    bool? smsEnabled,
    bool? emailEnabled,
    bool? pushEnabled,
    bool? appointmentReminders,
    bool? labTestReminders,
    bool? orderUpdates,
    bool? promotional,
  }) async {
    if (_cache == null) return;

    // Optimistic update — update instantly in UI
    final optimistic = _cache!.copyWith(
      notificationPrefs: _cache!.notificationPrefs.copyWith(
        smsEnabled: smsEnabled,
        emailEnabled: emailEnabled,
        pushEnabled: pushEnabled,
        appointmentReminders: appointmentReminders,
        labTestReminders: labTestReminders,
        orderUpdates: orderUpdates,
        promotional: promotional,
      ),
    );
    _cache = optimistic;
    emit(ProfileLoaded(optimistic));

    try {
      await _repo.updateNotificationPrefs(
        smsEnabled: smsEnabled,
        emailEnabled: emailEnabled,
        pushEnabled: pushEnabled,
        appointmentReminders: appointmentReminders,
        labTestReminders: labTestReminders,
        orderUpdates: orderUpdates,
        promotional: promotional,
      );
    } catch (e) {
      emit(ProfileActionError(_cache!, 'Failed to save preference'));
    }
  }

  // ── Account Deletion ────────────────────────────────────────────────────────

  Future<void> requestAccountDeletion() async {
    if (_cache == null) return;
    emit(ProfileActionLoading(_cache!));
    try {
      await _repo.requestAccountDeletion();
      final updated = await _repo.getProfile();
      _cache = updated;
      emit(ProfileActionSuccess(updated, 'Account deletion scheduled for 30 days'));
    } catch (e) {
      emit(ProfileActionError(_cache!, _friendlyError(e)));
    }
  }

  Future<void> cancelAccountDeletion() async {
    if (_cache == null) return;
    emit(ProfileActionLoading(_cache!));
    try {
      await _repo.cancelAccountDeletion();
      final updated = await _repo.getProfile();
      _cache = updated;
      emit(ProfileActionSuccess(updated, 'Account deletion cancelled'));
    } catch (e) {
      emit(ProfileActionError(_cache!, _friendlyError(e)));
    }
  }

  // ── Helper ──────────────────────────────────────────────────────────────────

  String _friendlyError(Object e) {
    final msg = e.toString();
    if (msg.contains('SocketException') || msg.contains('Connection')) {
      return 'No internet connection';
    }
    if (msg.contains('401')) return 'Session expired. Please login again.';
    if (msg.contains('404')) return 'Resource not found';
    if (msg.contains('500')) return 'Server error. Please try again.';
    return 'Something went wrong. Please try again.';
  }
}