// lib/screens/spot_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';
import '../models/spot_model.dart';
import '../models/review_model.dart';
import '../services/database_service.dart';
import '../services/auth_service.dart';
import '../utils/app_theme.dart';

class SpotDetailScreen extends StatefulWidget {
  final String spotId;
  const SpotDetailScreen({super.key, required this.spotId});

  @override
  State<SpotDetailScreen> createState() => _SpotDetailScreenState();
}

class _SpotDetailScreenState extends State<SpotDetailScreen> {
  final _db = DatabaseService();
  final _auth = AuthService();
  SpotModel? _spot;
  List<ReviewModel> _reviews = [];
  bool _loading = true;
  bool _bookmarked = false;
  int _imgIdx = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final results = await Future.wait([
      _db.getSpotById(widget.spotId),
      _db.getReviewsForSpot(widget.spotId),
    ]);
    final spot = results[0] as SpotModel?;
    final reviews = results[1] as List<ReviewModel>;

    bool bookmarked = false;
    final uid = _auth.currentUser?.id;
    if (uid != null && spot != null) {
      bookmarked = await _db.isBookmarked(uid, spot.id);
    }

    if (mounted) {
      setState(() {
        _spot = spot;
        _reviews = reviews;
        _bookmarked = bookmarked;
        _loading = false;
      });
    }
  }

  Future<void> _toggleBookmark() async {
    final uid = _auth.currentUser?.id;
    if (uid == null || _spot == null) return;
    await _db.toggleBookmark(uid, _spot!.id);
    if (mounted) setState(() => _bookmarked = !_bookmarked);
  }

  void _showReviewSheet() {
    final user = _auth.currentUser;
    if (user == null) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _ReviewSheet(
        spotId: widget.spotId,
        userId: user.id,
        userName: user.displayName,
        onSubmit: () {
          _load();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Review submitted! Thanks 🙌'),
                backgroundColor: AppColors.success),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
          backgroundColor: AppColors.background,
          body: Center(child: CircularProgressIndicator()));
    }
    if (_spot == null) {
      return Scaffold(
          appBar: AppBar(),
          body: const Center(child: Text('Spot not found')));
    }

    final spot = _spot!;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // Image header
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            backgroundColor: AppColors.surface,
            leading: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.12), blurRadius: 6)
                  ],
                ),
                child: const Icon(Icons.arrow_back,
                    color: AppColors.textPrimary, size: 20),
              ),
            ),
            actions: [
              GestureDetector(
                onTap: _toggleBookmark,
                child: Container(
                  margin: const EdgeInsets.all(8),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.12), blurRadius: 6)
                    ],
                  ),
                  child: Icon(
                    _bookmarked ? Icons.favorite : Icons.favorite_border,
                    color: _bookmarked ? AppColors.error : AppColors.textSecondary,
                    size: 20,
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: _SpotImageCarousel(
                  images: spot.imageUrls, onPageChanged: (i) => _imgIdx = i),
            ),
          ),

          // Info section
          SliverToBoxAdapter(
            child: Container(
              color: AppColors.surface,
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(spot.name,
                            style: GoogleFonts.poppins(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary)),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Row(children: [
                            const Icon(Icons.star,
                                color: AppColors.accent, size: 17),
                            const SizedBox(width: 3),
                            Text(
                                spot.avgRating > 0
                                    ? spot.avgRating.toStringAsFixed(1)
                                    : 'New',
                                style: GoogleFonts.poppins(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary)),
                          ]),
                          Text('${spot.reviewCount} reviews',
                              style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: AppColors.textSecondary)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(children: [
                    const Icon(Icons.location_on_outlined,
                        size: 14, color: AppColors.primary),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(spot.address,
                          style: GoogleFonts.poppins(
                              fontSize: 12.5,
                              color: AppColors.textSecondary)),
                    ),
                  ]),
                  const SizedBox(height: 14),
                  // Amenity chips
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    if (spot.openHours != null)
                      _Chip(Icons.access_time_outlined, spot.openHours!),
                    _Chip(
                        spot.wifi ? Icons.wifi : Icons.wifi_off,
                        spot.wifi ? spot.wifiSpeedLabel : 'No WiFi'),
                    _Chip(Icons.volume_down_outlined, spot.noiseLevelLabel),
                    _Chip(Icons.sell_outlined, spot.priceLabel),
                    if (spot.powerOutlets)
                      _Chip(Icons.electrical_services, 'Power Outlets'),
                  ]),
                  const SizedBox(height: 14),
                  Text('About this place',
                      style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary)),
                  const SizedBox(height: 6),
                  Text(spot.description,
                      style: GoogleFonts.poppins(
                          fontSize: 13.5,
                          color: AppColors.textSecondary,
                          height: 1.6)),
                  if (spot.tags.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: spot.tags
                          .map((t) => Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text('#$t',
                                    style: GoogleFonts.poppins(
                                        fontSize: 11.5,
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w500)),
                              ))
                          .toList(),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Reviews header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 12, 8),
              child: Row(children: [
                Text('Reviews',
                    style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary)),
                const Spacer(),
                TextButton.icon(
                  onPressed: _showReviewSheet,
                  icon: const Icon(Icons.edit_outlined, size: 15),
                  label: const Text('Write a Review',
                      style: TextStyle(fontSize: 13)),
                ),
              ]),
            ),
          ),

          // Reviews list
          if (_reviews.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 18, vertical: 28),
                child: Column(children: [
                  const Text('💬', style: TextStyle(fontSize: 38)),
                  const SizedBox(height: 10),
                  Text('No reviews yet',
                      style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary)),
                  Text('Be the first to share your experience!',
                      style: GoogleFonts.poppins(
                          fontSize: 13, color: AppColors.textSecondary)),
                ]),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 40),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, i) => _ReviewTile(review: _reviews[i]),
                  childCount: _reviews.length,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SpotImageCarousel extends StatefulWidget {
  final List<String> images;
  final ValueChanged<int> onPageChanged;
  const _SpotImageCarousel(
      {required this.images, required this.onPageChanged});

  @override
  State<_SpotImageCarousel> createState() => _SpotImageCarouselState();
}

