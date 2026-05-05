part of 'profile_cubit.dart';

// ══════════════════════════════════════════════════════════════════════════════
// DATA MODELS (parsed from API responses)
// ══════════════════════════════════════════════════════════════════════════════

class AddressData {
  final int id;
  final String label;
  final String addressLine1;
  final String? addressLine2;
  final String city;
  final String state;
  final String pincode;
  final String fullAddress;
  final double? lat;
  final double? lng;
  final bool isDefault;

  const AddressData({
    required this.id,
    required this.label,
    required this.addressLine1,
    this.addressLine2,
    required this.city,
    required this.state,
    required this.pincode,
    required this.fullAddress,
    this.lat,
    this.lng,
    required this.isDefault,
  });

  factory AddressData.fromJson(Map<String, dynamic> j) => AddressData(
        id: j['id'],
        label: j['label'] ?? '',
        addressLine1: j['address_line1'] ?? '',
        addressLine2: j['address_line2'],
        city: j['city'] ?? '',
        state: j['state'] ?? '',
        pincode: j['pincode'] ?? '',
        fullAddress: j['full_address'] ?? '',
        lat: (j['location']?['lat'] as num?)?.toDouble(),
        lng: (j['location']?['lng'] as num?)?.toDouble(),
        isDefault: j['is_default'] ?? false,
      );
}

class FamilyMemberData {
  final int id;
  final String name;
  final String relation;
  final int? age;
  final String? gender;
  final String? bloodGroup;
  final String? phone;
  final List<String> allergies;
  final String? medicalNotes;

  const FamilyMemberData({
    required this.id,
    required this.name,
    required this.relation,
    this.age,
    this.gender,
    this.bloodGroup,
    this.phone,
    required this.allergies,
    this.medicalNotes,
  });

  factory FamilyMemberData.fromJson(Map<String, dynamic> j) => FamilyMemberData(
        id: j['id'],
        name: j['name'] ?? '',
        relation: j['relation'] ?? '',
        age: j['age'],
        gender: j['gender'],
        bloodGroup: j['blood_group'],
        phone: j['phone'],
        allergies: List<String>.from(j['allergies'] ?? []),
        medicalNotes: j['medical_notes'],
      );
}

class InsuranceData {
  final String provider;
  final String number;

  const InsuranceData({required this.provider, required this.number});

  factory InsuranceData.fromJson(Map<String, dynamic> j) =>
      InsuranceData(provider: j['provider'] ?? '', number: j['number'] ?? '');
}

class NotificationPrefsData {
  final bool smsEnabled;
  final bool emailEnabled;
  final bool pushEnabled;
  final bool appointmentReminders;
  final bool labTestReminders;
  final bool orderUpdates;
  final bool promotional;

  const NotificationPrefsData({
    required this.smsEnabled,
    required this.emailEnabled,
    required this.pushEnabled,
    required this.appointmentReminders,
    required this.labTestReminders,
    required this.orderUpdates,
    required this.promotional,
  });

  factory NotificationPrefsData.fromJson(Map<String, dynamic> j) =>
      NotificationPrefsData(
        smsEnabled: j['sms_enabled'] ?? true,
        emailEnabled: j['email_enabled'] ?? true,
        pushEnabled: j['push_enabled'] ?? true,
        appointmentReminders: j['appointment_reminders'] ?? true,
        labTestReminders: j['lab_test_reminders'] ?? true,
        orderUpdates: j['order_updates'] ?? true,
        promotional: j['promotional'] ?? false,
      );

  NotificationPrefsData copyWith({
    bool? smsEnabled,
    bool? emailEnabled,
    bool? pushEnabled,
    bool? appointmentReminders,
    bool? labTestReminders,
    bool? orderUpdates,
    bool? promotional,
  }) =>
      NotificationPrefsData(
        smsEnabled: smsEnabled ?? this.smsEnabled,
        emailEnabled: emailEnabled ?? this.emailEnabled,
        pushEnabled: pushEnabled ?? this.pushEnabled,
        appointmentReminders: appointmentReminders ?? this.appointmentReminders,
        labTestReminders: labTestReminders ?? this.labTestReminders,
        orderUpdates: orderUpdates ?? this.orderUpdates,
        promotional: promotional ?? this.promotional,
      );
}

