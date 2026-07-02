import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/user_profile.dart';
import '../services/profile_service.dart';
import '../theme/app_theme.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _displayNameController = TextEditingController();
  final _addressController = TextEditingController();
  final ProfileService _profileService = ProfileService();
  final ImagePicker _picker = ImagePicker();

  UserProfile? _profile;
  bool _isSaving = false;
  String? _avatarPath;
  String? _birthDate;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      // Nhận profile từ ProfileScreen qua Navigator.pushNamed arguments
      final profile =
          ModalRoute.of(context)!.settings.arguments as UserProfile?;
      if (profile != null) {
        _profile = profile;
        _displayNameController.text = profile.displayName;
        _addressController.text = profile.address;
        _birthDate = profile.birthDate.isEmpty ? null : profile.birthDate;
        _avatarPath = profile.avatarPath;
      }
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  // ── Avatar picker ──────────────────────────────────────────────────────────

  Future<void> _pickAvatar() async {
    final source = await _showSourceSheet();
    if (source == null) return;
    final XFile? file = await _picker.pickImage(
      source: source,
      imageQuality: 80,
      maxWidth: 600,
    );
    if (file != null) setState(() => _avatarPath = file.path);
  }

  Future<ImageSource?> _showSourceSheet() {
    return showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: AppColors.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(height: 18),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Chọn ảnh đại diện',
                    style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700)),
              ),
              const SizedBox(height: 12),
              _SheetOption(
                icon: Icons.photo_library_outlined,
                label: 'Chọn từ thư viện',
                onTap: () => Navigator.pop(ctx, ImageSource.gallery),
              ),
              _SheetOption(
                icon: Icons.camera_alt_outlined,
                label: 'Chụp ảnh mới',
                onTap: () => Navigator.pop(ctx, ImageSource.camera),
              ),
              if (_avatarPath != null)
                _SheetOption(
                  icon: Icons.delete_outline_rounded,
                  label: 'Xoá ảnh đại diện',
                  color: AppColors.error,
                  onTap: () {
                    setState(() => _avatarPath = null);
                    Navigator.pop(ctx);
                  },
                ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  // ── Date picker ────────────────────────────────────────────────────────────

  Future<void> _pickDate() async {
    DateTime initial = DateTime(2000, 1, 1);
    if (_birthDate != null) {
      final parts = _birthDate!.split('/');
      if (parts.length == 3) {
        initial = DateTime(
          int.parse(parts[2]),
          int.parse(parts[1]),
          int.parse(parts[0]),
        );
      }
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      locale: const Locale('vi', 'VN'),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.accent,
            onPrimary: Color(0xFF1A1A1A),
            surface: AppColors.surfaceElevated,
            onSurface: AppColors.textPrimary,
          ),
          dialogTheme:
              const DialogThemeData(backgroundColor: AppColors.surface),
        ),
        child: child!,
      ),
    );

    if (picked != null) {
      final d = picked.day.toString().padLeft(2, '0');
      final m = picked.month.toString().padLeft(2, '0');
      setState(() => _birthDate = '$d/$m/${picked.year}');
    }
  }

  // ── Save ───────────────────────────────────────────────────────────────────

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final updated = _profile!.copyWith(
      displayName: _displayNameController.text.trim(),
      birthDate: _birthDate ?? '',
      address: _addressController.text.trim(),
      avatarPath: _avatarPath,
    );

    await _profileService.saveProfile(updated);

    if (!mounted) return;
    setState(() => _isSaving = false);

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.surfaceElevated,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        content: const Row(children: [
          Icon(Icons.check_circle_outline_rounded,
              color: AppColors.success, size: 18),
          SizedBox(width: 10),
          Text('Đã lưu thông tin cá nhân',
              style: TextStyle(color: AppColors.textPrimary, fontSize: 13.5)),
        ]),
      ),
    );

    // Quay về ProfileScreen sau khi lưu thành công
    Navigator.of(context).pop();
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    if (_profile == null) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
            child: CircularProgressIndicator(
                color: AppColors.accent, strokeWidth: 2)),
      );
    }

    final displayName = _displayNameController.text.trim().isNotEmpty
        ? _displayNameController.text.trim()
        : _profile!.username;
    final initials = displayName.substring(0, 1).toUpperCase();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Chỉnh sửa hồ sơ'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Avatar picker
              _buildAvatarPicker(initials),
              const SizedBox(height: 32),

              // ── Tên hiển thị
              const _FieldLabel('TÊN HIỂN THỊ'),
              const SizedBox(height: 10),
              TextFormField(
                controller: _displayNameController,
                style: const TextStyle(color: AppColors.textPrimary),
                onChanged: (_) => setState(() {}), // cập nhật preview avatar
                decoration: const InputDecoration(
                  hintText: 'Nhập tên hiển thị',
                  prefixIcon: Icon(Icons.badge_outlined,
                      color: AppColors.textSecondary, size: 20),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return 'Tên hiển thị không được để trống';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 22),

              // ── Ngày sinh
              const _FieldLabel('NGÀY SINH'),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: _pickDate,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border, width: 1),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_outlined,
                          color: AppColors.textSecondary, size: 20),
                      const SizedBox(width: 14),
                      Text(
                        _birthDate ?? 'Chọn ngày sinh',
                        style: TextStyle(
                          color: _birthDate != null
                              ? AppColors.textPrimary
                              : AppColors.textTertiary,
                          fontSize: 15.5,
                        ),
                      ),
                      const Spacer(),
                      if (_birthDate != null)
                        GestureDetector(
                          onTap: () => setState(() => _birthDate = null),
                          child: const Icon(Icons.close_rounded,
                              color: AppColors.textTertiary, size: 18),
                        )
                      else
                        const Icon(Icons.chevron_right_rounded,
                            color: AppColors.textTertiary, size: 20),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),

              // ── Địa chỉ
              const _FieldLabel('ĐỊA CHỈ'),
              const SizedBox(height: 10),
              TextFormField(
                controller: _addressController,
                style: const TextStyle(color: AppColors.textPrimary),
                maxLines: 2,
                decoration: const InputDecoration(
                  hintText: 'Nhập địa chỉ của bạn',
                  prefixIcon: Padding(
                    padding: EdgeInsets.only(bottom: 24),
                    child: Icon(Icons.location_on_outlined,
                        color: AppColors.textSecondary, size: 20),
                  ),
                ),
              ),
              const SizedBox(height: 22),

              // ── Username (read-only)
              const _FieldLabel('TÊN ĐĂNG NHẬP'),
              const SizedBox(height: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border, width: 1),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.person_outline_rounded,
                        color: AppColors.textTertiary, size: 20),
                    const SizedBox(width: 14),
                    Text(_profile!.username,
                        style: const TextStyle(
                            color: AppColors.textTertiary, fontSize: 15)),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text('Không thể đổi',
                          style: TextStyle(
                              color: AppColors.textTertiary, fontSize: 10)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _save,
                  child: const Text('Lưu thay đổi'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatarPicker(String initials) {
    return Center(
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.surfaceElevated,
              border: Border.all(
                  color: AppColors.accent.withValues(alpha: 0.35), width: 2),
            ),
            child: ClipOval(
              child: _avatarPath != null && File(_avatarPath!).existsSync()
                  ? Image.file(File(_avatarPath!),
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _initialsWidget(initials))
                  : _initialsWidget(initials),
            ),
          ),
          GestureDetector(
            onTap: _pickAvatar,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.accent,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.background, width: 2.5),
              ),
              child: const Icon(Icons.camera_alt_rounded,
                  color: Color(0xFF1A1A1A), size: 15),
            ),
          ),
        ],
      ),
    );
  }

  Widget _initialsWidget(String letter) {
    return Container(
      color: AppColors.surfaceElevated,
      alignment: Alignment.center,
      child: Text(letter,
          style: const TextStyle(
              color: AppColors.accent,
              fontSize: 34,
              fontWeight: FontWeight.w700)),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) => Text(text,
      style: const TextStyle(
        color: AppColors.textTertiary,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
      ));
}

class _SheetOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  const _SheetOption({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.textPrimary;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 13),
          child: Row(children: [
            Icon(icon, color: c, size: 20),
            const SizedBox(width: 14),
            Text(label,
                style: TextStyle(
                    color: c, fontSize: 14.5, fontWeight: FontWeight.w500)),
          ]),
        ),
      ),
    );
  }
}
