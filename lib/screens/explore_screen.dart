// lib/screens/explore_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';
import '../services/database_service.dart';
import '../services/auth_service.dart';
import '../models/spot_model.dart';
import '../utils/app_theme.dart';
import '../widgets/spot_card.dart';
import '../widgets/user_avatar.dart';
import '../widgets/spot_image.dart';
import 'spot_detail_screen.dart';
import 'add_spot_screen.dart';
import 'all_spots_screen.dart';
import 'profile_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _db = DatabaseService();
  final _auth = AuthService();
  final _searchCtrl = TextEditingController();
  bool _loading = true;
  bool _searching = false;
  List<SpotModel> _bestSpots = [];
  List<SpotModel> _nearbySpots = [];
  List<SpotModel> _searchResults = [];
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadSpots();
  }

  Future<void> _loadSpots() async {
    setState(() => _loading = true);
    final spots = await _db.getApprovedSpots();
    if (mounted) {
      final sorted = List<SpotModel>.from(spots)
        ..sort((a, b) => b.avgRating.compareTo(a.avgRating));
      setState(() {
        _bestSpots = sorted.take(4).toList();
        _nearbySpots = spots;
        _loading = false;
      });
    }
  }

  Future<void> _search(String query) async {
    _searchQuery = query;
    if (query.isEmpty) {
      setState(() { _searching = false; _searchResults = []; });
      return;
    }
    setState(() => _searching = true);
    final results = await _db.getApprovedSpots(search: query);
    if (mounted) setState(() => _searchResults = results);
  }

  void _openSpot(String id) => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => SpotDetailScreen(spotId: id)),
      ).then((_) => _loadSpots());

  void _goAdd() => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const AddSpotScreen()),
      ).then((_) => _loadSpots());

  void _seeAll({String? category}) => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AllSpotsScreen(
            title: category != null ? '${_catEmoji(category)} ${_catLabel(category)}' : 'All Study Spots',
            initialCategory: category,
          ),
        ),
      ).then((_) => _loadSpots());

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String _catEmoji(String cat) {
    switch (cat) {
      case 'café': return '☕';
      case 'library': return '📚';
      case 'coworking': return '💼';
      case 'diner': return '🍽️';
      case 'park': return '🌳';
      default: return '📍';
    }
  }

  String _catLabel(String cat) => cat[0].toUpperCase() + cat.substring(1);

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;
    final topPad = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: _loadSpots,
        color: AppColors.primary,
        child: CustomScrollView(
          slivers: [

            // ── Beautiful redesigned header ───────────────────────────────
            SliverToBoxAdapter(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF1E3A8A),
                      Color(0xFF1D4ED8),
                      Color(0xFF2563EB),
                    ],
                  ),
                ),
                child: Column(
                  children: [
                    SizedBox(height: topPad + 16),

                    // Top row: avatar + greeting + notification
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          // Avatar — tappable, goes to profile
                          GestureDetector(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const ProfileScreen(),
                              ),
                            ).then((_) => setState(() {})),
                            child: user != null
                                ? UserAvatar(
                                    user: user,
                                    radius: 22,
                                    fontSize: 14,
                                  )
                                : CircleAvatar(
                                    radius: 22,
                                    backgroundColor:
                                        Colors.white.withOpacity(0.25),
                                    child: const Icon(Icons.person,
                                        color: Colors.white, size: 22),
                                  ),
                          ),
                          const SizedBox(width: 12),
                          // Greeting text
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${_greeting()},',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: Colors.white.withOpacity(0.75),
                                  ),
                                ),
                                Text(
                                  user?.isGuest == true
                                      ? user?.displayName ?? 'Explorer'
                                      : (user?.displayName.split(' ').first ?? 'Student'),
                                  style: GoogleFonts.poppins(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          // Notification bell
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.notifications_outlined,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Add spot button
                          GestureDetector(
                            onTap: _goAdd,
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.add_location_alt_outlined,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // "Explore what is near HAU!" headline
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: 'Explore what is\nnear ',
                                style: GoogleFonts.poppins(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  height: 1.25,
                                ),
                              ),
                              TextSpan(
                                text: 'HAU!',
                                style: GoogleFonts.poppins(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.accent,
                                  height: 1.25,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Search bar
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: _searchCtrl,
                          onChanged: _search,
                          style: GoogleFonts.poppins(
                              fontSize: 14, color: AppColors.textPrimary),
                          decoration: InputDecoration(
                            hintText: 'Search for study spots...',
                            hintStyle: GoogleFonts.poppins(
                                color: AppColors.textHint, fontSize: 14),
                            prefixIcon: const Icon(Icons.search,
                                color: AppColors.textHint, size: 20),
                            suffixIcon: _searchQuery.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.close,
                                        size: 17, color: AppColors.textHint),
                                    onPressed: () {
                                      _searchCtrl.clear();
                                      _search('');
                                    })
                                : null,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 14),
                          ),
                        ),
                      ),
                    ),

                    // Quick category chips
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 38,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        children: [
                          _CategoryPill('All', null, Icons.apps),
                          _CategoryPill('Café', 'café', Icons.coffee_outlined),
                          _CategoryPill('Library', 'library', Icons.book_outlined),
                          _CategoryPill('Co-working', 'coworking', Icons.business_center_outlined),
                          _CategoryPill('Diner', 'diner', Icons.restaurant_outlined),
                          _CategoryPill('Park', 'park', Icons.park_outlined),
                        ].map((chip) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: GestureDetector(
                            onTap: () => _seeAll(category: chip.category),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.18),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                    color: Colors.white.withOpacity(0.3)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(chip.icon,
                                      color: Colors.white, size: 13),
                                  const SizedBox(width: 5),
                                  Text(chip.label,
                                      style: GoogleFonts.poppins(
                                          fontSize: 12,
                                          color: Colors.white,
                                          fontWeight: FontWeight.w500)),
                                ],
                              ),
                            ),
                          ),
                        )).toList(),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            // ── SEARCH RESULTS ─────────────────────────────────────────────
            if (_searching) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
                  child: Row(children: [
                    Text(
                      '${_searchResults.length} result${_searchResults.length != 1 ? "s" : ""} for "$_searchQuery"',
                      style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () {
                        _searchCtrl.clear();
                        _search('');
                      },
                      child: Text('Clear',
                          style: GoogleFonts.poppins(
                              fontSize: 13, color: AppColors.primary)),
                    ),
                  ]),
                ),
              ),
              if (_searchResults.isEmpty)
                SliverToBoxAdapter(child: _buildEmptySearch())
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 20),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (_, i) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: SpotCard(
                            spot: _searchResults[i],
                            onTap: () => _openSpot(_searchResults[i].id)),
                      ),
                      childCount: _searchResults.length,
                    ),
                  ),
                ),
            ]

            // ── NORMAL CONTENT ─────────────────────────────────────────────
            else ...[

              // Best Destination header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 20, 18, 12),
                  child: Row(children: [
                    Text('Best Destination',
                        style: GoogleFonts.poppins(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary)),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => _seeAll(),
                      child: Row(children: [
                        Text('See All',
                            style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600)),
                        const SizedBox(width: 2),
                        const Icon(Icons.arrow_forward_ios,
                            size: 11, color: AppColors.primary),
                      ]),
                    ),
                  ]),
                ),
              ),

              // Best Destination horizontal cards
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 190,
                  child: _loading
                      ? _buildBestShimmer()
                      : _bestSpots.isEmpty
                          ? const SizedBox.shrink()
                          : ListView.separated(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(horizontal: 18),
                              itemCount: _bestSpots.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 12),
                              itemBuilder: (_, i) => _BestDestCard(
                                  spot: _bestSpots[i],
                                  onTap: () => _openSpot(_bestSpots[i].id)),
                            ),
                ),
              ),

              // Nearby Spots header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 22, 18, 12),
                  child: Row(children: [
                    Text('Nearby Spots',
                        style: GoogleFonts.poppins(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary)),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${_nearbySpots.length}',
                        style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700),
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => _seeAll(),
                      child: Row(children: [
                        Text('See All',
                            style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600)),
                        const SizedBox(width: 2),
                        const Icon(Icons.arrow_forward_ios,
                            size: 11, color: AppColors.primary),
                      ]),
                    ),
                  ]),
                ),
              ),

              // Nearby spots list
              if (_loading)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (_, __) => const Padding(
                        padding: EdgeInsets.only(bottom: 12),
                        child: _ShimmerCard(),
                      ),
                      childCount: 4,
                    ),
                  ),
                )
              else if (_nearbySpots.isEmpty)
                SliverToBoxAdapter(child: _buildEmpty())
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 0),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (_, i) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: SpotCard(
                            spot: _nearbySpots[i],
                            onTap: () => _openSpot(_nearbySpots[i].id)),
                      ),
                      childCount: _nearbySpots.length,
                    ),
                  ),
                ),

              SliverToBoxAdapter(child: SizedBox(height: 28)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBestShimmer() => ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        itemCount: 3,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, __) => Shimmer.fromColors(
          baseColor: AppColors.shimmerBase,
          highlightColor: AppColors.shimmerHighlight,
          child: Container(
            width: 155,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      );

  Widget _buildEmptySearch() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 40),
        child: Column(
          children: [
            const Text('🔍', style: TextStyle(fontSize: 44)),
            const SizedBox(height: 14),
            Text('No spots found for "$_searchQuery"',
                style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary),
                textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text('Try different keywords or add this spot!',
                style: GoogleFonts.poppins(
                    fontSize: 13, color: AppColors.textSecondary),
                textAlign: TextAlign.center),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: _goAdd,
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Add a Spot'),
            ),
          ],
        ),
      );

  Widget _buildEmpty() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 36),
        child: Column(
          children: [
            const Text('📍', style: TextStyle(fontSize: 44)),
            const SizedBox(height: 14),
            Text('No spots near HAU yet',
                style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 6),
            Text('Be the first to add one!',
                style: GoogleFonts.poppins(
                    fontSize: 13, color: AppColors.textSecondary),
                textAlign: TextAlign.center),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: _goAdd,
              icon: const Icon(Icons.add),
              label: const Text('Add a Spot'),
            ),
          ],
        ),
      );
}

