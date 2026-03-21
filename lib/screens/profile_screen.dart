// lib/screens/profile_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_service.dart';
import '../utils/app_theme.dart';
import '../widgets/user_avatar.dart';
import 'auth/sign_in_screen.dart';
import 'auth/sign_up_screen.dart';
import 'auth/link_account_screen.dart';
import 'home_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _auth = AuthService();

  Color _hexColor(String hex) {
    try {
      return Color(int.parse(hex.replaceFirst('#', 'FF'), radix: 16));
    } catch (_) {
      return AppColors.primary;
    }
  }

  Future<void> _pickProfilePhoto() async {
    final picker = ImagePicker();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 14),
              Text('Change Profile Photo',
                  style: GoogleFonts.poppins(
                      fontSize: 15, fontWeight: FontWeight.w600)),
              const SizedBox(height: 14),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined,
                    color: AppColors.primary),
                title: Text('Choose from Gallery',
                    style: GoogleFonts.poppins()),
                onTap: () async {
                  Navigator.pop(context);
                  final img = await picker.pickImage(
                      source: ImageSource.gallery, imageQuality: 85);
                  if (img != null) {
                    await _auth.updateProfile(avatarImagePath: img.path);
                    if (mounted) setState(() {});
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined,
                    color: AppColors.success),
                title: Text('Take a Photo', style: GoogleFonts.poppins()),
                onTap: () async {
                  Navigator.pop(context);
                  final img = await picker.pickImage(
                      source: ImageSource.camera, imageQuality: 85);
                  if (img != null) {
                    await _auth.updateProfile(avatarImagePath: img.path);
                    if (mounted) setState(() {});
                  }
                },
              ),
              if (_auth.currentUser?.avatarImagePath != null)
                ListTile(
                  leading: const Icon(Icons.delete_outline,
                      color: AppColors.error),
                  title: Text('Remove Photo',
                      style: GoogleFonts.poppins(color: AppColors.error)),
                  onTap: () async {
                    Navigator.pop(context);
                    await _auth.updateProfile(clearAvatarImage: true);
                    if (mounted) setState(() {});
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _signOut() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Sign Out',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        content: Text('Are you sure you want to sign out?',
            style: GoogleFonts.poppins(fontSize: 14)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Sign Out')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await _auth.signOut();
    await _auth.createGuestSession();
    if (mounted) {
      Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
          (_) => false);
    }
  }

  void _editName() {
    final ctrl =
        TextEditingController(text: _auth.currentUser?.displayName ?? '');
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Edit Display Name',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration:
              const InputDecoration(hintText: 'Enter your name'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (ctrl.text.trim().isNotEmpty) {
                await _auth.updateProfile(
                    displayName: ctrl.text.trim());
                if (mounted) {
                  Navigator.pop(context);
                  setState(() {});
                }
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;
    final isGuest = user?.isGuest ?? true;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // Blue header
          SliverAppBar(
            pinned: true,
            backgroundColor: AppColors.primary,
            expandedHeight: 80,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF1D4ED8), Color(0xFF2563EB)],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Profile',
                            style: GoogleFonts.poppins(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: Colors.white)),
                        Text('Manage your account',
                            style: GoogleFonts.poppins(
                                fontSize: 12, color: Colors.white70)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(children: [
                // Avatar card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(children: [
                    CircleAvatar(
                      radius: 34,
                      backgroundColor: user != null
                          ? _hexColor(user.avatarColor)
                          : AppColors.primary,
                      child: Text(
                        user?.initials ?? 'G',
                        style: GoogleFonts.poppins(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(user?.displayName ?? 'Guest',
                                style: GoogleFonts.poppins(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary)),
                            if (user?.email != null) ...[
                              const SizedBox(height: 2),
                              Text(user!.email!,
                                  style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      color: AppColors.textSecondary)),
                            ],
                            const SizedBox(height: 6),
                            _StatusBadge(isGuest: isGuest),
                          ]),
                    ),
                    IconButton(
                      onPressed: _editName,
                      icon: const Icon(Icons.edit_outlined,
                          color: AppColors.textSecondary, size: 20),
                    ),
                  ]),
                ),

                const SizedBox(height: 16),

                // Guest upgrade CTA
                if (isGuest) ...[
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [Color(0xFF1D4ED8), Color(0xFF3B82F6)]),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Save your data!',
                              style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white)),
                          const SizedBox(height: 4),
                          Text(
                            'Create a free account to keep your bookmarks safe and sync across devices.',
                            style: GoogleFonts.poppins(
                                fontSize: 12.5, color: Colors.white70),
                          ),
                          const SizedBox(height: 14),
                          Row(children: [
                            Expanded(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: AppColors.primary,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 11)),
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => LinkAccountScreen(
                                          onLinked: () =>
                                              setState(() {}))),
                                ),
                                child: const Text('Sign Up',
                                    style: TextStyle(fontSize: 13)),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.white,
                                    side: const BorderSide(
                                        color: Colors.white54),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 11)),
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => SignInScreen(
                                          onSignedIn: () =>
                                              setState(() {}))),
                                ),
                                child: const Text('Sign In',
                                    style: TextStyle(fontSize: 13)),
                              ),
                            ),
                          ]),
                        ]),
                  ),
                  const SizedBox(height: 16),
                ],

                // Settings tiles
                _Tile(
                  icon: Icons.edit_outlined,
                  title: 'Edit Display Name',
                  subtitle: 'Change how others see you',
                  onTap: _editName,
                ),
                const SizedBox(height: 10),
                _Tile(
                  icon: Icons.info_outline,
                  title: 'About Tambayan',
                  subtitle: 'Version 1.0.0 — Holy Angel University',
                  onTap: () => showAboutDialog(
                    context: context,
                    applicationName: 'Tambayan',
                    applicationVersion: '1.0.0',
                    applicationLegalese:
                        'Made with ❤️ by HAU students for HAU students.',
                  ),
                ),
                if (!isGuest) ...[
                  const SizedBox(height: 10),
                  _Tile(
                    icon: Icons.logout,
                    title: 'Sign Out',
                    subtitle: 'You can always come back',
                    iconColor: AppColors.error,
                    onTap: _signOut,
                  ),
                ],
                const SizedBox(height: 24),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final bool isGuest;
  const _StatusBadge({required this.isGuest});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: (isGuest ? AppColors.warning : AppColors.success)
            .withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: (isGuest ? AppColors.warning : AppColors.success)
              .withOpacity(0.3),
        ),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(
          isGuest ? Icons.person_outline : Icons.verified_user_outlined,
          size: 12,
          color: isGuest ? AppColors.warning : AppColors.success,
        ),
        const SizedBox(width: 4),
        Text(isGuest ? 'Guest Account' : 'Registered',
            style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isGuest ? AppColors.warning : AppColors.success)),
      ]),
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color? iconColor;
  const _Tile(
      {required this.icon,
      required this.title,
      required this.subtitle,
      required this.onTap,
      this.iconColor});

  @override
  Widget build(BuildContext context) {
    final c = iconColor ?? AppColors.primary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
                color: c.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: c, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title,
                  style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: iconColor ?? AppColors.textPrimary)),
              Text(subtitle,
                  style: GoogleFonts.poppins(
                      fontSize: 11.5, color: AppColors.textSecondary)),
            ]),
          ),
          const Icon(Icons.chevron_right, color: AppColors.textHint, size: 20),
        ]),
      ),
    );
  }
}
