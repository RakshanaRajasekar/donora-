import 'package:material_ui/material_ui.dart';

class AppSettings {
  const AppSettings({
    this.organizationName = 'Donora Foundation',
    this.organizationEmail = 'care@donora.org',
    this.taxRegistrationId = '80G-DNR-2026-4812',
    this.currencyCode = 'USD',
    this.monthlyGoal = 10000,
    this.themeMode = ThemeMode.system,
    this.projectAmountPaid = 0,
    this.projectPaymentStatus = 'Free / Academic',
    this.projectPaymentNote = '',
  });

  final String organizationName;
  final String organizationEmail;
  final String taxRegistrationId;
  final String currencyCode;
  final double monthlyGoal;
  final ThemeMode themeMode;
  final double projectAmountPaid;
  final String projectPaymentStatus;
  final String projectPaymentNote;

  AppSettings copyWith({
    String? organizationName,
    String? organizationEmail,
    String? taxRegistrationId,
    String? currencyCode,
    double? monthlyGoal,
    ThemeMode? themeMode,
    double? projectAmountPaid,
    String? projectPaymentStatus,
    String? projectPaymentNote,
  }) {
    return AppSettings(
      organizationName: organizationName ?? this.organizationName,
      organizationEmail: organizationEmail ?? this.organizationEmail,
      taxRegistrationId: taxRegistrationId ?? this.taxRegistrationId,
      currencyCode: currencyCode ?? this.currencyCode,
      monthlyGoal: monthlyGoal ?? this.monthlyGoal,
      themeMode: themeMode ?? this.themeMode,
      projectAmountPaid: projectAmountPaid ?? this.projectAmountPaid,
      projectPaymentStatus: projectPaymentStatus ?? this.projectPaymentStatus,
      projectPaymentNote: projectPaymentNote ?? this.projectPaymentNote,
    );
  }

  Map<String, dynamic> toJson() => {
        'organizationName': organizationName,
        'organizationEmail': organizationEmail,
        'taxRegistrationId': taxRegistrationId,
        'currencyCode': currencyCode,
        'monthlyGoal': monthlyGoal,
        'themeMode': themeMode.name,
        'projectAmountPaid': projectAmountPaid,
        'projectPaymentStatus': projectPaymentStatus,
        'projectPaymentNote': projectPaymentNote,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final modeName = json['themeMode'] as String?;
    final mode = ThemeMode.values.firstWhere(
      (m) => m.name == modeName,
      orElse: () => ThemeMode.system,
    );
    return AppSettings(
      organizationName: (json['organizationName'] as String?) ?? 'Donora Foundation',
      organizationEmail: (json['organizationEmail'] as String?) ?? 'care@donora.org',
      taxRegistrationId: (json['taxRegistrationId'] as String?) ?? '80G-DNR-2026-4812',
      currencyCode: (json['currencyCode'] as String?) ?? 'USD',
      monthlyGoal: (json['monthlyGoal'] as num?)?.toDouble() ?? 10000,
      themeMode: mode,
      projectAmountPaid: (json['projectAmountPaid'] as num?)?.toDouble() ?? 0,
      projectPaymentStatus:
          (json['projectPaymentStatus'] as String?) ?? 'Free / Academic',
      projectPaymentNote: (json['projectPaymentNote'] as String?) ?? '',
    );
  }
}
