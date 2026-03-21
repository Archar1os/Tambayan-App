// lib/screens/add_spot_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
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
  final _urlCtrl = TextEditingController();
  final _tagCtrl = TextEditingController();

  String _category = 'café';
  bool _wifi = false;
  String _wifiSpeed = 'medium';
  bool _powerOutlets = false;
  String _noiseLevel = 'moderate';
  String _priceRange = 'free';
  List<String> _imageUrls = [];
  List<String> _localImagePaths = [];
  List<String> _tags = [];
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
      _localImagePaths = List.from(s.localImagePaths);
      _tags = List.from(s.tags);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _addressCtrl.dispose();
    _hoursCtrl.dispose();
    _urlCtrl.dispose();
    _tagCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    try {
      final result = await picker.pickMultiImage(imageQuality: 80);
      if (result.isNotEmpty) {
        setState(() {
          _localImagePaths.addAll(result.map((x) => x.path).toList());
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open gallery: $e')),
        );
      }
    }
  }

  Future<void> _takePhoto() async {
    final picker = ImagePicker();
    try {
      final photo = await picker.pickImage(
          source: ImageSource.camera, imageQuality: 80);
      if (photo != null) {
        setState(() => _localImagePaths.add(photo.path));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open camera: $e')),
        );
      }
    }
  }

  void _showImageSourceSheet() {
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
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 16),
              Text('Add Photo',
                  style: GoogleFonts.poppins(
                      fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),
              ListTile(
                leading: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.photo_library_outlined,
                      color: AppColors.primary),
                ),
                title: Text('Choose from Gallery',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
                subtitle: Text('Select one or more photos',
                    style: GoogleFonts.poppins(
                        fontSize: 12, color: AppColors.textSecondary)),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage();
                },
              ),
              ListTile(
                leading: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.success.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.camera_alt_outlined,
                      color: AppColors.success),
                ),
                title: Text('Take a Photo',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
                subtitle: Text('Use your camera',
                    style: GoogleFonts.poppins(
                        fontSize: 12, color: AppColors.textSecondary)),
                onTap: () {
                  Navigator.pop(context);
                  _takePhoto();
                },
              ),
              const Divider(),
              ListTile(
                leading: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.textHint.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.link, color: AppColors.textSecondary),
                ),
                title: Text('Paste Image URL',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
                subtitle: Text('Use a link from the web',
                    style: GoogleFonts.poppins(
                        fontSize: 12, color: AppColors.textSecondary)),
                onTap: () {
                  Navigator.pop(context);
                  _showUrlDialog();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showUrlDialog() {
    _urlCtrl.clear();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Add Image URL',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        content: TextField(
          controller: _urlCtrl,
          decoration: const InputDecoration(
              hintText: 'https://...', prefixIcon: Icon(Icons.link)),
          keyboardType: TextInputType.url,
          autofocus: true,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final url = _urlCtrl.text.trim();
              if (url.isNotEmpty && !_imageUrls.contains(url)) {
                setState(() => _imageUrls.add(url));
              }
              Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _addTag() {
    final tag = _tagCtrl.text.trim().toLowerCase().replaceAll(' ', '-');
    if (tag.isNotEmpty && !_tags.contains(tag)) {
      setState(() => _tags.add(tag));
      _tagCtrl.clear();
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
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
        openHours:
            _hoursCtrl.text.trim().isEmpty ? null : _hoursCtrl.text.trim(),
        priceRange: _priceRange,
        imageUrls: _imageUrls,
        localImagePaths: _localImagePaths,
        tags: _tags,
        addedBy: _auth.currentUser?.id,
        isApproved: _auth.isAdmin,
        createdAt: widget.existing?.createdAt ?? DateTime.now(),
      );

      if (widget.existing != null) {
        await _db.updateSpot(spot);
      } else {
        await _db.createSpot(spot);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_auth.isAdmin
                ? 'Spot added! ✅'
                : 'Spot submitted! Admin will review it soon 👍'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final allImages = [..._localImagePaths, ..._imageUrls];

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
              color: AppColors.surfaceAlt,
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
          padding: const EdgeInsets.all(18),
          children: [
            // Pending notice for non-admins
            if (!_auth.isAdmin) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                ),
                child: Row(children: [
                  const Icon(Icons.info_outline,
                      color: AppColors.primary, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Your spot will be reviewed by an admin before going live.',
                      style: GoogleFonts.poppins(
                          fontSize: 12.5, color: AppColors.primary),
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 18),
            ],

            _Section('Basic Info'),
            _label('Spot Name *'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _nameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration:
                  const InputDecoration(hintText: 'e.g. HubSpot Cafe'),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Name is required' : null,
            ),
            const SizedBox(height: 14),
            _label('Description *'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _descCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                  hintText:
                      'What makes this spot great for studying?'),
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Description is required'
                  : null,
            ),
            const SizedBox(height: 14),
            _label('Address *'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _addressCtrl,
              decoration: const InputDecoration(
                hintText: 'e.g. Near Gate 3, BartMall, Angeles City',
                prefixIcon: Icon(Icons.location_on_outlined, size: 18),
              ),
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Address is required'
                  : null,
            ),
            const SizedBox(height: 14),
            _label('Category'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _categories.map((c) {
                final sel = c == _category;
                return GestureDetector(
                  onTap: () => setState(() => _category = c),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 9),
                    decoration: BoxDecoration(
                      color: sel ? AppColors.primary : AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color:
                            sel ? AppColors.primary : AppColors.border,
                      ),
                    ),
                    child: Text(c,
                        style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: sel
                                ? Colors.white
                                : AppColors.textSecondary,
                            fontWeight: sel
                                ? FontWeight.w600
                                : FontWeight.w400)),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 22),
            _Section('Amenities'),
            _SwitchTile(
              icon: Icons.wifi,
              title: 'WiFi Available',
              value: _wifi,
              onChanged: (v) => setState(() => _wifi = v),
            ),
            if (_wifi) ...[
              const SizedBox(height: 10),
              _label('WiFi Speed'),
              const SizedBox(height: 8),
              _SegRow(_wifiSpeeds, _wifiSpeed,
                  (v) => setState(() => _wifiSpeed = v)),
            ],
            const SizedBox(height: 10),
            _SwitchTile(
              icon: Icons.electrical_services,
              title: 'Power Outlets Available',
              value: _powerOutlets,
              onChanged: (v) => setState(() => _powerOutlets = v),
            ),

            const SizedBox(height: 22),
            _Section('Environment'),
            _label('Noise Level'),
            const SizedBox(height: 8),
            _SegRow(_noiseLevels, _noiseLevel,
                (v) => setState(() => _noiseLevel = v)),
            const SizedBox(height: 14),
            _label('Price Range'),
            const SizedBox(height: 8),
            _SegRow(_priceRanges, _priceRange,
                (v) => setState(() => _priceRange = v)),
            const SizedBox(height: 14),
            _label('Open Hours'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _hoursCtrl,
              decoration: const InputDecoration(
                hintText: 'e.g. 8:00 AM - 10:00 PM or 24/7',
                prefixIcon: Icon(Icons.access_time_outlined, size: 18),
              ),
            ),

            const SizedBox(height: 22),
            _Section('Photos'),
            // Image grid / add button
            if (allImages.isNotEmpty) ...[
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 1,
                ),
                itemCount: allImages.length + 1,
                itemBuilder: (_, i) {
                  if (i == allImages.length) {
                    // Add more button
                    return GestureDetector(
                      onTap: _showImageSourceSheet,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.surfaceAlt,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: AppColors.border,
                              style: BorderStyle.solid),
                        ),
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_photo_alternate_outlined,
                                color: AppColors.primary, size: 28),
                            SizedBox(height: 4),
                            Text('Add',
                                style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.primary)),
                          ],
                        ),
                      ),
                    );
                  }
                  final path = allImages[i];
                  final isLocal = !path.startsWith('http');
                  return Stack(children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: isLocal
                          ? Image.file(File(path),
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: double.infinity,
                              errorBuilder: (_, __, ___) =>
                                  _imgPlaceholder())
                          : Image.network(path,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: double.infinity,
                              errorBuilder: (_, __, ___) =>
                                  _imgPlaceholder()),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: GestureDetector(
                        onTap: () => setState(() {
                          if (isLocal) {
                            _localImagePaths.remove(path);
                          } else {
                            _imageUrls.remove(path);
                          }
                        }),
                        child: Container(
                          width: 22,
                          height: 22,
                          decoration: const BoxDecoration(
                              color: AppColors.error,
                              shape: BoxShape.circle),
                          child: const Icon(Icons.close,
                              size: 13, color: Colors.white),
                        ),
                      ),
                    ),
                    // Local badge
                    if (isLocal)
                      Positioned(
                        bottom: 4,
                        left: 4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 5, vertical: 2),
                          decoration: BoxDecoration(
                              color: AppColors.success,
                              borderRadius: BorderRadius.circular(4)),
                          child: const Text('Local',
                              style: TextStyle(
                                  fontSize: 9,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600)),
                        ),
                      ),
                  ]);
                },
              ),
              const SizedBox(height: 10),
            ] else ...[
              GestureDetector(
                onTap: _showImageSourceSheet,
                child: Container(
                  height: 110,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.add_photo_alternate_outlined,
                          color: AppColors.primary, size: 32),
                      const SizedBox(height: 8),
                      Text('Add Photos',
                          style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: AppColors.primary,
                              fontWeight: FontWeight.w500)),
                      Text('Gallery, camera, or URL',
                          style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: AppColors.textSecondary)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],

            const SizedBox(height: 22),
            _Section('Tags'),
            Row(children: [
              Expanded(
                child: TextField(
                  controller: _tagCtrl,
                  decoration: const InputDecoration(
                    hintText: 'e.g. quiet, fast-wifi, 24-7',
                    prefixIcon: Icon(Icons.tag, size: 18),
                  ),
                  onSubmitted: (_) => _addTag(),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _addTag,
                style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14)),
                child: const Icon(Icons.add, size: 18),
              ),
            ]),
            if (_tags.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: _tags
                    .map((tag) => Chip(
                          label: Text('#$tag',
                              style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: AppColors.primary)),
                          backgroundColor:
                              AppColors.primary.withOpacity(0.08),
                          side: BorderSide(
                              color:
                                  AppColors.primary.withOpacity(0.2)),
                          deleteIcon: const Icon(Icons.close,
                              size: 14, color: AppColors.primary),
                          onDeleted: () =>
                              setState(() => _tags.remove(tag)),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 4),
                        ))
                    .toList(),
              ),
            ],

            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _submit,
                child: _loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : Text(widget.existing != null
                        ? 'Save Changes'
                        : 'Submit Spot'),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _imgPlaceholder() => Container(
        color: AppColors.surfaceAlt,
        child: const Center(
            child: Icon(Icons.broken_image_outlined,
                color: AppColors.textHint, size: 28)),
      );

  Widget _label(String text) => Text(text,
      style: GoogleFonts.poppins(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary));
}

