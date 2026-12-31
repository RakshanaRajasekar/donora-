import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants.dart';
import '../models/app_notification.dart';
import '../models/app_settings.dart';
import '../models/campaign.dart';
import '../models/donation.dart';
import '../models/chat_message.dart';
import '../models/complaint.dart';
import '../models/donation_connection.dart';
import '../models/donation_tracking.dart';
import '../models/donation_post.dart';
import '../models/donation_request.dart';
import '../models/donor.dart';

class StorageSnapshot {
  const StorageSnapshot({
    required this.donors,
    required this.campaigns,
    required this.donations,
    required this.donationPosts,
    required this.donationRequests,
    required this.connections,
    required this.messages,
    required this.trackings,
    required this.notifications,
    required this.complaints,
    required this.settings,
    required this.hasStoredData,
    required this.hasStoredPosts,
    required this.hasStoredRequests,
    required this.hasStoredConnections,
    required this.hasStoredMessages,
    required this.hasStoredTrackings,
    required this.hasStoredNotifications,
    required this.hasStoredComplaints,
  });

  final List<Donor> donors;
  final List<Campaign> campaigns;
  final List<Donation> donations;
  final List<DonationPost> donationPosts;
  final List<DonationRequest> donationRequests;
  final List<DonationConnection> connections;
  final List<ChatMessage> messages;
  final List<DonationTracking> trackings;
  final List<AppNotification> notifications;
  final List<Complaint> complaints;
  final AppSettings settings;
  final bool hasStoredData;
  final bool hasStoredPosts;
  final bool hasStoredRequests;
  final bool hasStoredConnections;
  final bool hasStoredMessages;
  final bool hasStoredTrackings;
  final bool hasStoredNotifications;
  final bool hasStoredComplaints;
}

class StorageService {
  Future<StorageSnapshot> loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    final hasAny = prefs.containsKey(DonoraConstants.storageKeyDonors) ||
        prefs.containsKey(DonoraConstants.storageKeyCampaigns) ||
        prefs.containsKey(DonoraConstants.storageKeyDonations);

    final donors = _decodeList(
      prefs.getString(DonoraConstants.storageKeyDonors),
      Donor.fromJson,
    );
    final campaigns = _decodeList(
      prefs.getString(DonoraConstants.storageKeyCampaigns),
      Campaign.fromJson,
    );
    final donations = _decodeList(
      prefs.getString(DonoraConstants.storageKeyDonations),
      Donation.fromJson,
    );
    final hasPosts = prefs.containsKey(DonoraConstants.storageKeyDonationPosts);
    final donationPosts = _decodeList(
      prefs.getString(DonoraConstants.storageKeyDonationPosts),
      DonationPost.fromJson,
    );
    final hasRequests =
        prefs.containsKey(DonoraConstants.storageKeyDonationRequests);
    final donationRequests = _decodeList(
      prefs.getString(DonoraConstants.storageKeyDonationRequests),
      DonationRequest.fromJson,
    );
    final hasConnections =
        prefs.containsKey(DonoraConstants.storageKeyConnections);
    final connections = _decodeList(
      prefs.getString(DonoraConstants.storageKeyConnections),
      DonationConnection.fromJson,
    );
    final hasMessages = prefs.containsKey(DonoraConstants.storageKeyMessages);
    final messages = _decodeList(
      prefs.getString(DonoraConstants.storageKeyMessages),
      ChatMessage.fromJson,
    );
    final hasTrackings =
        prefs.containsKey(DonoraConstants.storageKeyTrackings);
    final trackings = _decodeList(
      prefs.getString(DonoraConstants.storageKeyTrackings),
      DonationTracking.fromJson,
    );
    final hasNotifications =
        prefs.containsKey(DonoraConstants.storageKeyNotifications);
    final notifications = _decodeList(
      prefs.getString(DonoraConstants.storageKeyNotifications),
      AppNotification.fromJson,
    );
    final hasComplaints =
        prefs.containsKey(DonoraConstants.storageKeyComplaints);
    final complaints = _decodeList(
      prefs.getString(DonoraConstants.storageKeyComplaints),
      Complaint.fromJson,
    );
    final settings = _decodeSettings(prefs.getString(DonoraConstants.storageKeySettings));

