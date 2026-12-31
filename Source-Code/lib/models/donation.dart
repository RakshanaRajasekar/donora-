import '../core/constants.dart';

class Donation {
  const Donation({
    required this.id,
    required this.receiptNumber,
    required this.donorId,
    required this.campaignId,
    required this.amount,
    required this.date,
    required this.paymentMethod,
    this.status = DonationStatus.completed,
    this.frequency = DonationFrequency.oneTime,
    this.isAnonymous = false,
    this.referenceCode = '',
    this.notes = '',
  });

  final String id;
  final String receiptNumber;
  final String donorId;
  final String campaignId;
  final double amount;
  final DateTime date;
  final PaymentMethod paymentMethod;
  final DonationStatus status;
  final DonationFrequency frequency;
  final bool isAnonymous;
  final String referenceCode;
  final String notes;

  bool get isRecurring => frequency != DonationFrequency.oneTime;

  Donation copyWith({
    String? id,
    String? receiptNumber,
    String? donorId,
    String? campaignId,
    double? amount,
    DateTime? date,
    PaymentMethod? paymentMethod,
    DonationStatus? status,
    DonationFrequency? frequency,
    bool? isAnonymous,
    String? referenceCode,
    String? notes,
  }) {
    return Donation(
      id: id ?? this.id,
      receiptNumber: receiptNumber ?? this.receiptNumber,
      donorId: donorId ?? this.donorId,
      campaignId: campaignId ?? this.campaignId,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      status: status ?? this.status,
      frequency: frequency ?? this.frequency,
      isAnonymous: isAnonymous ?? this.isAnonymous,
      referenceCode: referenceCode ?? this.referenceCode,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'receiptNumber': receiptNumber,
        'donorId': donorId,
        'campaignId': campaignId,
        'amount': amount,
        'date': date.toIso8601String(),
        'paymentMethod': paymentMethod.name,
        'status': status.name,
        'frequency': frequency.name,
        'isAnonymous': isAnonymous,
        'referenceCode': referenceCode,
        'notes': notes,
      };

  factory Donation.fromJson(Map<String, dynamic> json) => Donation(
        id: json['id'] as String,
        receiptNumber: (json['receiptNumber'] as String?) ?? 'DNR-0000',
        donorId: json['donorId'] as String,
        campaignId: json['campaignId'] as String,
        amount: (json['amount'] as num?)?.toDouble() ?? 0,
        date: DateTime.tryParse((json['date'] as String?) ?? '') ?? DateTime.now(),
        paymentMethod: PaymentMethod.fromName(json['paymentMethod'] as String?),
        status: DonationStatus.fromName(json['status'] as String?),
        frequency: DonationFrequency.fromName(json['frequency'] as String?),
        isAnonymous: (json['isAnonymous'] as bool?) ?? false,
        referenceCode: (json['referenceCode'] as String?) ?? '',
        notes: (json['notes'] as String?) ?? '',
      );
}
