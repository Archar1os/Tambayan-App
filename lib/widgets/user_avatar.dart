// lib/widgets/user_avatar.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/user_model.dart';
import '../utils/app_theme.dart';

class UserAvatar extends StatelessWidget {
  final UserModel user;
  final double radius;
  final double fontSize;
  final VoidCallback? onTap;
  final bool showEditBadge;

  const UserAvatar({
    super.key,
    required this.user,
    this.radius = 22,
    this.fontSize = 14,
    this.onTap,
    this.showEditBadge = false,
  });

  Color _hexColor(String hex) {
    try {
      return Color(int.parse(hex.replaceFirst('#', 'FF'), radix: 16));
    } catch (_) {
      return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasLocalImage = user.avatarImagePath != null &&
        user.avatarImagePath!.isNotEmpty &&
        File(user.avatarImagePath!).existsSync();

    Widget avatar;

    if (hasLocalImage) {
      avatar = CircleAvatar(
        radius: radius,
        backgroundImage: FileImage(File(user.avatarImagePath!)),
        backgroundColor: _hexColor(user.avatarColor),
      );
    } else {
      avatar = CircleAvatar(
        radius: radius,
        backgroundColor: _hexColor(user.avatarColor),
        child: Text(
          user.initials,
          style: GoogleFonts.poppins(
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      );
    }

    if (onTap == null && !showEditBadge) return avatar;

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          avatar,
          if (showEditBadge)
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                width: radius * 0.75,
                height: radius * 0.75,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
                child: Icon(
                  Icons.camera_alt,
                  size: radius * 0.4,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
