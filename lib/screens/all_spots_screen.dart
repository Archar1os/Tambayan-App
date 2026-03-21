// lib/screens/all_spots_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';
import '../models/spot_model.dart';
import '../services/database_service.dart';
import '../utils/app_theme.dart';
import '../widgets/spot_card.dart';
import '../widgets/filter_chip_row.dart';
import 'spot_detail_screen.dart';
import 'add_spot_screen.dart';

class AllSpotsScreen extends StatefulWidget {
  final String title;
  final String? initialCategory;

  const AllSpotsScreen({
    super.key,
    this.title = 'All Study Spots',
    this.initialCategory,
  });

  @override
  State<AllSpotsScreen> createState() => _AllSpotsScreenState();
}

class _AllSpotsScreenState extends State<AllSpotsScreen> {
  final _db = DatabaseService();
  final _searchCtrl = TextEditingController();
  List<SpotModel> _spots = [];
  bool _loading = true;
  String _selectedCategory = 'all';
  String _searchQuery = '';

  final _categories = ['all', 'café', 'library', 'coworking', 'diner', 'park'];

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory ?? 'all';
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final spots = await _db.getApprovedSpots(
      category: _selectedCategory == 'all' ? null : _selectedCategory,
      search: _searchQuery.isEmpty ? null : _searchQuery,
    );
    if (mounted) setState(() { _spots = spots; _loading = false; });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // Header
          SliverAppBar(
            pinned: true,
            backgroundColor: AppColors.primary,
            leading: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
              ),
            ),
            expandedHeight: 150,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1D4ED8), Color(0xFF2563EB)],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 50, 18, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: GoogleFonts.poppins(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          '${_spots.length} spots near HAU',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Search + filter
          SliverToBoxAdapter(
            child: Container(
              color: AppColors.primary,
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Column(
                children: [
                  // Search
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.07),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: (v) {
                        _searchQuery = v;
                        _load();
                      },
                      style: GoogleFonts.poppins(
                          fontSize: 13.5, color: AppColors.textPrimary),
                      decoration: InputDecoration(
                        hintText: 'Search spots...',
                        hintStyle: GoogleFonts.poppins(
                            color: AppColors.textHint, fontSize: 13.5),
                        prefixIcon: const Icon(Icons.search,
                            color: AppColors.textHint, size: 19),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.close,
                                    size: 16, color: AppColors.textHint),
                                onPressed: () {
                                  _searchCtrl.clear();
                                  _searchQuery = '';
                                  _load();
                                })
                            : null,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 13),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Category filter
                  FilterChipRow(
                    categories: _categories,
                    selected: _selectedCategory,
                    onSelected: (cat) {
                      setState(() => _selectedCategory = cat);
                      _load();
                    },
                  ),
                ],
              ),
            ),
          ),

          // Spots list
          if (_loading)
            SliverPadding(
              padding: const EdgeInsets.all(14),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, __) => const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: _ShimmerCard(),
                  ),
                  childCount: 5,
                ),
              ),
            )
          else if (_spots.isEmpty)
            SliverFillRemaining(child: _empty())
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 30),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, i) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: SpotCard(
                      spot: _spots[i],
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              SpotDetailScreen(spotId: _spots[i].id),
                        ),
                      ).then((_) => _load()),
                    ),
                  ),
                  childCount: _spots.length,
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddSpotScreen()),
        ).then((_) => _load()),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text('Add Spot',
            style: GoogleFonts.poppins(
                color: Colors.white, fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _empty() => Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('🔍', style: TextStyle(fontSize: 48)),
              const SizedBox(height: 16),
              Text(
                _searchQuery.isNotEmpty
                    ? 'No spots found for "$_searchQuery"'
                    : 'No spots in this category yet',
                style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text('Be the first to add one!',
                  style: GoogleFonts.poppins(
                      fontSize: 13, color: AppColors.textSecondary),
                  textAlign: TextAlign.center),
            ],
          ),
        ),
      );
}

class _ShimmerCard extends StatelessWidget {
  const _ShimmerCard();
  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.shimmerBase,
      highlightColor: AppColors.shimmerHighlight,
      child: Container(
        height: 100,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }
}
