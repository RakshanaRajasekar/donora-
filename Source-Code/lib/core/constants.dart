import 'package:material_ui/material_ui.dart';

abstract final class DonoraConstants {
  static const String appName = 'Donora';
  static const String appTagline = 'Track every gift. Amplify every cause.';
  static const String appVersion = '1.0.0';

  static const String storageKeyDonors = 'donora_donors_v1';
  static const String storageKeyCampaigns = 'donora_campaigns_v1';
  static const String storageKeyDonations = 'donora_donations_v1';
  static const String storageKeySettings = 'donora_settings_v1';
  static const String storageKeyUsers = 'donora_users_v1';
  static const String storageKeySession = 'donora_session_v1';
  static const String storageKeyWelcomeSeen = 'donora_has_seen_welcome_v1';
  static const String storageKeyDonationPosts = 'donora_donation_posts_v1';
  static const String storageKeyDonationRequests = 'donora_donation_requests_v1';
  static const String storageKeyConnections = 'donora_connections_v1';
  static const String storageKeyMessages = 'donora_chat_messages_v1';
  static const String storageKeyTrackings = 'donora_trackings_v1';
  static const String storageKeyNotifications = 'donora_notifications_v1';
  static const String storageKeyCommunityActivities = 'donora_community_activities_v1';
  static const String storageKeyComplaints = 'donora_complaints_v1';
}

enum ComplaintStatus {
  open('Open', Color(0xFFC04B56), Icons.report_problem_outlined),
  inReview('In Review', Color(0xFFD9772B), Icons.manage_search_outlined),
  resolved('Resolved', Color(0xFF1F8A5B), Icons.check_circle_outline),
  dismissed('Dismissed', Color(0xFF5D737E), Icons.cancel_outlined);

  const ComplaintStatus(this.label, this.color, this.icon);

  final String label;
  final Color color;
  final IconData icon;

  static ComplaintStatus fromName(String? value) {
    return ComplaintStatus.values.firstWhere(
      (item) => item.name == value,
      orElse: () => ComplaintStatus.open,
    );
  }
}

enum NotificationType {
  newDonation('New Donation', Color(0xFF0E7C66), Icons.volunteer_activism_outlined),
  donationRequest('Donation Request', Color(0xFFD9772B), Icons.campaign_outlined),
  acceptedRequest('Accepted Request', Color(0xFF1F8A5B), Icons.check_circle_outline),
  message('Message', Color(0xFF2C6E9B), Icons.chat_bubble_outline_rounded),
  statusUpdate('Status Update', Color(0xFF6B5B95), Icons.local_shipping_outlined);

  const NotificationType(this.label, this.color, this.icon);

  final String label;
  final Color color;
  final IconData icon;

  static NotificationType fromName(String? value) {
    return NotificationType.values.firstWhere(
      (item) => item.name == value,
      orElse: () => NotificationType.statusUpdate,
    );
  }
}

enum TrackingStatus {
  pending('Pending', Color(0xFFD97706), Icons.schedule_outlined),
  accepted('Accepted', Color(0xFF2C6E9B), Icons.thumb_up_outlined),
  inProgress('In Progress', Color(0xFF6B5B95), Icons.local_shipping_outlined),
  completed('Completed', Color(0xFF1F8A5B), Icons.check_circle_outline),
  cancelled('Cancelled', Color(0xFFC04B56), Icons.cancel_outlined);

  const TrackingStatus(this.label, this.color, this.icon);

  final String label;
  final Color color;
  final IconData icon;

  double get progress => switch (this) {
        TrackingStatus.pending => 0.2,
        TrackingStatus.accepted => 0.45,
        TrackingStatus.inProgress => 0.75,
        TrackingStatus.completed => 1.0,
        TrackingStatus.cancelled => 0.0,
      };

  static TrackingStatus fromName(String? value) {
    return TrackingStatus.values.firstWhere(
      (item) => item.name == value,
      orElse: () => TrackingStatus.pending,
    );
  }
}

enum ConnectionStatus {
  pending('Pending', Color(0xFFD97706)),
  accepted('Accepted', Color(0xFF1F8A5B)),
  rejected('Rejected', Color(0xFFC04B56));

  const ConnectionStatus(this.label, this.color);

  final String label;
  final Color color;

  static ConnectionStatus fromName(String? value) {
    return ConnectionStatus.values.firstWhere(
      (item) => item.name == value,
      orElse: () => ConnectionStatus.pending,
    );
  }
}

enum RequestUrgency {
  low('Low', Color(0xFF5D737E)),
  medium('Medium', Color(0xFF2C6E9B)),
  high('High', Color(0xFFD9772B)),
  critical('Critical', Color(0xFFC04B56));

  const RequestUrgency(this.label, this.color);

  final String label;
  final Color color;

  static RequestUrgency fromName(String? value) {
    return RequestUrgency.values.firstWhere(
      (item) => item.name == value,
      orElse: () => RequestUrgency.medium,
    );
  }
}

enum DonationRequestStatus {
  open('Open'),
  partiallyFulfilled('Partial'),
  fulfilled('Fulfilled');

  const DonationRequestStatus(this.label);

  final String label;

  static DonationRequestStatus fromName(String? value) {
    return DonationRequestStatus.values.firstWhere(
      (item) => item.name == value,
      orElse: () => DonationRequestStatus.open,
    );
  }
}

