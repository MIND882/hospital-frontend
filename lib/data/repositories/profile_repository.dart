import '../../datasources/remote/profile_remote_datasource.dart';
import '../../../features/profile/bloc/profile_cubit.dart';

class ProfileRepository {
  final ProfileRemoteDatasource _ds;

  ProfileRepository(this._ds);

  Future<ProfileData> getProfile() async {
    final json = await _ds.getProfile();
    return ProfileData.fromJson(json);
  }

  Future<void> updateProfile({
    String? name,
    int? age,
    String? gender,
    String? bloodGroup,
    String? email,
  }) =>
      _ds.updateProfile(
        name: name,
        age: age,
        gender: gender,
        bloodGroup: bloodGroup,
        email: email,
      );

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
  }) =>
      _ds.addAddress(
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

  Future<void> deleteAddress(int addressId) =>
      _ds.deleteAddress(addressId);

  Future<void> setDefaultAddress(int addressId) =>
      _ds.setDefaultAddress(addressId);

  Future<void> addFamilyMember({
    required String name,
    required String relation,
    int? age,
    String? gender,
    String? bloodGroup,
    String? phone,
    List<String>? allergies,
    String? medicalNotes,
  }) =>
      _ds.addFamilyMember(
        name: name,
        relation: relation,
        age: age,
        gender: gender,
        bloodGroup: bloodGroup,
        phone: phone,
        allergies: allergies,
        medicalNotes: medicalNotes,
      );

  Future<void> deleteFamilyMember(int memberId) =>
      _ds.deleteFamilyMember(memberId);

  Future<void> updateInsurance({
    required String provider,
    required String number,
  }) =>
      _ds.updateInsurance(provider: provider, number: number);

  Future<void> updateAllergies(List<String> allergies) =>
      _ds.updateAllergies(allergies);

  Future<void> updateNotificationPrefs({
    bool? smsEnabled,
    bool? emailEnabled,
    bool? pushEnabled,
    bool? appointmentReminders,
    bool? labTestReminders,
    bool? orderUpdates,
    bool? promotional,
  }) =>
      _ds.updateNotificationPrefs(
        smsEnabled: smsEnabled,
        emailEnabled: emailEnabled,
        pushEnabled: pushEnabled,
        appointmentReminders: appointmentReminders,
        labTestReminders: labTestReminders,
        orderUpdates: orderUpdates,
        promotional: promotional,
      );

  Future<Map<String, dynamic>> getMedicalHistory() =>
      _ds.getMedicalHistory();

  Future<Map<String, dynamic>> getActivityLog({int page = 1}) =>
      _ds.getActivityLog(page: page);

  Future<void> requestAccountDeletion() => _ds.requestAccountDeletion();

  Future<void> cancelAccountDeletion() => _ds.cancelAccountDeletion();
}