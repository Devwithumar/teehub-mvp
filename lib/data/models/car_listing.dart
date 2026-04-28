import 'package:cloud_firestore/cloud_firestore.dart';

enum VerificationLevel {
  none,
  dealerVerified,
  inspected,
}

extension VerificationLevelX on VerificationLevel {
  String get value {
    switch (this) {
      case VerificationLevel.none:
        return 'none';
      case VerificationLevel.dealerVerified:
        return 'dealer_verified';
      case VerificationLevel.inspected:
        return 'inspected';
    }
  }

  static VerificationLevel fromValue(String? value) {
    switch (value) {
      case 'inspected':
        return VerificationLevel.inspected;
      case 'dealer_verified':
        return VerificationLevel.dealerVerified;
      case 'none':
      default:
        return VerificationLevel.none;
    }
  }
}

class CarListing {
  final String id;
  final String dealershipId;
  final String dealershipName;
  final String name;
  final String make;
  final String model;
  final int year;
  final double priceNgn;
  final int mileageKm;
  final String location;
  final String bodyType;
  final String fuelType;
  final String transmission;
  final String trimLevel;
  final String optionPackage;
  final String engineHealth;
  final String conditionGrade;
  final String drivetrain;
  final String description;
  final List<String> featureHighlights;
  final List<String> imageUrls;
  final String phone;
  final String whatsapp;
  final String email;
  final bool isFeatured;
  final bool published;
  final double distanceKm;
  final double priceConfidence;
  final VerificationLevel verificationLevel;
  final Timestamp? createdAt;
  final Timestamp? updatedAt;

  const CarListing({
    required this.id,
    required this.dealershipId,
    required this.dealershipName,
    required this.name,
    required this.make,
    required this.model,
    required this.year,
    required this.priceNgn,
    required this.mileageKm,
    required this.location,
    required this.bodyType,
    required this.fuelType,
    required this.transmission,
    this.trimLevel = 'Standard',
    this.optionPackage = 'Base',
    this.engineHealth = 'Good',
    this.conditionGrade = 'Clean',
    this.drivetrain = '2WD',
    this.description = '',
    this.featureHighlights = const [],
    required this.imageUrls,
    required this.phone,
    required this.whatsapp,
    required this.email,
    this.isFeatured = false,
    this.published = true,
    this.distanceKm = 0,
    this.priceConfidence = 0.0,
    this.verificationLevel = VerificationLevel.none,
    this.createdAt,
    this.updatedAt,
  });

  String get heroImageUrl => imageUrls.isEmpty ? '' : imageUrls.first;

  bool get isVerified => verificationLevel != VerificationLevel.none;

