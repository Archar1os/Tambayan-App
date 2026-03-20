// lib/widgets/spot_card.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/spot_model.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../utils/app_theme.dart';

class SpotCard extends StatefulWidget {
  final SpotModel spot;
  final VoidCallback onTap;
  const SpotCard({super.key, required this.spot, required this.onTap});

  @override
  State<SpotCard> createState() => _SpotCardState();
}

class _SpotCardState extends State<SpotCard> {
  final _auth = AuthService();
  final _db = DatabaseService();
  bool _bookmarked = false;

  @override
  void initState() {
    super.initState();
    _checkBookmark();
  }

  Future<void> _checkBookmark() async {
    final uid = _auth.currentUser?.id;
    if (uid == null) return;
    final val = await _db.isBookmarked(uid, widget.spot.id);
    if (mounted) setState(() => _bookmarked = val);
  }

  Future<void> _toggle() async {
    final uid = _auth.currentUser?.id;
    if (uid == null) return;
    await _db.toggleBookmark(uid, widget.spot.id);
    if (mounted) setState(() => _bookmarked = !_bookmarked);
  }

  @override
  Widget build(BuildContext context) {
    final spot = widget.spot;

    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // ── Left thumbnail ─────────────────────────────────────────────
            ClipRRect(
              borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(14)),
              child: SizedBox(
                width: 100,
                height: 100,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      spot.thumbnail,
                      fit: BoxFit.cover,
                      loadingBuilder: (_, child, progress) {
                        if (progress == null) return child;
                        return Container(
                          color: AppColors.shimmerBase,
                          child: const Center(
                            child: SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.primary),
                            ),
                          ),
                        );
                      },
                      errorBuilder: (_, __, ___) => Container(
                        color: AppColors.surfaceAlt,
                        child: const Center(
                          child: Text('☕',
                              style: TextStyle(fontSize: 32)),
                        ),
                      ),
                    ),
                    // Bookmark overlay on thumbnail
                    Positioned(
                      top: 6,
                      left: 6,
                      child: GestureDetector(
                        onTap: _toggle,
                        child: Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.9),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _bookmarked
                                ? Icons.favorite
                                : Icons.favorite_border,
                            size: 14,
                            color: _bookmarked
                                ? AppColors.error
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Right info ──────────────────────────────────────────────────
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Name + rating row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            spot.name,
                            style: GoogleFonts.poppins(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star,
                                size: 12, color: AppColors.accent),
                            const SizedBox(width: 2),
                            Text(
                              spot.avgRating > 0
                                  ? spot.avgRating.toStringAsFixed(1)
                                  : 'New',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 4),

                    // Address
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined,
                            size: 11, color: AppColors.primary),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            _shortAddress(spot.address),
                            style: GoogleFonts.poppins(
                                fontSize: 11,
                                color: AppColors.textSecondary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    // Amenity chips row (WiFi, Power, Budget / Price, etc.)
                    Wrap(
                      spacing: 5,
                      runSpacing: 4,
                      children: _buildAmenityChips(spot),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildAmenityChips(SpotModel spot) {
    final chips = <Widget>[];

    if (spot.wifi) {
      chips.add(_AmenityChip(
        icon: Icons.wifi,
        label: 'WiFi',
        color: AppColors.primary,
      ));
    }
    if (spot.powerOutlets) {
      chips.add(_AmenityChip(
        icon: Icons.electrical_services,
        label: 'Power',
        color: AppColors.success,
      ));
    }
    if (spot.priceRange == 'free') {
      chips.add(_AmenityChip(
        icon: Icons.card_giftcard,
        label: 'Free',
        color: AppColors.success,
      ));
    } else if (spot.priceRange == 'budget') {
      chips.add(_AmenityChip(
        icon: Icons.attach_money,
        label: 'Budget',
        color: AppColors.accent,
      ));
    }
    if (spot.noiseLevel == 'silent' || spot.noiseLevel == 'quiet') {
      chips.add(_AmenityChip(
        icon: Icons.volume_mute,
        label: spot.noiseLevel == 'silent' ? 'Silent' : 'Quiet',
        color: const Color(0xFF7C3AED),
      ));
    }

    return chips.take(3).toList();
  }

  String _shortAddress(String addr) {
    final parts = addr.split(',');
    return parts.length >= 2
        ? '${parts[0].trim()}, ${parts[1].trim()}'
        : addr;
  }
}

class _AmenityChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _AmenityChip(
      {required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: color),
          const SizedBox(width: 3),
          Text(label,
              style: GoogleFonts.poppins(
                  fontSize: 10,
                  color: color,
                  fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