enum ItemCondition {
  brandNew('New'),
  likeNew('Like New'),
  gentlyUsed('Gently Used'),
  fair('Fair');

  const ItemCondition(this.label);

  final String label;

  static ItemCondition fromName(String? value) {
    return ItemCondition.values.firstWhere(
      (item) => item.name == value,
      orElse: () => ItemCondition.gentlyUsed,
    );
  }
}

enum DonationPostStatus {
  available('Available'),
  claimed('Claimed'),
  completed('Completed');

  const DonationPostStatus(this.label);

  final String label;

  static DonationPostStatus fromName(String? value) {
    return DonationPostStatus.values.firstWhere(
      (item) => item.name == value,
      orElse: () => DonationPostStatus.available,
    );
  }
}

enum AuthMethod {
  email('Email'),
  phone('Phone');

  const AuthMethod(this.label);

  final String label;
}

enum CampaignCategory {
  food('Food', Icons.restaurant_outlined, Color(0xFF0E7C66)),
  clothes('Clothes', Icons.checkroom_outlined, Color(0xFF6B5B95)),
  books('Books', Icons.menu_book_outlined, Color(0xFF2C6E9B)),
  educationalMaterials(
    'Educational Materials',
    Icons.school_outlined,
    Color(0xFF1E88A8),
  ),
  householdItems(
    'Household Items',
    Icons.chair_outlined,
    Color(0xFFD9772B),
  ),
  medicalSupplies(
    'Medical Supplies',
    Icons.medical_services_outlined,
    Color(0xFFC04B56),
  ),
  others('Others', Icons.category_outlined, Color(0xFF5D737E));

  const CampaignCategory(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;

  static CampaignCategory fromName(String? value) {
    return switch (value) {
      'foodWater' => CampaignCategory.food,
      'education' => CampaignCategory.educationalMaterials,
      'healthcare' => CampaignCategory.medicalSupplies,
      'disasterRelief' => CampaignCategory.householdItems,
      'environment' || 'community' => CampaignCategory.others,
      _ => CampaignCategory.values.firstWhere(
          (item) => item.name == value,
          orElse: () => CampaignCategory.others,
        ),
    };
  }
}

enum CampaignStatus {
  active('Active'),
  completed('Completed'),
  paused('Paused');

  const CampaignStatus(this.label);

  final String label;

  static CampaignStatus fromName(String? value) {
    return CampaignStatus.values.firstWhere(
      (item) => item.name == value,
      orElse: () => CampaignStatus.active,
    );
  }
}

enum DonationStatus {
  completed('Completed'),
  pending('Pending'),
  refunded('Refunded');

  const DonationStatus(this.label);

  final String label;

  static DonationStatus fromName(String? value) {
    return DonationStatus.values.firstWhere(
      (item) => item.name == value,
      orElse: () => DonationStatus.completed,
    );
  }
}

enum PaymentMethod {
  upi('UPI', Icons.qr_code_2_outlined),
  card('Card', Icons.credit_card_outlined),
  bankTransfer('Bank Transfer', Icons.account_balance_outlined),
  cash('Cash', Icons.payments_outlined),
  check('Check', Icons.receipt_long_outlined);

  const PaymentMethod(this.label, this.icon);

  final String label;
  final IconData icon;

  static PaymentMethod fromName(String? value) {
    return PaymentMethod.values.firstWhere(
      (item) => item.name == value,
      orElse: () => PaymentMethod.bankTransfer,
    );
  }
}

enum DonationFrequency {
  oneTime('One-time'),
  monthly('Monthly'),
  quarterly('Quarterly'),
  yearly('Yearly');

  const DonationFrequency(this.label);

  final String label;

  static DonationFrequency fromName(String? value) {
    return DonationFrequency.values.firstWhere(
      (item) => item.name == value,
      orElse: () => DonationFrequency.oneTime,
    );
  }
}

enum DonorTier {
  champion('Champion', 2500, Color(0xFFD9822B)),
  patron('Patron', 1000, Color(0xFF0E7C66)),
  supporter('Supporter', 250, Color(0xFF2C6E9B)),
  newDonor('New', 0, Color(0xFF6B7B76));

  const DonorTier(this.label, this.minimumTotal, this.color);

  final String label;
  final double minimumTotal;
  final Color color;

  static DonorTier fromTotal(double total) {
    if (total >= champion.minimumTotal) return champion;
    if (total >= patron.minimumTotal) return patron;
    if (total >= supporter.minimumTotal) return supporter;
    return newDonor;
  }
}

class CurrencyOption {
  const CurrencyOption({
    required this.code,
    required this.symbol,
    required this.label,
  });

  final String code;
  final String symbol;
  final String label;

  static const List<CurrencyOption> supported = [
    CurrencyOption(code: 'USD', symbol: '\$', label: 'US Dollar (USD)'),
    CurrencyOption(code: 'INR', symbol: '₹', label: 'Indian Rupee (INR)'),
    CurrencyOption(code: 'EUR', symbol: '€', label: 'Euro (EUR)'),
    CurrencyOption(code: 'GBP', symbol: '£', label: 'British Pound (GBP)'),
  ];

  static CurrencyOption byCode(String code) {
    return supported.firstWhere(
      (c) => c.code == code,
      orElse: () => supported.first,
    );
  }
}