  CarListing copyWith({
    String? id,
    String? dealershipId,
    String? dealershipName,
    String? name,
    String? make,
    String? model,
    int? year,
    double? priceNgn,
    int? mileageKm,
    String? location,
    String? bodyType,
    String? fuelType,
    String? transmission,
    String? trimLevel,
    String? optionPackage,
    String? engineHealth,
    String? conditionGrade,
    String? drivetrain,
    String? description,
    List<String>? featureHighlights,
    List<String>? imageUrls,
    String? phone,
    String? whatsapp,
    String? email,
    bool? isFeatured,
    bool? published,
    double? distanceKm,
    double? priceConfidence,
    VerificationLevel? verificationLevel,
    Timestamp? createdAt,
    Timestamp? updatedAt,
  }) {
    return CarListing(
      id: id ?? this.id,
      dealershipId: dealershipId ?? this.dealershipId,
      dealershipName: dealershipName ?? this.dealershipName,
      name: name ?? this.name,
      make: make ?? this.make,
      model: model ?? this.model,
      year: year ?? this.year,
      priceNgn: priceNgn ?? this.priceNgn,
      mileageKm: mileageKm ?? this.mileageKm,
      location: location ?? this.location,
      bodyType: bodyType ?? this.bodyType,
      fuelType: fuelType ?? this.fuelType,
      transmission: transmission ?? this.transmission,
      trimLevel: trimLevel ?? this.trimLevel,
      optionPackage: optionPackage ?? this.optionPackage,
      engineHealth: engineHealth ?? this.engineHealth,
      conditionGrade: conditionGrade ?? this.conditionGrade,
      drivetrain: drivetrain ?? this.drivetrain,
      description: description ?? this.description,
      featureHighlights: featureHighlights ?? this.featureHighlights,
      imageUrls: imageUrls ?? this.imageUrls,
      phone: phone ?? this.phone,
      whatsapp: whatsapp ?? this.whatsapp,
      email: email ?? this.email,
      isFeatured: isFeatured ?? this.isFeatured,
      published: published ?? this.published,
      distanceKm: distanceKm ?? this.distanceKm,
      priceConfidence: priceConfidence ?? this.priceConfidence,
      verificationLevel: verificationLevel ?? this.verificationLevel,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'dealershipId': dealershipId,
      'dealershipName': dealershipName,
      'name': name,
      'make': make,
      'model': model,
      'year': year,
      'priceNgn': priceNgn,
      'mileageKm': mileageKm,
      'location': location,
      'bodyType': bodyType,
      'fuelType': fuelType,
      'transmission': transmission,
      'trimLevel': trimLevel,
      'optionPackage': optionPackage,
      'engineHealth': engineHealth,
      'conditionGrade': conditionGrade,
      'drivetrain': drivetrain,
      'description': description,
      'featureHighlights': featureHighlights,
      'imageUrls': imageUrls,
      'phone': phone,
      'whatsapp': whatsapp,
      'email': email,
      'isFeatured': isFeatured,
      'published': published,
      'distanceKm': distanceKm,
      'priceConfidence': priceConfidence,
      'verificationLevel': verificationLevel.value,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  factory CarListing.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final map = doc.data() ?? {};
    return CarListing(
      id: doc.id,
      dealershipId: (map['dealershipId'] as String?) ?? '',
      dealershipName: (map['dealershipName'] as String?) ?? 'Independent Seller',
      name: (map['name'] as String?) ?? '',
      make: (map['make'] as String?) ?? '',
      model: (map['model'] as String?) ?? '',
      year: (map['year'] as num?)?.toInt() ?? 2022,
      priceNgn: (map['priceNgn'] as num?)?.toDouble() ?? 0,
      mileageKm: (map['mileageKm'] as num?)?.toInt() ?? 0,
      location: (map['location'] as String?) ?? 'Lagos, NG',
      bodyType: (map['bodyType'] as String?) ?? 'Sedan',
      fuelType: (map['fuelType'] as String?) ?? 'Petrol',
      transmission: (map['transmission'] as String?) ?? 'Automatic',
      trimLevel: (map['trimLevel'] as String?) ?? 'Standard',
      optionPackage: (map['optionPackage'] as String?) ?? 'Base',
      engineHealth: (map['engineHealth'] as String?) ?? 'Good',
      conditionGrade: (map['conditionGrade'] as String?) ?? 'Clean',
      drivetrain: (map['drivetrain'] as String?) ?? '2WD',
      description: (map['description'] as String?) ?? '',
      featureHighlights: (map['featureHighlights'] as List<dynamic>? ?? [])
          .whereType<String>()
          .toList(),
      imageUrls: (map['imageUrls'] as List<dynamic>? ?? [])
          .whereType<String>()
          .toList(),
      phone: (map['phone'] as String?) ?? '',
      whatsapp: (map['whatsapp'] as String?) ?? '',
      email: (map['email'] as String?) ?? '',
      isFeatured: (map['isFeatured'] as bool?) ?? false,
      published: (map['published'] as bool?) ?? true,
      distanceKm: (map['distanceKm'] as num?)?.toDouble() ?? 0,
      priceConfidence: (map['priceConfidence'] as num?)?.toDouble() ?? 0,
      verificationLevel:
          VerificationLevelX.fromValue(map['verificationLevel'] as String?),
      createdAt: map['createdAt'] as Timestamp?,
      updatedAt: map['updatedAt'] as Timestamp?,
    );
  }
}
