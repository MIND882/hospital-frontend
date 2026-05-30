import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/profile_cubit.dart';
import '../../../core/storage/secure_storage.dart';
import '../../../core/router/route_names.dart';
import '../../../data/datasources/remote/profile_remote_datasource.dart';
import '../../../core/network/api_client.dart';
import '../../../data/repositories/profile_repository.dart';
import 'edit_profile_screen.dart';
import 'addresses_screen.dart';
import 'family_members_screen.dart';
import 'allergies_screen.dart';
import 'insurance_screen.dart';
import 'notification_prefs_screen.dart';
import 'medical_history_screen.dart';
import 'activity_log_screen.dart';
import 'my_files_screen.dart';

// ── Entry point: provides the cubit ──────────────────────────────────────────

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProfileCubit(
        ProfileRepository(ProfileRemoteDatasource(ApiClient())),
      )..loadProfile(),
      child: const _ProfileView(),
    );
  }
}

// ── Main view ────────────────────────────────────────────────────────────────

class _ProfileView extends StatelessWidget {
  const _ProfileView();

  // Navigate to sub-screen while sharing the same cubit
  void _push(BuildContext context, Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<ProfileCubit>(),
          child: screen,
        ),
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF152A45),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Logout',
            style: TextStyle(
                fontFamily: 'Sora',
                fontWeight: FontWeight.w700,
                color: Colors.white)),
        content: const Text('Are you sure you want to logout?',
            style: TextStyle(
                fontFamily: 'Sora', color: Color(0xFF8BA3C0))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel',
                style: TextStyle(
                    fontFamily: 'Sora', color: Color(0xFF8BA3C0))),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout',
                style: TextStyle(
                    fontFamily: 'Sora',
                    color: Color(0xFFFF4757),
                    fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
    if (confirm == true && context.mounted) {
      await SecureStorage().clearAll();
      if (!context.mounted) return;
      Navigator.pushNamedAndRemoveUntil(
          context, RouteNames.phoneLogin, (r) => false);
    }
  }

  Future<void> _confirmDeleteAccount(
      BuildContext context, ProfileCubit cubit, bool alreadyScheduled) async {
    if (alreadyScheduled) {
      cubit.cancelAccountDeletion();
      return;
    }
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF152A45),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Account',
            style: TextStyle(
                fontFamily: 'Sora',
                fontWeight: FontWeight.w700,
                color: Color(0xFFFF4757))),
        content: const Text(
          'Your account will be scheduled for deletion in 30 days. You can cancel this within 30 days.',
          style: TextStyle(
              fontFamily: 'Sora',
              color: Color(0xFF8BA3C0),
              height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel',
                style: TextStyle(
                    fontFamily: 'Sora', color: Color(0xFF8BA3C0))),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete',
                style: TextStyle(
                    fontFamily: 'Sora',
                    color: Color(0xFFFF4757),
                    fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
    if (confirm == true) cubit.requestAccountDeletion();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFF0B1F3A),
        body: BlocConsumer<ProfileCubit, ProfileState>(
          listener: (context, state) {
            if (state is ProfileActionSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(state.message,
                    style: const TextStyle(fontFamily: 'Sora')),
                backgroundColor: const Color(0xFF00C6AE),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                margin: const EdgeInsets.all(16),
              ));
            }
            if (state is ProfileActionError) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(state.message,
                    style: const TextStyle(fontFamily: 'Sora')),
                backgroundColor: const Color(0xFFFF4757),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                margin: const EdgeInsets.all(16),
              ));
            }
          },
          builder: (context, state) {
            // ── Loading ──────────────────────────────────────────────────
            if (state is ProfileLoading) {
              return const Center(
                child: CircularProgressIndicator(color: Color(0xFF00C6AE)),
              );
            }

            // ── Error ────────────────────────────────────────────────────
            if (state is ProfileError) {
              return _ErrorView(
                message: state.message,
                onRetry: () => context.read<ProfileCubit>().loadProfile(),
              );
            }

            // ── Extract data from whichever loaded state we're in ────────
            final data = switch (state) {
              ProfileLoaded s => s.data,
              ProfileActionLoading s => s.data,
              ProfileActionSuccess s => s.data,
              ProfileActionError s => s.data,
              _ => null,
            };

            if (data == null) return const SizedBox.shrink();

            final isActing = state is ProfileActionLoading;
            final cubit = context.read<ProfileCubit>();

            return RefreshIndicator(
              onRefresh: () => cubit.refreshProfile(),
              color: const Color(0xFF00C6AE),
              backgroundColor: const Color(0xFF152A45),
              child: CustomScrollView(
                slivers: [
                  // ── Header ──────────────────────────────────────────────
                  SliverToBoxAdapter(
                    child: _ProfileHeader(data: data, isActing: isActing),
                  ),

                  // ── Completion bar ───────────────────────────────────────
                  SliverToBoxAdapter(
                    child: _CompletionBar(percent: data.profileCompletion),
                  ),

                  // ── Deletion warning ─────────────────────────────────────
                  if (data.deletionScheduled)
                    SliverToBoxAdapter(
                      child: _DeletionBanner(
                        onCancel: () =>
                            cubit.cancelAccountDeletion(),
                      ),
                    ),

                  // ── Menu sections ────────────────────────────────────────
                  const SliverToBoxAdapter(
                    child: _SectionLabel('Personal'),
                  ),
                  SliverToBoxAdapter(
                    child: _MenuCard(
                      children: [
                        _MenuItem(
                          icon: Icons.person_outline_rounded,
                          color: const Color(0xFF00C6AE),
                          title: 'Edit Profile',
                          subtitle: _subtitle(data.name, 'Not set'),
                          onTap: () =>
                              _push(context, const EditProfileScreen()),
                        ),
                        _MenuItem(
                          icon: Icons.location_on_outlined,
                          color: const Color(0xFF6C63FF),
                          title: 'Addresses',
                          subtitle:
                              '${data.addresses.length} saved',
                          onTap: () =>
                              _push(context, const AddressesScreen()),
                        ),
                        _MenuItem(
                          icon: Icons.people_outline_rounded,
                          color: const Color(0xFFFFAA00),
                          title: 'Family Members',
                          subtitle:
                              '${data.familyMembers.length} added',
                          onTap: () =>
                              _push(context, const FamilyMembersScreen()),
                          showDivider: false,
                        ),
                      ],
                    ),
                  ),

                  const SliverToBoxAdapter(
                    child: _SectionLabel('Health'),
                  ),
                  SliverToBoxAdapter(
                    child: _MenuCard(
                      children: [
                        _MenuItem(
                          icon: Icons.medical_services_outlined,
                          color: const Color(0xFFFF6B6B),
                          title: 'Medical History',
                          subtitle: 'Past appointments & tests',
                          onTap: () =>
                              _push(context, const MedicalHistoryScreen()),
                        ),
                        _MenuItem(
                          icon: Icons.warning_amber_rounded,
                          color: const Color(0xFFFF6B6B),
                          title: 'Allergies',
                          subtitle: data.allergies.isEmpty
                              ? 'None added'
                              : data.allergies.take(2).join(', ') +
                                  (data.allergies.length > 2 ? '...' : ''),
                          onTap: () =>
                              _push(context, const AllergiesScreen()),
                        ),
                        _MenuItem(
                          icon: Icons.health_and_safety_outlined,
                          color: const Color(0xFF00C6AE),
                          title: 'Insurance',
                          subtitle: data.insurance?.provider ?? 'Not added',
                          onTap: () =>
                              _push(context, const InsuranceScreen()),
                        ),
                        _MenuItem(
                          icon: Icons.folder_outlined,
                          color: const Color(0xFF6C63FF),
                          title: 'My Files',
                          subtitle: 'Reports & prescriptions',
                          onTap: () =>
                              _push(context, const MyFilesScreen()),
                          showDivider: false,
                        ),
                      ],
                    ),
                  ),

                  const SliverToBoxAdapter(
                    child: _SectionLabel('Settings'),
                  ),
                  SliverToBoxAdapter(
                    child: _MenuCard(
                      children: [
                        _MenuItem(
                          icon: Icons.notifications_outlined,
                          color: const Color(0xFFFFAA00),
                          title: 'Notification Preferences',
                          subtitle: 'Manage what you receive',
                          onTap: () => _push(
                              context, const NotificationPrefsScreen()),
                        ),
                        _MenuItem(
                          icon: Icons.history_rounded,
                          color: const Color(0xFF8BA3C0),
                          title: 'Activity Log',
                          subtitle: 'Account activity history',
                          onTap: () =>
                              _push(context, const ActivityLogScreen()),
                          showDivider: false,
                        ),
                      ],
                    ),
                  ),

                  const SliverToBoxAdapter(
                    child: _SectionLabel('Account'),
                  ),
                  SliverToBoxAdapter(
                    child: _MenuCard(
                      children: [
                        _MenuItem(
                          icon: Icons.logout_rounded,
                          color: const Color(0xFFFF4757),
                          title: 'Logout',
                          subtitle: 'Sign out of your account',
                          showArrow: false,
                          onTap: () => _logout(context),
                        ),
                        _MenuItem(
                          icon: data.deletionScheduled
                              ? Icons.restore_rounded
                              : Icons.delete_outline_rounded,
                          color: const Color(0xFFFF4757),
                          title: data.deletionScheduled
                              ? 'Cancel Account Deletion'
                              : 'Delete Account',
                          subtitle: data.deletionScheduled
                              ? 'Deletion is scheduled — tap to cancel'
                              : '30-day grace period applies',
                          showArrow: false,
                          showDivider: false,
                          onTap: () => _confirmDeleteAccount(
                              context, cubit, data.deletionScheduled),
                        ),
                      ],
                    ),
                  ),

                  const SliverToBoxAdapter(child: SizedBox(height: 100)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  String _subtitle(String? value, String fallback) =>
      (value?.isNotEmpty ?? false) ? value! : fallback;
}

// ── Profile Header ────────────────────────────────────────────────────────────

class _ProfileHeader extends StatelessWidget {
  final ProfileData data;
  final bool isActing;

  const _ProfileHeader({required this.data, required this.isActing});

  @override
  Widget build(BuildContext context) {
    final initials = (data.name?.isNotEmpty ?? false)
        ? data.name!.trim().split(' ').map((w) => w[0]).take(2).join().toUpperCase()
        : data.phone.substring(data.phone.length - 2);

    return Container(
      padding: EdgeInsets.fromLTRB(
          20, MediaQuery.of(context).padding.top + 20, 20, 28),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0F2A45), Color(0xFF0B1F3A)],
        ),
      ),
      child: Column(
        children: [
          // Avatar + completion ring
          Stack(
            alignment: Alignment.center,
            children: [
              // Ring
              SizedBox(
                width: 96,
                height: 96,
                child: CustomPaint(
                  painter: _RingPainter(percent: data.profileCompletion / 100),
                ),
              ),
              // Avatar
               Container(
                width: 80,
                height: 80,
                decoration: const BoxDecoration(
                  gradient:  LinearGradient(
                    colors: [Color(0xFF00C6AE), Color(0xFF0097A7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    initials,
                    style: const TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              // Action spinner overlay
              if (isActing)
               Container(
                  width: 80,
                  height: 80,
                  decoration: const BoxDecoration(
                    color: Colors.black38,
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          // Name
          Text(
            data.name ?? 'Complete your profile',
            style: const TextStyle(
              fontFamily: 'Sora',
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 4),
          // Phone + verified badge
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                data.phone,
                style: const TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 14,
                  color: Color(0xFF8BA3C0),
                ),
              ),
              if (data.isVerified) ...[
                const SizedBox(width: 6),
                const Icon(Icons.verified_rounded,
                    color: Color(0xFF00C6AE), size: 16),
              ],
            ],
          ),
          if (data.gender != null || data.bloodGroup != null) ...[
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (data.gender != null)
                  _Chip(data.gender!),
                if (data.gender != null && data.bloodGroup != null)
                  const SizedBox(width: 8),
                if (data.bloodGroup != null)
                  _Chip(data.bloodGroup!, color: const Color(0xFFFF6B6B)),
                if (data.age != null) ...[
                  const SizedBox(width: 8),
                  _Chip('${data.age} yrs'),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color color;

  const _Chip(this.label,
      {this.color = const Color(0xFF00C6AE)});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Sora',
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      );
}

// ── Completion Bar ────────────────────────────────────────────────────────────

class _CompletionBar extends StatelessWidget {
  final int percent;
  const _CompletionBar({required this.percent});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF152A45),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF00C6AE).withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Profile Completion',
                style: TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              Text(
                '$percent%',
                style: const TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF00C6AE),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percent / 100,
              backgroundColor: const Color(0xFF0B1F3A),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(Color(0xFF00C6AE)),
              minHeight: 6,
            ),
          ),
          if (percent < 100) ...[
            const SizedBox(height: 8),
            Text(
              percent < 50
                  ? 'Add your details to get better recommendations'
                  : 'Almost there! Complete your profile for full access',
              style: const TextStyle(
                fontFamily: 'Sora',
                fontSize: 11,
                color: Color(0xFF8BA3C0),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ── Deletion Banner ───────────────────────────────────────────────────────────

class _DeletionBanner extends StatelessWidget {
  final VoidCallback onCancel;
  const _DeletionBanner({required this.onCancel});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.fromLTRB(20, 4, 20, 4),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFF4757).withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFFF4757).withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            const Icon(Icons.warning_rounded,
                color: Color(0xFFFF4757), size: 20),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Account deletion is scheduled. It will be deleted in 30 days.',
                style: TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 12,
                  color: Color(0xFFFF4757),
                  height: 1.4,
                ),
              ),
            ),
            TextButton(
              onPressed: onCancel,
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              child: const Text(
                'Undo',
                style: TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF00C6AE),
                ),
              ),
            ),
          ],
        ),
      );
}

// ── Section Label ─────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel(this.label);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
        child: Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontFamily: 'Sora',
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: Color(0xFF4A6580),
            letterSpacing: 1.2,
          ),
        ),
      );
}

