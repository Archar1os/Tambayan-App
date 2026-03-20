// lib/screens/admin/admin_spots_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/database_service.dart';
import '../../models/spot_model.dart';
import '../../utils/app_theme.dart';
import '../add_spot_screen.dart';

class AdminSpotsScreen extends StatefulWidget {
  const AdminSpotsScreen({super.key});

  @override
  State<AdminSpotsScreen> createState() => _AdminSpotsScreenState();
}

class _AdminSpotsScreenState extends State<AdminSpotsScreen> {
  final _db = DatabaseService();
  List<SpotModel> _spots = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final spots = await _db.getApprovedSpots();
    if (mounted) setState(() { _spots = spots; _loading = false; });
  }

  Future<void> _delete(SpotModel spot) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Delete Spot', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        content: Text('Delete "${spot.name}"? This also removes all reviews.',
            style: GoogleFonts.poppins(fontSize: 14)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await _db.deleteSpot(spot.id);
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('All Spots (${_spots.length})',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _load,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _spots.isEmpty
              ? const Center(child: Text('No spots yet'))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _spots.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final spot = _spots[i];
                    return Container(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: spot.imageUrls.isNotEmpty
                              ? Image.network(
                                  spot.imageUrls.first,
                                  width: 56,
                                  height: 56,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    width: 56,
                                    height: 56,
                                    color: AppColors.surfaceAlt,
                                    child: const Center(
                                      child: Text('☕', style: TextStyle(fontSize: 24)),
                                    ),
                                  ),
                                )
                              : Container(
                                  width: 56,
                                  height: 56,
                                  color: AppColors.surfaceAlt,
                                  child: const Center(
                                    child: Text('☕', style: TextStyle(fontSize: 24)),
                                  ),
                                ),
                        ),
                        title: Text(spot.name,
                            style: GoogleFonts.poppins(
                                fontSize: 14, fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(spot.address,
                                style: GoogleFonts.poppins(
                                    fontSize: 12, color: AppColors.textSecondary),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.star, size: 12, color: AppColors.accent),
                                const SizedBox(width: 3),
                                Text(
                                  spot.avgRating > 0
                                      ? '${spot.avgRating.toStringAsFixed(1)} (${spot.reviewCount})'
                                      : 'No reviews',
                                  style: GoogleFonts.poppins(
                                      fontSize: 11, color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit_outlined,
                                  size: 20, color: AppColors.primary),
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AddSpotScreen(existing: spot),
                                ),
                              ).then((_) => _load()),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline,
                                  size: 20, color: AppColors.error),
                              onPressed: () => _delete(spot),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
