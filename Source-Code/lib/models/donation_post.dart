import '../core/constants.dart';

class DonationPhoto {
  const DonationPhoto({
    required this.id,
    required this.label,
    required this.accentHex,
    this.caption = '',
    this.base64Data,
  });

  final String id;
  final String label;
  final int accentHex;
  final String caption;
  final String? base64Data;

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'accentHex': accentHex,
        'caption': caption,
        'base64Data': base64Data,
      };

  factory DonationPhoto.fromJson(Map<String, dynamic> json) => DonationPhoto(
        id: (json['id'] as String?) ?? '',
        label: (json['label'] as String?) ?? 'Item Photo',
        accentHex: (json['accentHex'] as num?)?.toInt() ?? 0xFF0E7C66,
        caption: (json['caption'] as String?) ?? '',
        base64Data: json['base64Data'] as String?,
      );
}

class DonationPost {
  const DonationPost({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.quantity,
    required this.unit,
    required this.condition,
    required this.location,
    this.landmark = '',
    this.contactPhone = '',
    this.postedBy = 'Community Member',
    required this.postedAt,
    this.photos = const [],
    this.status = DonationPostStatus.available,
  });

  final String id;
  final String title;
  final String description;
  final CampaignCategory category;
  final int quantity;
  final String unit;
  final ItemCondition condition;
  final String location;
  final String landmark;
  final String contactPhone;
  final String postedBy;
  final DateTime postedAt;
  final List<DonationPhoto> photos;
  final DonationPostStatus status;

  String get quantitySummary => '$quantity $unit';

  DonationPost copyWith({
    String? id,
    String? title,
    String? description,
    CampaignCategory? category,
    int? quantity,
    String? unit,
    ItemCondition? condition,
    String? location,
    String? landmark,
    String? contactPhone,
    String? postedBy,
    DateTime? postedAt,
    List<DonationPhoto>? photos,
    DonationPostStatus? status,
  }) {
    return DonationPost(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      condition: condition ?? this.condition,
      location: location ?? this.location,
      landmark: landmark ?? this.landmark,
      contactPhone: contactPhone ?? this.contactPhone,
      postedBy: postedBy ?? this.postedBy,
      postedAt: postedAt ?? this.postedAt,
      photos: photos ?? this.photos,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'category': category.name,
        'quantity': quantity,
        'unit': unit,
        'condition': condition.name,
        'location': location,
        'landmark': landmark,
        'contactPhone': contactPhone,
        'postedBy': postedBy,
        'postedAt': postedAt.toIso8601String(),
        'photos': photos.map((p) => p.toJson()).toList(),
        'status': status.name,
      };

  factory DonationPost.fromJson(Map<String, dynamic> json) {
    final rawPhotos = json['photos'];
    final parsedPhotos = rawPhotos is List
        ? rawPhotos
            .whereType<Map<String, dynamic>>()
            .map(DonationPhoto.fromJson)
            .toList()
        : <DonationPhoto>[];

    return DonationPost(
      id: json['id'] as String,
      title: (json['title'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      category: CampaignCategory.fromName(json['category'] as String?),
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      unit: (json['unit'] as String?) ?? 'items',
      condition: ItemCondition.fromName(json['condition'] as String?),
      location: (json['location'] as String?) ?? '',
      landmark: (json['landmark'] as String?) ?? '',
      contactPhone: (json['contactPhone'] as String?) ?? '',
      postedBy: (json['postedBy'] as String?) ?? 'Community Member',
      postedAt: DateTime.tryParse((json['postedAt'] as String?) ?? '') ??
          DateTime.now(),
      photos: parsedPhotos,
      status: DonationPostStatus.fromName(json['status'] as String?),
    );
  }
}