// ── Menu Card ─────────────────────────────────────────────────────────────────

class _MenuCard extends StatelessWidget {
  final List<Widget> children;
  const _MenuCard({required this.children});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: const Color(0xFF152A45),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(children: children),
      );
}

// ── Menu Item ─────────────────────────────────────────────────────────────────

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool showArrow;
  final bool showDivider;

  const _MenuItem({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.showArrow = true,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 12,
                          color: Color(0xFF8BA3C0),
                        ),
                      ),
                    ],
                  ),
                ),
                if (showArrow)
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: Color(0xFF4A6580),
                    size: 14,
                  ),
              ],
            ),
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            color: const Color(0xFF0B1F3A).withValues(alpha: 0.5),
            indent: 70,
          ),
      ],
    );
  }
}

// ── Completion Ring Painter ───────────────────────────────────────────────────

class _RingPainter extends CustomPainter {
  final double percent;
  const _RingPainter({required this.percent});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;
    const strokeWidth = 4.0;

    // Track
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = const Color(0xFF1E3354)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );

    // Progress arc
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * percent,
      false,
      Paint()
        ..color = const Color(0xFF00C6AE)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.percent != percent;
}

// ── Error View ────────────────────────────────────────────────────────────────

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('😕', style: TextStyle(fontSize: 56)),
              const SizedBox(height: 20),
              const Text(
                'Something went wrong',
                style: TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 13,
                  color: Color(0xFF8BA3C0),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 28),
              GestureDetector(
                onTap: onRetry,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 32, vertical: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00C6AE),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Text(
                    'Try Again',
                    style: TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}
