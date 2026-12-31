import '../core/constants.dart';

class DonationTracking {
  const DonationTracking({
    required this.id,
    required this.trackingCode,
    required this.itemTitle,
    required this.donorName,
    required this.receiverName,
    required this.quantitySummary,
    required this.location,
    required this.category,
    required this.status,
    required this.updatedAt,
    this.notes = '',
  });

  final String id;
  final String trackingCode;
  final String itemTitle;
  final String donorName;
  final String receiverName;
  final String quantitySummary;
  final String location;
  final CampaignCategory category;
  final TrackingStatus status;
  final DateTime updatedAt;
  final String notes;

  DonationTracking copyWith({
    String? id,
    String? trackingCode,
    String? itemTitle,
    String? donorName,
    String? receiverName,
    String? quantitySummary,
    String? location,
    CampaignCategory? category,
    TrackingStatus? status,
    DateTime? updatedAt,
    String? notes,
  }) {
    return DonationTracking(
      id: id ?? this.id,
      trackingCode: trackingCode ?? this.trackingCode,
      itemTitle: itemTitle ?? this.itemTitle,
      donorName: donorName ?? this.donorName,
      receiverName: receiverName ?? this.receiverName,
      quantitySummary: quantitySummary ?? this.quantitySummary,
      location: location ?? this.location,
      category: category ?? this.category,
      status: status ?? this.status,
      updatedAt: updatedAt ?? this.updatedAt,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'trackingCode': trackingCode,
        'itemTitle': itemTitle,
        'donorName': donorName,
        'receiverName': receiverName,
        'quantitySummary': quantitySummary,
        'location': location,
        'category': category.name,
        'status': status.name,
        'updatedAt': updatedAt.toIso8601String(),
        'notes': notes,
      };

  factory DonationTracking.fromJson(Map<String, dynamic> json) =>
      DonationTracking(
        id: json['id'] as String,
        trackingCode: (json['trackingCode'] as String?) ?? 'TRK-0000',
        itemTitle: (json['itemTitle'] as String?) ?? '',
        donorName: (json['donorName'] as String?) ?? 'Donor',
        receiverName: (json['receiverName'] as String?) ?? 'Receiver',
        quantitySummary: (json['quantitySummary'] as String?) ?? '1 item',
        location: (json['location'] as String?) ?? '',
        category: CampaignCategory.fromName(json['category'] as String?),
        status: TrackingStatus.fromName(json['status'] as String?),
        updatedAt: DateTime.tryParse((json['updatedAt'] as String?) ?? '') ??
            DateTime.now(),
        notes: (json['notes'] as String?) ?? '',
      );
}
