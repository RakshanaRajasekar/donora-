import '../core/constants.dart';

class Complaint {
  const Complaint({
    required this.id,
    required this.subject,
    required this.description,
    required this.reporterName,
    required this.targetLabel,
    required this.createdAt,
    this.status = ComplaintStatus.open,
    this.resolutionNote = '',
  });

  final String id;
  final String subject;
  final String description;
  final String reporterName;
  final String targetLabel;
  final DateTime createdAt;
  final ComplaintStatus status;
  final String resolutionNote;

  Complaint copyWith({
    String? id,
    String? subject,
    String? description,
    String? reporterName,
    String? targetLabel,
    DateTime? createdAt,
    ComplaintStatus? status,
    String? resolutionNote,
  }) {
    return Complaint(
      id: id ?? this.id,
      subject: subject ?? this.subject,
      description: description ?? this.description,
      reporterName: reporterName ?? this.reporterName,
      targetLabel: targetLabel ?? this.targetLabel,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      resolutionNote: resolutionNote ?? this.resolutionNote,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'subject': subject,
        'description': description,
        'reporterName': reporterName,
        'targetLabel': targetLabel,
        'createdAt': createdAt.toIso8601String(),
        'status': status.name,
        'resolutionNote': resolutionNote,
      };

  factory Complaint.fromJson(Map<String, dynamic> json) => Complaint(
        id: json['id'] as String,
        subject: (json['subject'] as String?) ?? '',
        description: (json['description'] as String?) ?? '',
        reporterName: (json['reporterName'] as String?) ?? 'Community Member',
        targetLabel: (json['targetLabel'] as String?) ?? 'General',
        createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
            DateTime.now(),
        status: ComplaintStatus.fromName(json['status'] as String?),
        resolutionNote: (json['resolutionNote'] as String?) ?? '',
      );
}
