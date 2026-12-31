import '../core/constants.dart';

class DonationRequest {
  const DonationRequest({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.quantity,
    this.fulfilledQuantity = 0,
    required this.unit,
    this.urgency = RequestUrgency.medium,
    required this.location,
    this.landmark = '',
    this.contactPhone = '',
    this.requesterName = 'Community Member',
    required this.neededBy,
    required this.createdAt,
    this.status = DonationRequestStatus.open,
  });

  final String id;
  final String title;
  final String description;
  final CampaignCategory category;
  final int quantity;
  final int fulfilledQuantity;
  final String unit;
  final RequestUrgency urgency;
  final String location;
  final String landmark;
  final String contactPhone;
  final String requesterName;
  final DateTime neededBy;
  final DateTime createdAt;
  final DonationRequestStatus status;

  int get remainingQuantity => (quantity - fulfilledQuantity).clamp(0, quantity);

  double get progress =>
      quantity > 0 ? (fulfilledQuantity / quantity).clamp(0.0, 1.0) : 0.0;

  String get quantitySummary => '$quantity $unit';

  DonationRequest copyWith({
    String? id,
    String? title,
    String? description,
    CampaignCategory? category,
    int? quantity,
    int? fulfilledQuantity,
    String? unit,
    RequestUrgency? urgency,
    String? location,
    String? landmark,
    String? contactPhone,
    String? requesterName,
    DateTime? neededBy,
    DateTime? createdAt,
    DonationRequestStatus? status,
  }) {
    return DonationRequest(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      fulfilledQuantity: fulfilledQuantity ?? this.fulfilledQuantity,
      unit: unit ?? this.unit,
      urgency: urgency ?? this.urgency,
      location: location ?? this.location,
      landmark: landmark ?? this.landmark,
      contactPhone: contactPhone ?? this.contactPhone,
      requesterName: requesterName ?? this.requesterName,
      neededBy: neededBy ?? this.neededBy,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'category': category.name,
        'quantity': quantity,
        'fulfilledQuantity': fulfilledQuantity,
        'unit': unit,
        'urgency': urgency.name,
        'location': location,
        'landmark': landmark,
        'contactPhone': contactPhone,
        'requesterName': requesterName,
        'neededBy': neededBy.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
        'status': status.name,
      };

  factory DonationRequest.fromJson(Map<String, dynamic> json) => DonationRequest(
        id: json['id'] as String,
        title: (json['title'] as String?) ?? '',
        description: (json['description'] as String?) ?? '',
        category: CampaignCategory.fromName(json['category'] as String?),
        quantity: (json['quantity'] as num?)?.toInt() ?? 1,
        fulfilledQuantity: (json['fulfilledQuantity'] as num?)?.toInt() ?? 0,
        unit: (json['unit'] as String?) ?? 'items',
        urgency: RequestUrgency.fromName(json['urgency'] as String?),
        location: (json['location'] as String?) ?? '',
        landmark: (json['landmark'] as String?) ?? '',
        contactPhone: (json['contactPhone'] as String?) ?? '',
        requesterName: (json['requesterName'] as String?) ?? 'Community Member',
        neededBy: DateTime.tryParse((json['neededBy'] as String?) ?? '') ??
            DateTime.now().add(const Duration(days: 14)),
        createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
            DateTime.now(),
        status: DonationRequestStatus.fromName(json['status'] as String?),
      );
}