class ProfileData {
  final int id;
  final String phone;
  final String? name;
  final String? email;
  final int? age;
  final String? gender;
  final String? bloodGroup;
  final String? profilePhotoUrl;
  final List<AddressData> addresses;
  final InsuranceData? insurance;
  final List<String> allergies;
  final List<FamilyMemberData> familyMembers;
  final NotificationPrefsData notificationPrefs;
  final int profileCompletion;
  final bool isVerified;
  final String createdAt;
  final bool deletionScheduled;

  const ProfileData({
    required this.id,
    required this.phone,
    this.name,
    this.email,
    this.age,
    this.gender,
    this.bloodGroup,
    this.profilePhotoUrl,
    required this.addresses,
    this.insurance,
    required this.allergies,
    required this.familyMembers,
    required this.notificationPrefs,
    required this.profileCompletion,
    required this.isVerified,
    required this.createdAt,
    required this.deletionScheduled,
  });

  factory ProfileData.fromJson(Map<String, dynamic> j) => ProfileData(
        id: j['id'],
        phone: j['phone'] ?? '',
        name: j['name'],
        email: j['email'],
        age: j['age'],
        gender: j['gender'],
        bloodGroup: j['blood_group'],
        profilePhotoUrl: j['profile_photo_url'],
        addresses: (j['addresses'] as List? ?? [])
            .map((a) => AddressData.fromJson(a as Map<String, dynamic>))
            .toList(),
        insurance: j['insurance'] != null
            ? InsuranceData.fromJson(j['insurance'] as Map<String, dynamic>)
            : null,
        allergies: List<String>.from(j['allergies'] ?? []),
        familyMembers: (j['family_members'] as List? ?? [])
            .map((f) => FamilyMemberData.fromJson(f as Map<String, dynamic>))
            .toList(),
        notificationPrefs: NotificationPrefsData.fromJson(
            j['notification_preferences'] as Map<String, dynamic>? ?? {}),
        profileCompletion: j['profile_completion'] ?? 0,
        isVerified: j['is_verified'] ?? false,
        createdAt: j['created_at'] ?? '',
        deletionScheduled: j['deletion_scheduled'] ?? false,
      );

  ProfileData copyWith({
    String? name,
    String? email,
    int? age,
    String? gender,
    String? bloodGroup,
    String? profilePhotoUrl,
    List<AddressData>? addresses,
    InsuranceData? insurance,
    List<String>? allergies,
    List<FamilyMemberData>? familyMembers,
    NotificationPrefsData? notificationPrefs,
    int? profileCompletion,
  }) =>
      ProfileData(
        id: id,
        phone: phone,
        name: name ?? this.name,
        email: email ?? this.email,
        age: age ?? this.age,
        gender: gender ?? this.gender,
        bloodGroup: bloodGroup ?? this.bloodGroup,
        profilePhotoUrl: profilePhotoUrl ?? this.profilePhotoUrl,
        addresses: addresses ?? this.addresses,
        insurance: insurance ?? this.insurance,
        allergies: allergies ?? this.allergies,
        familyMembers: familyMembers ?? this.familyMembers,
        notificationPrefs: notificationPrefs ?? this.notificationPrefs,
        profileCompletion: profileCompletion ?? this.profileCompletion,
        isVerified: isVerified,
        createdAt: createdAt,
        deletionScheduled: deletionScheduled,
      );
}

// ══════════════════════════════════════════════════════════════════════════════
// BLOC STATES
// ══════════════════════════════════════════════════════════════════════════════

abstract class ProfileState {}

/// Initial — nothing loaded yet
class ProfileInitial extends ProfileState {}

/// Full-screen loading (first load)
class ProfileLoading extends ProfileState {}

/// Data ready — main loaded state
class ProfileLoaded extends ProfileState {
  final ProfileData data;
  ProfileLoaded(this.data);
}

/// Error on initial load
class ProfileError extends ProfileState {
  final String message;
  ProfileError(this.message);
}

/// Action in progress (add/delete/update) — keeps previous data visible
class ProfileActionLoading extends ProfileState {
  final ProfileData data;
  ProfileActionLoading(this.data);
}

/// Action completed successfully
class ProfileActionSuccess extends ProfileState {
  final ProfileData data;
  final String message;
  ProfileActionSuccess(this.data, this.message);
}

/// Action failed — keeps previous data visible
class ProfileActionError extends ProfileState {
  final ProfileData data;
  final String message;
  ProfileActionError(this.data, this.message);
}