// ── Quick category pill (for the header chips row) ─────────────────────────────
class _CategoryPill {
  final String label;
  final String? category;
  final IconData icon;
  const _CategoryPill(this.label, this.category, this.icon);
}

// ── Best Destination card — full image card ────────────────────────────────────
class _BestDestCard extends StatelessWidget {
  final SpotModel spot;
  final VoidCallback onTap;
  const _BestDestCard({required this.spot, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 155,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
              child: SizedBox(
                height: 108,
                width: double.infinity,
                child: SpotImage(
                  imagePath: spot.thumbnail,
                  height: 108,
                  width: double.infinity,
                  fallbackEmoji: spot.categoryEmoji,
                ),
              ),
            ),
            // Info
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Expanded(
                      child: Text(spot.name,
                          style: GoogleFonts.poppins(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.star, size: 11, color: AppColors.accent),
                    const SizedBox(width: 2),
                    Text(
                      spot.avgRating > 0
                          ? spot.avgRating.toStringAsFixed(1)
                          : 'New',
                      style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary),
                    ),
                  ]),
                  const SizedBox(height: 3),
                  Row(children: [
                    const Icon(Icons.location_on_outlined,
                        size: 10, color: AppColors.textHint),
                    const SizedBox(width: 3),
                    Expanded(
                      child: Text(
                        _shortAddr(spot.address),
                        style: GoogleFonts.poppins(
                            fontSize: 10, color: AppColors.textSecondary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _shortAddr(String a) {
    final parts = a.split(',');
    return parts.isNotEmpty ? parts[0].trim() : a;
  }
}

// ── Shimmer loading card ────────────────────────────────────────────────────────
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
