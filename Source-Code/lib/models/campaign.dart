import '../core/constants.dart';

class Campaign {
  const Campaign({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.goalAmount,
    required this.startDate,
    required this.endDate,
    this.status = CampaignStatus.active,
    this.isUrgent = false,
  });

  final String id;
  final String title;
  final String description;
  final CampaignCategory category;
  final double goalAmount;
  final DateTime startDate;
  final DateTime endDate;
  final CampaignStatus status;
  final bool isUrgent;

  Campaign copyWith({
    String? id,
    String? title,
    String? description,
    CampaignCategory? category,
    double? goalAmount,
    DateTime? startDate,
    DateTime? endDate,
    CampaignStatus? status,
    bool? isUrgent,
  }) {
    return Campaign(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      goalAmount: goalAmount ?? this.goalAmount,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      status: status ?? this.status,
      isUrgent: isUrgent ?? this.isUrgent,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'category': category.name,
        'goalAmount': goalAmount,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'status': status.name,
        'isUrgent': isUrgent,
      };

  factory Campaign.fromJson(Map<String, dynamic> json) => Campaign(
        id: json['id'] as String,
        title: json['title'] as String,
        description: (json['description'] as String?) ?? '',
        category: CampaignCategory.fromName(json['category'] as String?),
        goalAmount: (json['goalAmount'] as num?)?.toDouble() ?? 1000,
        startDate: DateTime.tryParse((json['startDate'] as String?) ?? '') ?? DateTime.now(),
        endDate: DateTime.tryParse((json['endDate'] as String?) ?? '') ??
            DateTime.now().add(const Duration(days: 30)),
        status: CampaignStatus.fromName(json['status'] as String?),
        isUrgent: (json['isUrgent'] as bool?) ?? false,
      );
}
