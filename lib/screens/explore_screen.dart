// lib/screens/explore_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';
import '../services/database_service.dart';
import '../services/auth_service.dart';
import '../models/spot_model.dart';
import '../utils/app_theme.dart';
import '../widgets/spot_card.dart';
import 'spot_detail_screen.dart';
import 'add_spot_screen.dart';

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
    await Future.delayed(const Duration(milliseconds: 400));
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

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning,';
    if (h < 17) return 'Good afternoon,';
    return 'Good evening,';
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: _loadSpots,
        color: AppColors.primary,
        child: CustomScrollView(
          slivers: [
            // ── Blue header bar (matches milestone screenshots exactly) ──────
            SliverAppBar(
              pinned: false,
              floating: true,
              snap: true,
              backgroundColor: AppColors.primary,
              expandedHeight: 148,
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
                      padding: const EdgeInsets.fromLTRB(18, 10, 12, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Top row: avatar + name + icons
                          Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.22),
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    user?.initials ?? 'G',
                                    style: GoogleFonts.poppins(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(_greeting(),
                                      style: GoogleFonts.poppins(
                                          fontSize: 10.5,
                                          color: Colors.white70)),
                                  Text(user?.displayName ?? 'Guest',
                                      style: GoogleFonts.poppins(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white)),
                                ],
                              ),
                              const Spacer(),
                              IconButton(
                                icon: const Icon(Icons.search,
                                    color: Colors.white, size: 22),
                                onPressed: () => _searchCtrl.selection =
                                    TextSelection.fromPosition(TextPosition(
                                        offset:
                                            _searchCtrl.text.length)),
                                visualDensity: VisualDensity.compact,
                              ),
                              IconButton(
                                icon: const Icon(
                                    Icons.notifications_none,
                                    color: Colors.white,
                                    size: 22),
                                onPressed: () {},
                                visualDensity: VisualDensity.compact,
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          // "Explore what is near HAU!" headline
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: 'Explore what is near ',
                                  style: GoogleFonts.poppins(
                                      fontSize: 19,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white),
                                ),
                                TextSpan(
                                  text: 'HAU!',
                                  style: GoogleFonts.poppins(
                                      fontSize: 19,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.accent),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // ── Search bar (white card below blue header) ────────────────────
            SliverToBoxAdapter(
              child: Container(
                color: AppColors.primary,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Container(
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
                    onChanged: _search,
                    style: GoogleFonts.poppins(
                        fontSize: 13.5, color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Search for study spots...',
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
                                _search('');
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
              ),
            ),

            // ── SEARCH RESULTS ───────────────────────────────────────────────
            if (_searching) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 6),
                  child: Text(
                    '${_searchResults.length} result${_searchResults.length != 1 ? "s" : ""} for "$_searchQuery"',
                    style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500),
                  ),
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

            // ── NORMAL CONTENT ───────────────────────────────────────────────
            else ...[
              // Best Destination header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
                  child: Row(
                    children: [
                      Text('Best Destination',
                          style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary)),
                      const Spacer(),
                      GestureDetector(
                        onTap: () {},
                        child: Text('See All',
                            style: GoogleFonts.poppins(
                                fontSize: 12.5,
                                color: AppColors.primary,
                                fontWeight: FontWeight.w500)),
                      ),
                    ],
                  ),
                ),
              ),

              // Best Destination horizontal scroll row
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 108,
                  child: _loading
                      ? _buildBestShimmer()
                      : ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          itemCount: _bestSpots.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 10),
                          itemBuilder: (_, i) => _BestDestCard(
                              spot: _bestSpots[i],
                              onTap: () => _openSpot(_bestSpots[i].id)),
                        ),
                ),
              ),

              // Nearby Spots header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 20, 18, 10),
                  child: Row(
                    children: [
                      Text('Nearby Spots',
                          style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary)),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 9, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${_nearbySpots.length} spots',
                          style: GoogleFonts.poppins(
                              fontSize: 11.5,
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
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

              // Add spot CTA
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 6, 14, 28),
                  child: OutlinedButton.icon(
                    onPressed: _goAdd,
                    icon: const Icon(Icons.add_location_alt_outlined,
                        size: 17),
                    label: const Text('Know a spot near HAU? Add it!'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(
                          color: AppColors.primary, width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      textStyle: GoogleFonts.poppins(
                          fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                  ),
                ),
              ),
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
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, __) => Shimmer.fromColors(
          baseColor: AppColors.shimmerBase,
          highlightColor: AppColors.shimmerHighlight,
          child: Container(
            width: 140,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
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
            Text('Try different keywords or add the spot yourself!',
                style: GoogleFonts.poppins(
                    fontSize: 13, color: AppColors.textSecondary),
                textAlign: TextAlign.center),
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

// ── Best Destination card (compact horizontal card like in docs) ───────────────
class _BestDestCard extends StatelessWidget {
  final SpotModel spot;
  final VoidCallback onTap;
  const _BestDestCard({required this.spot, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 148,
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
        padding: const EdgeInsets.all(11),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(spot.categoryEmoji,
                        style: const TextStyle(fontSize: 15)),
                  ),
                ),
                const Spacer(),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star, size: 11, color: AppColors.accent),
                    const SizedBox(width: 2),
                    Text(
                      spot.avgRating.toStringAsFixed(1),
                      style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              spot.name,
              style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Row(
              children: [
                const Icon(Icons.location_on_outlined,
                    size: 10, color: AppColors.textHint),
                const SizedBox(width: 2),
                Expanded(
                  child: Text(
                    _shortAddr(spot.address),
                    style: GoogleFonts.poppins(
                        fontSize: 10, color: AppColors.textSecondary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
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

class _ShimmerCard extends StatelessWidget {
  const _ShimmerCard();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.shimmerBase,
      highlightColor: AppColors.shimmerHighlight,
      child: Container(
        height: 195,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}