class _Section extends StatelessWidget {
  final String title;
  const _Section(this.title);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(children: [
          Text(title,
              style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary)),
          const SizedBox(width: 12),
          const Expanded(child: Divider()),
        ]),
      );
}

class _SwitchTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _SwitchTile(
      {required this.icon,
      required this.title,
      required this.value,
      required this.onChanged});

  @override
  Widget build(BuildContext context) => Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(children: [
          Icon(icon, size: 18, color: AppColors.textSecondary),
          const SizedBox(width: 10),
          Text(title,
              style: GoogleFonts.poppins(
                  fontSize: 14, color: AppColors.textPrimary)),
          const Spacer(),
          Switch(
              value: value,
              onChanged: onChanged,
              activeColor: AppColors.primary),
        ]),
      );
}

class _SegRow extends StatelessWidget {
  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelected;
  const _SegRow(this.options, this.selected, this.onSelected);

  @override
  Widget build(BuildContext context) => Row(
        children: options.map((o) {
          final sel = o == selected;
          return Expanded(
            child: GestureDetector(
              onTap: () => onSelected(o),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                margin: const EdgeInsets.symmetric(horizontal: 2),
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color:
                      sel ? AppColors.primary : AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: sel
                        ? AppColors.primary
                        : AppColors.border,
                  ),
                ),
                child: Center(
                  child: Text(o,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: sel
                            ? Colors.white
                            : AppColors.textSecondary,
                        fontWeight: sel
                            ? FontWeight.w600
                            : FontWeight.w400,
                      )),
                ),
              ),
            ),
          );
        }).toList(),
      );
}
