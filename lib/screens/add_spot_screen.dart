// lib/screens/add_spot_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../models/spot_model.dart';
import '../utils/app_theme.dart';

class AddSpotScreen extends StatefulWidget {
  final SpotModel? existing;
  const AddSpotScreen({super.key, this.existing});

  @override
  State<AddSpotScreen> createState() => _AddSpotScreenState();
}

class _AddSpotScreenState extends State<AddSpotScreen> {
  final _auth = AuthService();
  final _db = DatabaseService();
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _hoursCtrl = TextEditingController();
  final _imageUrlCtrl = TextEditingController();

  String _category = 'café';
  bool _wifi = false;
  String _wifiSpeed = 'medium';
  bool _powerOutlets = false;
  String _noiseLevel = 'moderate';
  String _priceRange = 'free';
  List<String> _imageUrls = [];
  List<String> _tags = [];
  final _tagCtrl = TextEditingController();
  bool _loading = false;

  final _categories = ['café', 'library', 'coworking', 'diner', 'park'];
  final _wifiSpeeds = ['slow', 'medium', 'fast', 'blazing'];
  final _noiseLevels = ['silent', 'quiet', 'moderate', 'lively'];
  final _priceRanges = ['free', 'budget', 'moderate', 'premium'];

  @override
  void initState() {
    super.initState();
    if (widget.existing != null) {
      final s = widget.existing!;
      _nameCtrl.text = s.name;
      _descCtrl.text = s.description;
      _addressCtrl.text = s.address;
      _hoursCtrl.text = s.openHours ?? '';
      _category = s.category;
      _wifi = s.wifi;
      _wifiSpeed = s.wifiSpeed ?? 'medium';
      _powerOutlets = s.powerOutlets;
      _noiseLevel = s.noiseLevel;
      _priceRange = s.priceRange;
      _imageUrls = List.from(s.imageUrls);
      _tags = List.from(s.tags);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _addressCtrl.dispose();
    _hoursCtrl.dispose();
    _imageUrlCtrl.dispose();
    _tagCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final isAdmin = _auth.isAdmin;
    final spot = SpotModel(
      id: widget.existing?.id ?? const Uuid().v4(),
      name: _nameCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      category: _category,
      wifi: _wifi,
      wifiSpeed: _wifi ? _wifiSpeed : null,
      powerOutlets: _powerOutlets,
      noiseLevel: _noiseLevel,
      openHours: _hoursCtrl.text.trim().isEmpty ? null : _hoursCtrl.text.trim(),
      priceRange: _priceRange,
      imageUrls: _imageUrls,
      tags: _tags,
      addedBy: _auth.currentUser?.id,
      isApproved: isAdmin,
      createdAt: widget.existing?.createdAt ?? DateTime.now(),
    );

    if (widget.existing != null) {
      await _db.updateSpot(spot);
    } else {
      await _db.createSpot(spot);
    }

    if (mounted) {
      setState(() => _loading = false);
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isAdmin
              ? 'Spot added successfully! ✅'
              : 'Spot submitted for review! We\'ll approve it soon 👍'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  void _addImageUrl() {
    final url = _imageUrlCtrl.text.trim();
    if (url.isNotEmpty && !_imageUrls.contains(url)) {
      setState(() => _imageUrls.add(url));
      _imageUrlCtrl.clear();
    }
  }

  void _addTag() {
    final tag = _tagCtrl.text.trim().toLowerCase().replaceAll(' ', '-');
    if (tag.isNotEmpty && !_tags.contains(tag)) {
      setState(() => _tags.add(tag));
      _tagCtrl.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.existing != null ? 'Edit Spot' : 'Add a Spot',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: const Icon(Icons.arrow_back, size: 18),
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (!_auth.isAdmin) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: AppColors.primary, size: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Your spot will be reviewed by an admin before going live.',
                        style: GoogleFonts.poppins(
                            fontSize: 12, color: AppColors.primary),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            _Section('Basic Info'),
            _label('Spot Name *'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _nameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(hintText: 'e.g. Brew & Books Café'),
              validator: (v) => v == null || v.trim().isEmpty ? 'Name is required' : null,
            ),
            const SizedBox(height: 16),
            _label('Description *'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _descCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Describe the vibe, what makes it great...',
              ),
              validator: (v) => v == null || v.trim().isEmpty ? 'Description is required' : null,
            ),
            const SizedBox(height: 16),
            _label('Address *'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _addressCtrl,
              decoration: const InputDecoration(
                hintText: 'e.g. Mabini St, Malate, Manila',
                prefixIcon: Icon(Icons.location_on_outlined, size: 18),
              ),
              validator: (v) => v == null || v.trim().isEmpty ? 'Address is required' : null,
            ),
            const SizedBox(height: 16),
            _label('Category'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _categories.map((c) {
                final isSelected = c == _category;
                return GestureDetector(
                  onTap: () => setState(() => _category = c),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary : AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSelected ? AppColors.primary : AppColors.border,
                      ),
                    ),
                    child: Text(c,
                        style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: isSelected ? Colors.white : AppColors.textSecondary,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400)),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 24),
            _Section('Amenities'),
            _SwitchTile(
              icon: Icons.wifi,
              title: 'WiFi Available',
              value: _wifi,
              onChanged: (v) => setState(() => _wifi = v),
            ),
            if (_wifi) ...[
              const SizedBox(height: 8),
              _label('WiFi Speed'),
              const SizedBox(height: 8),
              _SegmentedRow(
                options: _wifiSpeeds,
                selected: _wifiSpeed,
                onSelected: (v) => setState(() => _wifiSpeed = v),
              ),
            ],
            const SizedBox(height: 12),
            _SwitchTile(
              icon: Icons.electrical_services,
              title: 'Power Outlets',
              value: _powerOutlets,
              onChanged: (v) => setState(() => _powerOutlets = v),
            ),

            const SizedBox(height: 24),
            _Section('Environment'),
            _label('Noise Level'),
            const SizedBox(height: 8),
            _SegmentedRow(
              options: _noiseLevels,
              selected: _noiseLevel,
              onSelected: (v) => setState(() => _noiseLevel = v),
            ),
            const SizedBox(height: 16),
            _label('Price Range'),
            const SizedBox(height: 8),
            _SegmentedRow(
              options: _priceRanges,
              selected: _priceRange,
              onSelected: (v) => setState(() => _priceRange = v),
            ),
            const SizedBox(height: 16),
            _label('Open Hours'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _hoursCtrl,
              decoration: const InputDecoration(
                hintText: 'e.g. 8AM - 10PM or 24/7',
                prefixIcon: Icon(Icons.access_time_outlined, size: 18),
              ),
            ),

            const SizedBox(height: 24),
            _Section('Photos'),
            _label('Image URLs'),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _imageUrlCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Paste an image URL here',
                      prefixIcon: Icon(Icons.link, size: 18),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _addImageUrl,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                  child: const Icon(Icons.add, size: 18),
                ),
              ],
            ),
            if (_imageUrls.isNotEmpty) ...[
              const SizedBox(height: 10),
              SizedBox(
                height: 80,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _imageUrls.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) => Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          _imageUrls[i],
                          width: 100,
                          height: 80,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 100,
                            height: 80,
                            color: AppColors.surfaceAlt,
                            child: const Center(
                              child: Icon(Icons.broken_image_outlined, color: AppColors.textHint),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: GestureDetector(
                          onTap: () => setState(() => _imageUrls.removeAt(i)),
                          child: Container(
                            width: 22,
                            height: 22,
                            decoration: const BoxDecoration(
                              color: AppColors.error,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.close, size: 12, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 24),
            _Section('Tags'),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _tagCtrl,
                    decoration: const InputDecoration(
                      hintText: 'e.g. quiet, good-wifi, 24-7',
                      prefixIcon: Icon(Icons.tag, size: 18),
                    ),
                    onSubmitted: (_) => _addTag(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _addTag,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                  child: const Icon(Icons.add, size: 18),
                ),
              ],
            ),
            if (_tags.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: _tags.map((tag) => Chip(
                  label: Text('#$tag',
                      style: GoogleFonts.poppins(fontSize: 12, color: AppColors.primary)),
                  backgroundColor: AppColors.primary.withOpacity(0.08),
                  side: BorderSide(color: AppColors.primary.withOpacity(0.2)),
                  deleteIcon: const Icon(Icons.close, size: 14, color: AppColors.primary),
                  onDeleted: () => setState(() => _tags.remove(tag)),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                )).toList(),
              ),
            ],

            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _submit,
                child: _loading
                    ? const SizedBox(
                        width: 20, height: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : Text(widget.existing != null ? 'Save Changes' : 'Submit Spot'),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Text(text,
      style: GoogleFonts.poppins(
          fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textPrimary));
}

class _Section extends StatelessWidget {
  final String title;
  const _Section(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Text(title,
              style: GoogleFonts.poppins(
                  fontSize: 16, fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary)),
          const SizedBox(width: 12),
          const Expanded(child: Divider()),
        ],
      ),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _SwitchTile({
    required this.icon, required this.title,
    required this.value, required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.textSecondary),
          const SizedBox(width: 10),
          Text(title,
              style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textPrimary)),
          const Spacer(),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.primary,
          ),
        ],
      ),
    );
  }
}

class _SegmentedRow extends StatelessWidget {
  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelected;
  const _SegmentedRow({
    required this.options, required this.selected, required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: options.map((o) {
        final isSelected = o == selected;
        return Expanded(
          child: GestureDetector(
            onTap: () => onSelected(o),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              margin: const EdgeInsets.symmetric(horizontal: 2),
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : AppColors.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.border,
                ),
              ),
              child: Center(
                child: Text(o,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: isSelected ? Colors.white : AppColors.textSecondary,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                    )),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
