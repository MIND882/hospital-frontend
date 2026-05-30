import '../../../core/network/api_client.dart';
import '../../../core/constants/api_endpoints.dart';

// ── Endpoint constants (add these to your api_endpoints.dart) ─────────────────
// static const String profileMe              = '/api/profile/me';
// static const String profileUpdate          = '/api/profile/update';
// static const String profileAddresses       = '/api/profile/addresses';
// static const String profileFamilyMembers   = '/api/profile/family-members';
// static const String profileInsurance       = '/api/profile/insurance';
// static const String profileAllergies       = '/api/profile/allergies';
// static const String profileNotifPrefs      = '/api/profile/notification-preferences';
// static const String profileMedicalHistory  = '/api/profile/medical-history';
// static const String profileActivityLog     = '/api/profile/activity-log';
// static const String profileRequestDeletion = '/api/profile/request-account-deletion';
// static const String profileCancelDeletion  = '/api/profile/cancel-account-deletion';

class ProfileRemoteDatasource {
  final ApiClient _client;

  ProfileRemoteDatasource(this._client);

  // ── GET /api/profile/me ─────────────────────────────────────────────────────
  Future<Map<String, dynamic>> getProfile() async {
    final response = await _client.get(ApiEndpoints.profile);
    return response.data as Map<String, dynamic>;
  }

  // ── PUT /api/profile/update ─────────────────────────────────────────────────
  Future<void> updateProfile({
    String? name,
    int? age,
    String? gender,
    String? bloodGroup,
    String? email,
  }) async {
    final body = <String, dynamic>{};
    if (name != null) body['name'] = name;
    if (age != null) body['age'] = age;
    if (gender != null) body['gender'] = gender;
    if (bloodGroup != null) body['blood_group'] = bloodGroup;
    if (email != null) body['email'] = email;
    await _client.put(ApiEndpoints.updateProfile, body: body);
  }

  // ── POST /api/profile/addresses ─────────────────────────────────────────────
  Future<Map<String, dynamic>> addAddress({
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
    final response = await _client.post(ApiEndpoints.addAddress, body: {
      'label': label,
      'address_line1': addressLine1,
      if (addressLine2 != null) 'address_line2': addressLine2,
      'city': city,
      'state': state,
      'pincode': pincode,
      if (lat != null) 'location_lat': lat,
      if (lng != null) 'location_lng': lng,
      'is_default': isDefault,
    });
    return response.data as Map<String, dynamic>;
  }

  // ── DELETE /api/profile/addresses/{id} ──────────────────────────────────────
  Future<void> deleteAddress(int addressId) async {
    await _client.delete('${ApiEndpoints.addAddress}/$addressId');
  }

  // ── PUT /api/profile/addresses/{id}/set-default ─────────────────────────────
  Future<void> setDefaultAddress(int addressId) async {
    await _client.put('${ApiEndpoints.addAddress}/$addressId/set-default');
  }

  // ── POST /api/profile/family-members ────────────────────────────────────────
  Future<Map<String, dynamic>> addFamilyMember({
    required String name,
    required String relation,
    int? age,
    String? gender,
    String? bloodGroup,
    String? phone,
    List<String>? allergies,
    String? medicalNotes,
  }) async {
    final response =
        await _client.post(ApiEndpoints.familyMembers, body: {
      'name': name,
      'relation': relation,
      if (age != null) 'age': age,
      if (gender != null) 'gender': gender,
      if (bloodGroup != null) 'blood_group': bloodGroup,
      if (phone != null) 'phone': phone,
      'allergies': allergies ?? [],
      if (medicalNotes != null) 'medical_notes': medicalNotes,
    });
    return response.data as Map<String, dynamic>;
  }

  // ── DELETE /api/profile/family-members/{id} ──────────────────────────────────
  Future<void> deleteFamilyMember(int memberId) async {
    await _client.delete('${ApiEndpoints.familyMembers}/$memberId');
  }

  // ── PUT /api/profile/insurance ──────────────────────────────────────────────
  Future<void> updateInsurance({
    required String provider,
    required String number,
  }) async {
    await _client.put(ApiEndpoints.insurance, body: {
      'insurance_provider': provider,
      'insurance_number': number,
    });
  }

  // ── POST /api/profile/allergies ─────────────────────────────────────────────
  Future<void> updateAllergies(List<String> allergies) async {
    await _client.post(ApiEndpoints.allergies, body: {
      'allergies': allergies,
    });
  }

  // ── PUT /api/profile/notification-preferences ────────────────────────────────
  Future<void> updateNotificationPrefs({
    bool? smsEnabled,
    bool? emailEnabled,
    bool? pushEnabled,
    bool? appointmentReminders,
    bool? labTestReminders,
    bool? orderUpdates,
    bool? promotional,
  }) async {
    final body = <String, dynamic>{};
    if (smsEnabled != null) body['sms_enabled'] = smsEnabled;
    if (emailEnabled != null) body['email_enabled'] = emailEnabled;
    if (pushEnabled != null) body['push_enabled'] = pushEnabled;
    if (appointmentReminders != null) {
      body['appointment_reminders'] = appointmentReminders;
    }
    if (labTestReminders != null) body['lab_test_reminders'] = labTestReminders;
    if (orderUpdates != null) body['order_updates'] = orderUpdates;
    if (promotional != null) body['promotional'] = promotional;
    await _client.put(ApiEndpoints.notificationPrefs, body: body);
  }

  // ── GET /api/profile/medical-history ────────────────────────────────────────
  Future<Map<String, dynamic>> getMedicalHistory() async {
    final response = await _client.get(ApiEndpoints.medicalHistory);
    return response.data as Map<String, dynamic>;
  }

  // ── GET /api/profile/activity-log ───────────────────────────────────────────
  Future<Map<String, dynamic>> getActivityLog({
    int page = 1,
    int limit = 20,
  }) async {
    final response = await _client.get(
      ApiEndpoints.activityLog,
      queryParams: {'page': '$page', 'limit': '$limit'},
    );
    return response.data as Map<String, dynamic>;
  }

  // ── POST /api/profile/request-account-deletion ───────────────────────────────
  Future<Map<String, dynamic>> requestAccountDeletion() async {
    final response =
        await _client.post(ApiEndpoints.requestAccountDeletion);
    return response.data as Map<String, dynamic>;
  }

  // ── POST /api/profile/cancel-account-deletion ────────────────────────────────
  Future<void> cancelAccountDeletion() async {
    await _client.post(ApiEndpoints.cancelAccountDeletion);
  }
}
