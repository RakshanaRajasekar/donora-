import '../core/constants.dart';

class DonationConnection {
  const DonationConnection({
    required this.id,
    required this.itemTitle,
    required this.donorName,
    required this.receiverName,
    required this.message,
    required this.location,
    required this.category,
    required this.createdAt,
    this.contactPhone = '',
    this.status = ConnectionStatus.pending,
    this.isFromDonor = false,
  });

  final String id;
  final String itemTitle;
  final String donorName;
  final String receiverName;
  final String message;
  final String location;
  final CampaignCategory category;
  final DateTime createdAt;
  final String contactPhone;
  final ConnectionStatus status;
  final bool isFromDonor;

  DonationConnection copyWith({
    String? id,
    String? itemTitle,
    String? donorName,
    String? receiverName,
    String? message,
    String? location,
    CampaignCategory? category,
    DateTime? createdAt,
    String? contactPhone,
    ConnectionStatus? status,
    bool? isFromDonor,
  }) {
    return DonationConnection(
      id: id ?? this.id,
      itemTitle: itemTitle ?? this.itemTitle,
      donorName: donorName ?? this.donorName,
      receiverName: receiverName ?? this.receiverName,
      message: message ?? this.message,
      location: location ?? this.location,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      contactPhone: contactPhone ?? this.contactPhone,
      status: status ?? this.status,
      isFromDonor: isFromDonor ?? this.isFromDonor,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'itemTitle': itemTitle,
        'donorName': donorName,
        'receiverName': receiverName,
        'message': message,
        'location': location,
        'category': category.name,
        'createdAt': createdAt.toIso8601String(),
        'contactPhone': contactPhone,
        'status': status.name,
        'isFromDonor': isFromDonor,
      };

  factory DonationConnection.fromJson(Map<String, dynamic> json) =>
      DonationConnection(
        id: json['id'] as String,
        itemTitle: (json['itemTitle'] as String?) ?? '',
        donorName: (json['donorName'] as String?) ?? 'Donor',
        receiverName: (json['receiverName'] as String?) ?? 'Receiver',
        message: (json['message'] as String?) ?? '',
        location: (json['location'] as String?) ?? '',
        category: CampaignCategory.fromName(json['category'] as String?),
        createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
            DateTime.now(),
        contactPhone: (json['contactPhone'] as String?) ?? '',
        status: ConnectionStatus.fromName(json['status'] as String?),
        isFromDonor: (json['isFromDonor'] as bool?) ?? false,
      );
}
