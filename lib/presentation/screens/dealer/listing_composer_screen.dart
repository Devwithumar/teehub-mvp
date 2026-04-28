import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/colors.dart';
import '../../../core/constants/text_styles.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/car_listing.dart';
import '../../../data/models/dealership_profile.dart';
import '../../../data/services/listing_media_service.dart';
import '../../../data/services/listing_service.dart';
import '../../widgets/forms/country_phone_field.dart';

class ListingComposerScreen extends StatefulWidget {
  final DealershipProfile dealership;
  final CarListing? existing;

  const ListingComposerScreen({
    super.key,
    required this.dealership,
    this.existing,
  });

  @override
  State<ListingComposerScreen> createState() => _ListingComposerScreenState();
}

class _ListingComposerScreenState extends State<ListingComposerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();
  final _listingService = ListingService();
  final _mediaService = ListingMediaService();

  late final TextEditingController _nameController;
  late final TextEditingController _makeController;
  late final TextEditingController _modelController;
  late final TextEditingController _yearController;
  late final TextEditingController _priceController;
  late final TextEditingController _mileageController;
  late final TextEditingController _locationController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _featureHighlightsController;
  late final TextEditingController _phoneController;
  late final TextEditingController _whatsappController;
  late final TextEditingController _emailController;

  String _bodyType = 'SUV';
  String _fuelType = 'Petrol';
  String _transmission = 'Automatic';
  String _trimLevel = 'SE';
  String _optionPackage = 'Full option';
  String _engineHealth = 'Excellent';
  String _conditionGrade = 'Clean';
  String _drivetrain = '2WD';

  bool _isFeatured = false;
  bool _published = true;
  bool _isSaving = false;
  double _uploadProgress = 0;

  List<String> _existingImageUrls = <String>[];
  final List<XFile> _newImages = <XFile>[];

  bool get _isEditMode => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _makeController = TextEditingController(text: existing?.make ?? '');
    _modelController = TextEditingController(text: existing?.model ?? '');
    _yearController = TextEditingController(
      text: (existing?.year ?? DateTime.now().year).toString(),
    );
    _priceController = TextEditingController(
      text: existing == null ? '' : existing.priceNgn.toStringAsFixed(0),
    );
    _mileageController = TextEditingController(
      text: existing == null ? '' : existing.mileageKm.toString(),
    );
    _locationController = TextEditingController(
      text: existing?.location ?? widget.dealership.locationLabel,
    );
    _descriptionController =
        TextEditingController(text: existing?.description ?? '');
    _featureHighlightsController = TextEditingController(
      text: (existing?.featureHighlights ?? const <String>[]).join(', '),
    );
    _phoneController = TextEditingController(
      text: existing?.phone ?? widget.dealership.phone,
    );
    _whatsappController = TextEditingController(
      text: existing?.whatsapp ?? widget.dealership.whatsapp,
    );
    _emailController = TextEditingController(
      text: existing?.email ?? widget.dealership.email,
    );

    _bodyType = existing?.bodyType ?? _bodyType;
    _fuelType = existing?.fuelType ?? _fuelType;
    _transmission = existing?.transmission ?? _transmission;
    _trimLevel = existing?.trimLevel ?? _trimLevel;
    _optionPackage = existing?.optionPackage ?? _optionPackage;
    _engineHealth = existing?.engineHealth ?? _engineHealth;
    _conditionGrade = existing?.conditionGrade ?? _conditionGrade;
    _drivetrain = existing?.drivetrain ?? _drivetrain;
    _isFeatured = existing?.isFeatured ?? false;
    _published = existing?.published ?? true;
    _existingImageUrls =
        List<String>.from(existing?.imageUrls ?? const <String>[]);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _makeController.dispose();
    _modelController.dispose();
    _yearController.dispose();
    _priceController.dispose();
    _mileageController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    _featureHighlightsController.dispose();
    _phoneController.dispose();
    _whatsappController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final picked = await _picker.pickMultiImage(
      imageQuality: 84,
      maxWidth: 1800,
      maxHeight: 1800,
    );
    if (picked.isEmpty) return;
    setState(() => _newImages.addAll(picked));
  }

  Future<void> _saveListing() async {
    if (_formKey.currentState?.validate() != true) return;
    if (_existingImageUrls.isEmpty && _newImages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one vehicle photo.')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
      _uploadProgress = 0;
    });

    try {
      final listingId = widget.existing?.id ?? _listingService.newListingId();
      final uploadedUrls = await _mediaService.uploadListingImages(
        dealershipId: widget.dealership.id,
        listingId: listingId,
        files: _newImages,
        onProgress: (progress) {
          if (!mounted) return;
          setState(() => _uploadProgress = progress);
        },
      );

      final imageUrls = <String>[
        ..._existingImageUrls,
        ...uploadedUrls,
      ];

      final parsedHighlights = _featureHighlightsController.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      final listing = CarListing(
        id: listingId,
        dealershipId: widget.dealership.id,
        dealershipName: widget.dealership.name,
        name: _nameController.text.trim(),
        make: _makeController.text.trim(),
        model: _modelController.text.trim(),
        year: int.parse(_yearController.text.trim()),
        priceNgn: double.parse(_priceController.text.trim()),
        mileageKm: int.parse(_mileageController.text.trim()),
        location: _locationController.text.trim(),
        bodyType: _bodyType,
        fuelType: _fuelType,
        transmission: _transmission,
        trimLevel: _trimLevel,
        optionPackage: _optionPackage,
        engineHealth: _engineHealth,
        conditionGrade: _conditionGrade,
        drivetrain: _drivetrain,
        description: _descriptionController.text.trim(),
        featureHighlights: parsedHighlights,
        imageUrls: imageUrls,
        phone: _phoneController.text.trim(),
        whatsapp: _whatsappController.text.trim(),
        email: _emailController.text.trim(),
        isFeatured: _isFeatured,
        published: _published,
        priceConfidence: _estimatePriceConfidence(
          mileageKm: int.parse(_mileageController.text.trim()),
          engineHealth: _engineHealth,
          conditionGrade: _conditionGrade,
        ),
        verificationLevel: widget.dealership.isVerified
            ? VerificationLevel.dealerVerified
            : VerificationLevel.none,
      );

      await _listingService.upsertListing(listing);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to save listing: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  double _estimatePriceConfidence({
    required int mileageKm,
    required String engineHealth,
    required String conditionGrade,
  }) {
    var base = 0.55;
    if (engineHealth == 'Excellent') base += 0.2;
    if (engineHealth == 'Good') base += 0.1;
    if (conditionGrade == 'Mint') base += 0.15;
    if (conditionGrade == 'Clean') base += 0.08;
    if (mileageKm < 30000) base += 0.1;
    if (mileageKm > 120000) base -= 0.15;
    if (base < 0.2) return 0.2;
    if (base > 0.98) return 0.98;
    return base;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PremiumMinimalistColors.lightGray,
      appBar: AppBar(
        title: Text(_isEditMode ? 'Edit vehicle listing' : 'Post a vehicle'),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _saveListing,
            child: Text(
              _isSaving ? 'Saving...' : 'Publish',
              style: AppTextStyles.bodyLarge.copyWith(color: Colors.white),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildHeroCard().animate().fadeIn(duration: 280.ms),
              const SizedBox(height: 12),
              _buildPhotoSection()
                  .animate(delay: 40.ms)
                  .fadeIn(duration: 260.ms),
              const SizedBox(height: 12),
              _buildCoreDetailsSection()
                  .animate(delay: 80.ms)
                  .fadeIn(duration: 260.ms),
              const SizedBox(height: 12),
              _buildSpecsSection()
                  .animate(delay: 120.ms)
                  .fadeIn(duration: 260.ms),
              const SizedBox(height: 12),
              _buildConditionSection()
                  .animate(delay: 160.ms)
                  .fadeIn(duration: 260.ms),
              const SizedBox(height: 12),
              _buildContactSection()
                  .animate(delay: 200.ms)
                  .fadeIn(duration: 260.ms),
              const SizedBox(height: 18),
              if (_isSaving && _newImages.isNotEmpty) ...[
                LinearProgressIndicator(value: _uploadProgress),
                const SizedBox(height: 8),
                Text(
                  'Uploading photos ${(100 * _uploadProgress).toStringAsFixed(0)}%',
                  style: AppTextStyles.caption,
                ),
                const SizedBox(height: 12),
              ],
              SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : _saveListing,
                  icon: const Icon(Icons.cloud_upload_outlined),
                  label: Text(_isEditMode ? 'Update listing' : 'Post vehicle'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          colors: [Color(0xFF102D53), Color(0xFF0D1E33)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dealer listing composer',
            style: AppTextStyles.h3.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text(
            'Upload photos, add full specs, and publish a trusted listing with direct buyer contact.',
            style: AppTextStyles.body.copyWith(
              color: Colors.white.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoSection() {
    return _sectionCard(
      title: 'Vehicle photos',
      subtitle: 'Add clear front, rear, interior, and engine bay photos.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OutlinedButton.icon(
            onPressed: _pickImages,
            icon: const Icon(Icons.photo_library_outlined),
            label: const Text('Add photos'),
          ),
          const SizedBox(height: 10),
          if (_existingImageUrls.isEmpty && _newImages.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: const Color(0xFFF8FAFF),
              ),
              child: const Text('No images selected yet.'),
            )
          else
            SizedBox(
              height: 110,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  ..._existingImageUrls.asMap().entries.map(
                        (entry) => _networkImageTile(entry.key, entry.value),
                      ),
                  ..._newImages.asMap().entries.map(
                        (entry) => _pickedImageTile(entry.key, entry.value),
                      ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _networkImageTile(int index, String url) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.network(
              url,
              width: 120,
              height: 110,
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: InkWell(
              onTap: () {
                setState(() => _existingImageUrls.removeAt(index));
              },
              child: const CircleAvatar(
                radius: 12,
                backgroundColor: Colors.black54,
                child: Icon(Icons.close, size: 14, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pickedImageTile(int index, XFile file) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Stack(
        children: [
          FutureBuilder<Uint8List>(
            future: file.readAsBytes(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return Container(
                  width: 120,
                  height: 110,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Center(
                      child: CircularProgressIndicator(strokeWidth: 2)),
                );
              }
              return ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.memory(
                  snapshot.data!,
                  width: 120,
                  height: 110,
                  fit: BoxFit.cover,
                ),
              );
            },
          ),
          Positioned(
            top: 4,
            right: 4,
            child: InkWell(
              onTap: () {
                setState(() => _newImages.removeAt(index));
              },
              child: const CircleAvatar(
                radius: 12,
                backgroundColor: Colors.black54,
                child: Icon(Icons.close, size: 14, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCoreDetailsSection() {
    return _sectionCard(
      title: 'Core details',
      subtitle: 'Primary listing information buyers see first.',
      child: Column(
        children: [
          _textField(
              _nameController, 'Listing title (e.g., Toyota Camry 2020 LE)'),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _textField(_makeController, 'Make')),
              const SizedBox(width: 10),
              Expanded(child: _textField(_modelController, 'Model')),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _textField(
                  _yearController,
                  'Year',
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Required';
                    }
                    final parsed = int.tryParse(value.trim());
                    if (parsed == null) return 'Invalid year';
                    final currentYear = DateTime.now().year + 1;
                    if (parsed < 1980 || parsed > currentYear) {
                      return 'Use 1980-$currentYear';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _dropdownField<String>(
                  label: 'Trim / Variant',
                  value: _trimLevel,
                  items: const [
                    'SE',
                    'LE',
                    'XLE',
                    'Sport',
                    'Limited',
                    'Standard'
                  ],
                  onChanged: (value) => setState(() => _trimLevel = value),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _dropdownField<String>(
            label: 'Option package',
            value: _optionPackage,
            items: const ['Full option', 'Mid option', 'Base'],
            onChanged: (value) => setState(() => _optionPackage = value),
          ),
          const SizedBox(height: 10),
          _textField(_locationController, 'Location (city, state)'),
        ],
      ),
    );
  }

  Widget _buildSpecsSection() {
    return _sectionCard(
      title: 'Pricing and specs',
      subtitle: 'Complete specifications help conversion and trust.',
      child: Column(
        children: [
          _textField(
            _priceController,
            'Price (NGN)',
            keyboardType: TextInputType.number,
            helperText: _priceController.text.trim().isEmpty
                ? null
                : CurrencyFormatter.naira(
                    double.tryParse(_priceController.text.trim()) ?? 0,
                  ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) return 'Required';
              final parsed = double.tryParse(value.trim());
              if (parsed == null) return 'Enter a valid amount';
              if (parsed <= 0) return 'Price must be greater than zero';
              return null;
            },
          ),
          const SizedBox(height: 10),
          _textField(
            _mileageController,
            'Mileage (km)',
            keyboardType: TextInputType.number,
            validator: (value) {
              if (value == null || value.trim().isEmpty) return 'Required';
              final parsed = int.tryParse(value.trim());
              if (parsed == null) return 'Enter a valid mileage';
              if (parsed < 0) return 'Mileage cannot be negative';
              return null;
            },
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _dropdownField<String>(
                  label: 'Body type',
                  value: _bodyType,
                  items: const [
                    'SUV',
                    'Sedan',
                    'Truck',
                    'Coupe',
                    'Hatchback',
                    'Convertible',
                    'Van',
                  ],
                  onChanged: (value) => setState(() => _bodyType = value),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _dropdownField<String>(
                  label: 'Fuel type',
                  value: _fuelType,
                  items: const ['Petrol', 'Diesel', 'Hybrid', 'Electric'],
                  onChanged: (value) => setState(() => _fuelType = value),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _dropdownField<String>(
                  label: 'Transmission',
                  value: _transmission,
                  items: const ['Automatic', 'Manual', 'CVT'],
                  onChanged: (value) => setState(() => _transmission = value),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _dropdownField<String>(
                  label: 'Drivetrain',
                  value: _drivetrain,
                  items: const ['2WD', '4WD', 'AWD'],
                  onChanged: (value) => setState(() => _drivetrain = value),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildConditionSection() {
    return _sectionCard(
      title: 'Condition and confidence',
      subtitle: 'Add condition details buyers use to evaluate value.',
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _dropdownField<String>(
                  label: 'Engine health',
                  value: _engineHealth,
                  items: const ['Excellent', 'Good', 'Fair'],
                  onChanged: (value) => setState(() => _engineHealth = value),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _dropdownField<String>(
                  label: 'Condition grade',
                  value: _conditionGrade,
                  items: const ['Mint', 'Clean', 'Average'],
                  onChanged: (value) => setState(() => _conditionGrade = value),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _textField(
            _featureHighlightsController,
            'Feature highlights (comma-separated)',
            helperText: 'Example: Panoramic roof, Reverse camera, Push start',
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: _descriptionController,
            minLines: 3,
            maxLines: 5,
            validator: (value) => (value == null || value.trim().isEmpty)
                ? 'Description is required'
                : null,
            decoration: const InputDecoration(
              labelText: 'Condition notes / description',
            ),
          ),
          const SizedBox(height: 10),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _published,
            onChanged: (value) => setState(() => _published = value),
            title: const Text('Published'),
            subtitle: const Text('Unpublished listings are hidden from buyers'),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _isFeatured,
            onChanged: (value) => setState(() => _isFeatured = value),
            title: const Text('Feature this listing'),
            subtitle:
                const Text('Available for dealerships on active paid tiers'),
          ),
        ],
      ),
    );
  }

  Widget _buildContactSection() {
    return _sectionCard(
      title: 'Dealer contact channels',
      subtitle: 'These are shown in the listing catalogue bar.',
      child: Column(
        children: [
          CountryPhoneField(
            label: 'Phone number',
            initialValue: _phoneController.text,
            onChanged: (value) => _phoneController.text = value,
          ),
          const SizedBox(height: 10),
          CountryPhoneField(
            label: 'WhatsApp number',
            initialValue: _whatsappController.text,
            onChanged: (value) => _whatsappController.text = value,
            required: false,
            helperText: 'Optional',
          ),
          const SizedBox(height: 10),
          _textField(
            _emailController,
            'Contact email',
            keyboardType: TextInputType.emailAddress,
          ),
        ],
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    required String subtitle,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: AppTextStyles.bodyLarge
                  .copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(subtitle, style: AppTextStyles.caption),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _textField(
    TextEditingController controller,
    String label, {
    String? helperText,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator ??
          (value) =>
              (value == null || value.trim().isEmpty) ? 'Required' : null,
      onChanged: (_) {
        if (controller == _priceController) {
          setState(() {});
        }
      },
      decoration: InputDecoration(
        labelText: label,
        helperText: helperText,
      ),
    );
  }

  Widget _dropdownField<T>({
    required String label,
    required T value,
    required List<T> items,
    required ValueChanged<T> onChanged,
  }) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      items: items
          .map(
            (item) => DropdownMenuItem<T>(
              value: item,
              child: Text(item.toString()),
            ),
          )
          .toList(),
      onChanged: (next) {
        if (next == null) return;
        onChanged(next);
      },
    );
  }
}
