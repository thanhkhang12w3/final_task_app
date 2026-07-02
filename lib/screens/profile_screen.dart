import 'dart:io';
import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';
import '../theme/app_theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthService _authService = AuthService();
  final ProfileService _profileService = ProfileService();

  UserProfile? _profile;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() => _isLoading = true);
    final username = await _authService.getCurrentUser() ?? '';
    final profile = await _profileService.loadProfile(username);
    setState(() {
      _profile = profile;
      _isLoading = false;
    });
  }

  Future<void> _goToEdit() async {
    // Truyền profile hiện tại sang màn hình chỉnh sửa qua arguments
    await Navigator.of(context).pushNamed('/edit-profile', arguments: _profile);
    // Reload khi quay về để hiện thông tin vừa lưu
    _loadProfile();
  }

  Future<void> _handleLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceElevated,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Đăng xuất?',
            style: TextStyle(color: AppColors.textPrimary, fontSize: 17)),
        content: const Text(
          'Bạn có chắc muốn đăng xuất khỏi tài khoản này?',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 13.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Huỷ',
                style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Đăng xuất',
                style: TextStyle(
                    color: AppColors.error, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await _authService.logout();
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: CircularProgressIndicator(
              color: AppColors.accent, strokeWidth: 2),
        ),
      );
    }

    final profile = _profile!;
    final displayName =
        profile.displayName.isNotEmpty ? profile.displayName : profile.username;
    final initials = displayName.substring(0, 1).toUpperCase();

    return Scaffold(
      backgroundColor: AppColors.background,
      // appBar: AppBar(
      //   title: const Text('Thông tin hồ sơ'),
      // ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeroHeader(profile, initials, displayName),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Card 1: Tên + username
                  _InfoCard(items: [
                    _InfoItem(
                      icon: Icons.badge_outlined,
                      label: 'Tên hiển thị',
                      value: profile.displayName.isNotEmpty
                          ? profile.displayName
                          : null,
                    ),
                    _InfoItem(
                      icon: Icons.person_outline_rounded,
                      label: 'Tên đăng nhập',
                      value: profile.username,
                    ),
                  ]),
                  const SizedBox(height: 12),

                  // Card 2: Ngày sinh + địa chỉ
                  _InfoCard(items: [
                    _InfoItem(
                      icon: Icons.cake_outlined,
                      label: 'Ngày sinh',
                      value: profile.birthDate.isNotEmpty
                          ? profile.birthDate
                          : null,
                    ),
                    _InfoItem(
                      icon: Icons.location_on_outlined,
                      label: 'Địa chỉ',
                      value:
                          profile.address.isNotEmpty ? profile.address : null,
                    ),
                  ]),
                  const SizedBox(height: 28),

                  SizedBox(
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: _goToEdit,
                      icon: const Icon(Icons.edit_rounded, size: 18),
                      label: const Text('Chỉnh sửa thông tin'),
                    ),
                  ),
                  const SizedBox(height: 12),

                  SizedBox(
                    height: 50,
                    child: OutlinedButton.icon(
                      onPressed: _handleLogout,
                      icon: const Icon(Icons.logout_rounded,
                          size: 18, color: AppColors.error),
                      label: const Text('Đăng xuất',
                          style: TextStyle(color: AppColors.error)),
                      style: OutlinedButton.styleFrom(
                        side:
                            const BorderSide(color: AppColors.error, width: 1),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 36),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroHeader(
      UserProfile profile, String initials, String displayName) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 36, 20, 32),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border, width: 1)),
      ),
      child: Column(
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.surfaceElevated,
              border: Border.all(
                  color: AppColors.accent.withValues(alpha: 0.35), width: 2),
            ),
            child: ClipOval(
              child: profile.avatarPath != null &&
                      File(profile.avatarPath!).existsSync()
                  ? Image.file(File(profile.avatarPath!),
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _initials(initials))
                  : _initials(initials),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            displayName,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 21,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '@${profile.username}',
            style: const TextStyle(color: AppColors.textTertiary, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _initials(String letter) {
    return Container(
      color: AppColors.surfaceElevated,
      alignment: Alignment.center,
      child: Text(letter,
          style: const TextStyle(
              color: AppColors.accent,
              fontSize: 36,
              fontWeight: FontWeight.w700)),
    );
  }
}

// ─── Shared widgets ──────────────────────────────────────────────────────────

class _InfoCard extends StatelessWidget {
  final List<_InfoItem> items;
  const _InfoCard({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Column(
        children: items.indexed.map((entry) {
          final (i, item) = entry;
          return Column(children: [
            item,
            if (i < items.length - 1)
              const Divider(
                  height: 1, color: AppColors.border, indent: 52, endIndent: 0),
          ]);
        }).toList(),
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? value; // null = chưa có, hiện "Chưa cập nhật"

  const _InfoItem({
    required this.icon,
    required this.label,
    this.value,
  });

  @override
  Widget build(BuildContext context) {
    final empty = value == null || value!.isEmpty;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.accent, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                      color: AppColors.textTertiary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.4,
                    )),
                const SizedBox(height: 3),
                Text(
                  empty ? 'Chưa cập nhật' : value!,
                  style: TextStyle(
                    color:
                        empty ? AppColors.textTertiary : AppColors.textPrimary,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w500,
                    fontStyle: empty ? FontStyle.italic : FontStyle.normal,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