class _SpotImageCarouselState extends State<_SpotImageCarousel> {
  int _idx = 0;
  @override
  Widget build(BuildContext context) {
    if (widget.images.isEmpty) {
      return Container(
          color: AppColors.surfaceAlt,
          child: const Center(
              child: Text('☕', style: TextStyle(fontSize: 60))));
    }
    return Stack(fit: StackFit.expand, children: [
      PageView.builder(
        onPageChanged: (i) {
          setState(() => _idx = i);
          widget.onPageChanged(i);
        },
        itemCount: widget.images.length,
        itemBuilder: (_, i) => Image.network(
          widget.images[i],
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
              color: AppColors.surfaceAlt,
              child: const Center(
                  child: Text('☕', style: TextStyle(fontSize: 50)))),
        ),
      ),
      if (widget.images.length > 1)
        Positioned(
          bottom: 12,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
                widget.images.length,
                (i) => AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: _idx == i ? 16 : 6,
                      height: 6,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        color: _idx == i ? Colors.white : Colors.white54,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    )),
          ),
        ),
    ]);
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Chip(this.icon, this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 12, color: AppColors.textSecondary),
        const SizedBox(width: 5),
        Text(label,
            style: GoogleFonts.poppins(
                fontSize: 11.5,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500)),
      ]),
    );
  }
}

class _ReviewTile extends StatelessWidget {
  final ReviewModel review;
  const _ReviewTile({required this.review});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.primary.withOpacity(0.15),
            child: Text(review.userName[0].toUpperCase(),
                style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                    fontSize: 13)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(review.userName,
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: AppColors.textPrimary)),
              Text(review.timeAgo,
                  style: GoogleFonts.poppins(
                      fontSize: 11, color: AppColors.textHint)),
            ]),
          ),
          Row(children: [
            const Icon(Icons.star, size: 13, color: AppColors.accent),
            const SizedBox(width: 3),
            Text(review.rating.toStringAsFixed(1),
                style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: AppColors.textPrimary)),
          ]),
        ]),
        if (review.comment != null && review.comment!.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(review.comment!,
              style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                  height: 1.5)),
        ],
      ]),
    );
  }
}

class _ReviewSheet extends StatefulWidget {
  final String spotId;
  final String userId;
  final String userName;
  final VoidCallback onSubmit;
  const _ReviewSheet(
      {required this.spotId,
      required this.userId,
      required this.userName,
      required this.onSubmit});

  @override
  State<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<_ReviewSheet> {
  final _db = DatabaseService();
  final _commentCtrl = TextEditingController();
  double _overall = 4;
  double _wifi = 3;
  double _noise = 3;
  double _power = 3;
  bool _submitting = false;

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    setState(() => _submitting = true);
    try {
      final already =
          await _db.hasUserReviewed(widget.userId, widget.spotId);
      if (already) {
        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text('You already reviewed this spot!')));
        }
        return;
      }
      final review = ReviewModel(
        id: const Uuid().v4(),
        spotId: widget.spotId,
        userId: widget.userId,
        userName: widget.userName,
        rating: _overall,
        comment: _commentCtrl.text.trim().isEmpty
            ? null
            : _commentCtrl.text.trim(),
        wifiRating: _wifi,
        noiseRating: _noise,
        powerRating: _power,
        createdAt: DateTime.now(),
      );
      await _db.createReview(review);
      if (mounted) {
        Navigator.pop(context);
        widget.onSubmit();
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2))),
            ),
            const SizedBox(height: 16),
            Text('Share Your Experience',
                style: GoogleFonts.poppins(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 18),
            _RatingRow('Overall',    _overall, (v) => setState(() => _overall = v)),
            _RatingRow('WiFi',       _wifi,    (v) => setState(() => _wifi = v)),
            _RatingRow('Quietness',  _noise,   (v) => setState(() => _noise = v)),
            _RatingRow('Power',      _power,   (v) => setState(() => _power = v)),
            const SizedBox(height: 14),
            TextField(
              controller: _commentCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                  hintText: 'Share your experience... (optional)'),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submitting ? null : _submit,
                child: _submitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : const Text('Submit Review'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RatingRow extends StatelessWidget {
  final String label;
  final double value;
  final ValueChanged<double> onChanged;
  const _RatingRow(this.label, this.value, this.onChanged);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(children: [
        SizedBox(
          width: 78,
          child: Text(label,
              style: GoogleFonts.poppins(
                  fontSize: 13, color: AppColors.textSecondary)),
        ),
        RatingBar.builder(
          initialRating: value,
          minRating: 1,
          itemCount: 5,
          itemSize: 26,
          itemBuilder: (_, __) =>
              const Icon(Icons.star, color: AppColors.accent),
          onRatingUpdate: onChanged,
        ),
      ]),
    );
  }
}
