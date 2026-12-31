import 'dart:convert';

import '../core/formatters.dart';
import '../models/app_settings.dart';
import '../models/campaign.dart';
import '../models/donation.dart';
import '../models/donor.dart';

abstract final class ExportService {
  static String buildReceiptText({
    required Donation donation,
    required Donor? donor,
    required Campaign? campaign,
    required AppSettings settings,
  }) {
    final donorName = donation.isAnonymous
        ? 'Anonymous Donor'
        : (donor?.name ?? 'Unknown Donor');
    final amountStr = DonoraFormatters.currency(
      donation.amount,
      currencyCode: settings.currencyCode,
    );
    final lines = <String>[
      '========================================',
      '        ${settings.organizationName.toUpperCase()}',
      '           DONATION RECEIPT',
      '========================================',
      'Receipt No : ${donation.receiptNumber}',
      'Date       : ${DonoraFormatters.shortDate(donation.date)}',
      'Status     : ${donation.status.label}',
      '----------------------------------------',
      'Donor      : $donorName',
      if (!donation.isAnonymous && (donor?.email.isNotEmpty ?? false))
        'Email      : ${donor!.email}',
      'Campaign   : ${campaign?.title ?? 'General Fund'}',
      'Category   : ${campaign?.category.label ?? 'Community'}',
      '----------------------------------------',
      'Amount     : $amountStr',
      'Method     : ${donation.paymentMethod.label}',
      'Frequency  : ${donation.frequency.label}',
      if (donation.referenceCode.isNotEmpty)
        'Reference  : ${donation.referenceCode}',
      if (donation.notes.isNotEmpty) 'Notes      : ${donation.notes}',
      '----------------------------------------',
      'Tax Reg ID : ${settings.taxRegistrationId}',
      'Contact    : ${settings.organizationEmail}',
      '========================================',
      'Thank you for your generous support!',
    ];
    return lines.join('\n');
  }

  static String buildDonationsCsv({
    required List<Donation> donations,
    required Map<String, Donor> donorsById,
    required Map<String, Campaign> campaignsById,
    required String currencyCode,
  }) {
    final rows = <String>[
      [
        'Receipt',
        'Date',
        'Donor',
        'Anonymous',
        'Campaign',
        'Category',
        'Amount',
        'Currency',
        'Method',
        'Frequency',
        'Status',
        'Reference',
        'Notes',
      ].map(DonoraFormatters.csvCell).join(','),
    ];

    for (final donation in donations) {
      final donor = donorsById[donation.donorId];
      final campaign = campaignsById[donation.campaignId];
      rows.add([
        donation.receiptNumber,
        DonoraFormatters.isoDate(donation.date),
        donation.isAnonymous ? 'Anonymous' : (donor?.name ?? 'Unknown'),
        donation.isAnonymous ? 'Yes' : 'No',
        campaign?.title ?? 'General Fund',
        campaign?.category.label ?? 'Community',
        donation.amount.toStringAsFixed(2),
        currencyCode,
        donation.paymentMethod.label,
        donation.frequency.label,
        donation.status.label,
        donation.referenceCode,
        donation.notes,
      ].map(DonoraFormatters.csvCell).join(','));
    }
    return rows.join('\n');
  }

  static String buildJsonBackup({
    required List<Donor> donors,
    required List<Campaign> campaigns,
    required List<Donation> donations,
    required AppSettings settings,
  }) {
    final payload = {
      'app': 'Donora',
      'exportedAt': DateTime.now().toIso8601String(),
      'settings': settings.toJson(),
      'donors': donors.map((d) => d.toJson()).toList(),
      'campaigns': campaigns.map((c) => c.toJson()).toList(),
      'donations': donations.map((d) => d.toJson()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }
}