    return StorageSnapshot(
      donors: donors,
      campaigns: campaigns,
      donations: donations,
      donationPosts: donationPosts,
      donationRequests: donationRequests,
      connections: connections,
      messages: messages,
      trackings: trackings,
      notifications: notifications,
      complaints: complaints,
      settings: settings,
      hasStoredData: hasAny,
      hasStoredPosts: hasPosts,
      hasStoredRequests: hasRequests,
      hasStoredConnections: hasConnections,
      hasStoredMessages: hasMessages,
      hasStoredTrackings: hasTrackings,
      hasStoredNotifications: hasNotifications,
      hasStoredComplaints: hasComplaints,
    );
  }

  Future<void> saveDonors(List<Donor> donors) async {
    final prefs = await SharedPreferences.getInstance();
    final payload = jsonEncode(donors.map((d) => d.toJson()).toList());
    await prefs.setString(DonoraConstants.storageKeyDonors, payload);
  }

  Future<void> saveCampaigns(List<Campaign> campaigns) async {
    final prefs = await SharedPreferences.getInstance();
    final payload = jsonEncode(campaigns.map((c) => c.toJson()).toList());
    await prefs.setString(DonoraConstants.storageKeyCampaigns, payload);
  }

  Future<void> saveDonations(List<Donation> donations) async {
    final prefs = await SharedPreferences.getInstance();
    final payload = jsonEncode(donations.map((d) => d.toJson()).toList());
    await prefs.setString(DonoraConstants.storageKeyDonations, payload);
  }

  Future<void> saveDonationPosts(List<DonationPost> posts) async {
    final prefs = await SharedPreferences.getInstance();
    final payload = jsonEncode(posts.map((p) => p.toJson()).toList());
    await prefs.setString(DonoraConstants.storageKeyDonationPosts, payload);
  }

  Future<void> saveDonationRequests(List<DonationRequest> requests) async {
    final prefs = await SharedPreferences.getInstance();
    final payload = jsonEncode(requests.map((r) => r.toJson()).toList());
    await prefs.setString(DonoraConstants.storageKeyDonationRequests, payload);
  }

  Future<void> saveConnections(List<DonationConnection> connections) async {
    final prefs = await SharedPreferences.getInstance();
    final payload = jsonEncode(connections.map((c) => c.toJson()).toList());
    await prefs.setString(DonoraConstants.storageKeyConnections, payload);
  }

  Future<void> saveMessages(List<ChatMessage> messages) async {
    final prefs = await SharedPreferences.getInstance();
    final payload = jsonEncode(messages.map((m) => m.toJson()).toList());
    await prefs.setString(DonoraConstants.storageKeyMessages, payload);
  }

  Future<void> saveTrackings(List<DonationTracking> trackings) async {
    final prefs = await SharedPreferences.getInstance();
    final payload = jsonEncode(trackings.map((t) => t.toJson()).toList());
    await prefs.setString(DonoraConstants.storageKeyTrackings, payload);
  }

  Future<void> saveNotifications(List<AppNotification> notifications) async {
    final prefs = await SharedPreferences.getInstance();
    final payload =
        jsonEncode(notifications.map((n) => n.toJson()).toList());
    await prefs.setString(DonoraConstants.storageKeyNotifications, payload);
  }

  Future<void> saveComplaints(List<Complaint> complaints) async {
    final prefs = await SharedPreferences.getInstance();
    final payload = jsonEncode(complaints.map((c) => c.toJson()).toList());
    await prefs.setString(DonoraConstants.storageKeyComplaints, payload);
  }

  Future<void> saveSettings(AppSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(DonoraConstants.storageKeySettings, jsonEncode(settings.toJson()));
  }

  Future<void> saveAll({
    required List<Donor> donors,
    required List<Campaign> campaigns,
    required List<Donation> donations,
    List<DonationPost>? donationPosts,
    List<DonationRequest>? donationRequests,
    List<DonationConnection>? connections,
    List<ChatMessage>? messages,
    List<DonationTracking>? trackings,
    List<AppNotification>? notifications,
    List<Complaint>? complaints,
    required AppSettings settings,
  }) async {
    await Future.wait([
      saveDonors(donors),
      saveCampaigns(campaigns),
      saveDonations(donations),
      if (donationPosts != null) saveDonationPosts(donationPosts),
      if (donationRequests != null) saveDonationRequests(donationRequests),
      if (connections != null) saveConnections(connections),
      if (messages != null) saveMessages(messages),
      if (trackings != null) saveTrackings(trackings),
      if (notifications != null) saveNotifications(notifications),
      if (complaints != null) saveComplaints(complaints),
      saveSettings(settings),
    ]);
  }

  List<T> _decodeList<T>(
    String? raw,
    T Function(Map<String, dynamic> json) fromJson,
  ) {
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }

  AppSettings _decodeSettings(String? raw) {
    if (raw == null || raw.isEmpty) return const AppSettings();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return AppSettings.fromJson(decoded);
      }
      return const AppSettings();
    } catch (_) {
      return const AppSettings();
    }
  }
}
