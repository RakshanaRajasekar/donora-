import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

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
import '../services/firebase_service.dart';
import '../services/seed_data.dart';
import '../services/storage_service.dart';
import '../utils/id_generator.dart';
import '../utils/spam_guard.dart';

class MonthlyTotal {
  const MonthlyTotal({
    required this.month,
    required this.total,
  });

  final DateTime month;
  final double total;
}

class CategoryTotal {
  const CategoryTotal({
    required this.category,
    required this.total,
  });

  final CampaignCategory category;
  final double total;
}

class DonoraStore extends ChangeNotifier {
  DonoraStore({
    StorageService? storageService,
    FirebaseService? firebaseService,
  })  : _storage = storageService ?? StorageService(),
        _firebase = firebaseService ?? FirebaseService();

  final StorageService _storage;
  final FirebaseService _firebase;
  final SpamGuard _spamGuard = SpamGuard(cooldown: const Duration(seconds: 2));

  FirebaseService get firebase => _firebase;

  SpamGuard get spamGuard => _spamGuard;

  List<Donor> _donors = [];
  List<Campaign> _campaigns = [];
  List<Donation> _donations = [];
  List<DonationPost> _donationPosts = [];
  List<DonationRequest> _donationRequests = [];
  List<DonationConnection> _connections = [];
  List<ChatMessage> _messages = [];
  List<DonationTracking> _trackings = [];
  List<AppNotification> _notifications = [];
  List<Complaint> _complaints = [];
  AppSettings _settings = const AppSettings();
  bool _initialized = false;
  bool _isLoading = false;

  bool get initialized => _initialized;
  bool get isLoading => _isLoading;
  AppSettings get settings => _settings;

  List<Donor> get donors => List.unmodifiable(_donors);
  List<Campaign> get campaigns => List.unmodifiable(_campaigns);

  List<Donation> get donations {
    final copy = List<Donation>.from(_donations);
    copy.sort((a, b) => b.date.compareTo(a.date));
    return List.unmodifiable(copy);
  }

  List<DonationPost> get donationPosts {
    final copy = List<DonationPost>.from(_donationPosts);
    copy.sort((a, b) => b.postedAt.compareTo(a.postedAt));
    return List.unmodifiable(copy);
  }

  List<DonationRequest> get donationRequests {
    final copy = List<DonationRequest>.from(_donationRequests);
    copy.sort((a, b) {
      if (a.status != b.status) {
        if (a.status == DonationRequestStatus.fulfilled) return 1;
        if (b.status == DonationRequestStatus.fulfilled) return -1;
      }
      final urgCompare = b.urgency.index.compareTo(a.urgency.index);
      if (urgCompare != 0) return urgCompare;
      return a.neededBy.compareTo(b.neededBy);
    });
    return List.unmodifiable(copy);
  }

  List<DonationConnection> get connections {
    final copy = List<DonationConnection>.from(_connections);
    copy.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List.unmodifiable(copy);
  }

  int get pendingConnectionCount =>
      _connections.where((c) => c.status == ConnectionStatus.pending).length;

  List<ChatMessage> messagesForConnection(String connectionId) {
    final list = _messages
        .where((m) => m.connectionId == connectionId)
        .toList()
      ..sort((a, b) => a.sentAt.compareTo(b.sentAt));
    return List.unmodifiable(list);
  }

  List<DonationTracking> get trackings {
    final copy = List<DonationTracking>.from(_trackings);
    copy.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return List.unmodifiable(copy);
  }

  List<AppNotification> get notifications {
    final copy = List<AppNotification>.from(_notifications);
    copy.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List.unmodifiable(copy);
  }

  int get unreadNotificationCount =>
      _notifications.where((n) => !n.isRead).length;

  List<Complaint> get complaints {
    final copy = List<Complaint>.from(_complaints);
    copy.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List.unmodifiable(copy);
  }

  int get openComplaintCount => _complaints
      .where(
        (c) =>
            c.status == ComplaintStatus.open ||
            c.status == ComplaintStatus.inReview,
      )
      .length;

  Map<String, Donor> get donorsById => {
        for (final donor in _donors) donor.id: donor,
      };

  Map<String, Campaign> get campaignsById => {
        for (final campaign in _campaigns) campaign.id: campaign,
      };

  Future<void> initialize() async {
    if (_initialized || _isLoading) return;
    _isLoading = true;
    notifyListeners();

    final snapshot = await _storage.loadAll();
    if (snapshot.hasStoredData) {
      _donors = snapshot.donors;
      _campaigns = snapshot.campaigns;
      _donations = snapshot.donations;
      _donationPosts = snapshot.hasStoredPosts
          ? snapshot.donationPosts
          : SeedData.donationPosts();
      _donationRequests = snapshot.hasStoredRequests
          ? snapshot.donationRequests
          : SeedData.donationRequests();
      _connections = snapshot.hasStoredConnections
          ? snapshot.connections
          : SeedData.connections();
      _messages = snapshot.hasStoredMessages
          ? snapshot.messages
          : SeedData.chatMessages();
      _trackings = snapshot.hasStoredTrackings
          ? snapshot.trackings
          : SeedData.trackings();
      _notifications = snapshot.hasStoredNotifications
          ? snapshot.notifications
          : SeedData.notifications();
      _complaints = snapshot.hasStoredComplaints
          ? snapshot.complaints
          : SeedData.complaints();
      _settings = snapshot.settings;
      if (!snapshot.hasStoredPosts) {
        await _storage.saveDonationPosts(_donationPosts);
      }
      if (!snapshot.hasStoredRequests) {
        await _storage.saveDonationRequests(_donationRequests);
      }
      if (!snapshot.hasStoredConnections) {
        await _storage.saveConnections(_connections);
      }
      if (!snapshot.hasStoredMessages) {
        await _storage.saveMessages(_messages);
      }
      if (!snapshot.hasStoredTrackings) {
        await _storage.saveTrackings(_trackings);
      }
      if (!snapshot.hasStoredNotifications) {
        await _storage.saveNotifications(_notifications);
      }
      if (!snapshot.hasStoredComplaints) {
        await _storage.saveComplaints(_complaints);
      }
    } else {
      _donors = SeedData.donors();
      _campaigns = SeedData.campaigns();
      _donations = SeedData.donations();
      _donationPosts = SeedData.donationPosts();
      _donationRequests = SeedData.donationRequests();
      _connections = SeedData.connections();
      _messages = SeedData.chatMessages();
      _trackings = SeedData.trackings();
      _notifications = SeedData.notifications();
      _complaints = SeedData.complaints();
      _settings = snapshot.settings;
      await _storage.saveAll(
        donors: _donors,
        campaigns: _campaigns,
        donations: _donations,
        donationPosts: _donationPosts,
        donationRequests: _donationRequests,
        connections: _connections,
        messages: _messages,
        trackings: _trackings,
        notifications: _notifications,
        complaints: _complaints,
        settings: _settings,
      );
    }

    _initialized = true;
    _isLoading = false;
    notifyListeners();
  }

  // ---- Analytics & Aggregations ----

  double get totalRaised => _donations
      .where((d) => d.status == DonationStatus.completed)
      .fold(0.0, (sum, d) => sum + d.amount);

  double get totalPending => _donations
      .where((d) => d.status == DonationStatus.pending)
      .fold(0.0, (sum, d) => sum + d.amount);

  int get completedDonationCount =>
      _donations.where((d) => d.status == DonationStatus.completed).length;

  int get pendingDonationCount =>
      _donations.where((d) => d.status == DonationStatus.pending).length;

  int get recurringDonationCount => _donations
      .where((d) => d.isRecurring && d.status != DonationStatus.refunded)
      .length;

  int get activeCampaignCount =>
      _campaigns.where((c) => c.status == CampaignStatus.active).length;

  double get averageDonation {
    final completed = _donations.where((d) => d.status == DonationStatus.completed).toList();
    if (completed.isEmpty) return 0;
    return completed.fold(0.0, (sum, d) => sum + d.amount) / completed.length;
  }

  double raisedThisMonth({DateTime? now}) {
    final current = now ?? DateTime.now();
    return _donations
        .where(
          (d) =>
              d.status == DonationStatus.completed &&
              d.date.year == current.year &&
              d.date.month == current.month,
        )
        .fold(0.0, (sum, d) => sum + d.amount);
  }

  double campaignRaised(String campaignId) {
    return _donations
        .where(
          (d) =>
              d.campaignId == campaignId &&
              d.status == DonationStatus.completed,
        )
        .fold(0.0, (sum, d) => sum + d.amount);
  }

  int campaignDonorCount(String campaignId) {
    return _donations
        .where(
          (d) =>
              d.campaignId == campaignId &&
              d.status == DonationStatus.completed,
        )
        .map((d) => d.donorId)
        .toSet()
        .length;
  }

  List<Donation> donationsForCampaign(String campaignId) {
    final list = _donations.where((d) => d.campaignId == campaignId).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  double donorTotal(String donorId) {
    return _donations
        .where(
          (d) => d.donorId == donorId && d.status == DonationStatus.completed,
        )
        .fold(0.0, (sum, d) => sum + d.amount);
  }

  int donorGiftCount(String donorId) {
    return _donations
        .where(
          (d) => d.donorId == donorId && d.status == DonationStatus.completed,
        )
        .length;
  }

  DateTime? donorLastDonationDate(String donorId) {
    final list = donationsForDonor(donorId);
    if (list.isEmpty) return null;
    return list.first.date;
  }

  List<Donation> donationsForDonor(String donorId) {
    final list = _donations.where((d) => d.donorId == donorId).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  DonorTier donorTier(String donorId) => DonorTier.fromTotal(donorTotal(donorId));

  Donor? findDonor(String id) {
    for (final donor in _donors) {
      if (donor.id == id) return donor;
    }
    return null;
  }

  Campaign? findCampaign(String id) {
    for (final campaign in _campaigns) {
      if (campaign.id == id) return campaign;
    }
    return null;
  }

  Donation? findDonation(String id) {
    for (final donation in _donations) {
      if (donation.id == id) return donation;
    }
    return null;
  }

  List<MonthlyTotal> monthlyTotals({int months = 6, DateTime? now}) {
    final current = now ?? DateTime.now();
    final buckets = <MonthlyTotal>[];
    for (var i = months - 1; i >= 0; i--) {
      final target = DateTime(current.year, current.month - i, 1);
      final sum = _donations
          .where(
            (d) =>
                d.status == DonationStatus.completed &&
                d.date.year == target.year &&
                d.date.month == target.month,
          )
          .fold(0.0, (acc, d) => acc + d.amount);
      buckets.add(MonthlyTotal(month: target, total: sum));
    }
    return buckets;
  }

  List<CategoryTotal> categoryTotals() {
    final map = <CampaignCategory, double>{};
    final campLookup = campaignsById;
    for (final donation in _donations) {
      if (donation.status != DonationStatus.completed) continue;
      final category =
          campLookup[donation.campaignId]?.category ?? CampaignCategory.others;
      map[category] = (map[category] ?? 0) + donation.amount;
    }
    final list = map.entries
        .map((e) => CategoryTotal(category: e.key, total: e.value))
        .toList()
      ..sort((a, b) => b.total.compareTo(a.total));
    return list;
  }

  Map<PaymentMethod, double> paymentMethodTotals() {
    final map = <PaymentMethod, double>{};
    for (final donation in _donations) {
      if (donation.status != DonationStatus.completed) continue;
      map[donation.paymentMethod] =
          (map[donation.paymentMethod] ?? 0) + donation.amount;
    }
    return map;
  }

  List<Donor> topDonors({int limit = 5}) {
    final list = List<Donor>.from(_donors);
    list.sort((a, b) => donorTotal(b.id).compareTo(donorTotal(a.id)));
    return list.take(limit).toList();
  }

  double get repeatDonorRate {
    if (_donors.isEmpty) return 0;
    final repeat = _donors.where((d) => donorGiftCount(d.id) >= 2).length;
    return repeat / _donors.length;
  }

  // ---- CRUD Operations ----

  Future<Donor> addDonor({
    required String name,
    required String email,
    String phone = '',
    String city = '',
    String organization = '',
    String notes = '',
  }) async {
    final donor = Donor(
      id: IdGenerator.nextId('donor'),
      name: name.trim(),
      email: email.trim(),
      phone: phone.trim(),
      city: city.trim(),
      organization: organization.trim(),
      notes: notes.trim(),
      joinedAt: DateTime.now(),
    );
    _donors = [..._donors, donor];
    notifyListeners();
    await _storage.saveDonors(_donors);
    return donor;
  }

  Future<void> updateDonor(Donor updated) async {
    _donors = [
      for (final d in _donors) d.id == updated.id ? updated : d,
    ];
    notifyListeners();
    await _storage.saveDonors(_donors);
  }

  Future<void> deleteDonor(String donorId) async {
    _donors = _donors.where((d) => d.id != donorId).toList();
    _donations = _donations.where((d) => d.donorId != donorId).toList();
    notifyListeners();
    await Future.wait([
      _storage.saveDonors(_donors),
      _storage.saveDonations(_donations),
    ]);
  }

  Future<Campaign> addCampaign({
    required String title,
    required String description,
    required CampaignCategory category,
    required double goalAmount,
    required DateTime startDate,
    required DateTime endDate,
    CampaignStatus status = CampaignStatus.active,
    bool isUrgent = false,
  }) async {
    final campaign = Campaign(
      id: IdGenerator.nextId('camp'),
      title: title.trim(),
      description: description.trim(),
      category: category,
      goalAmount: goalAmount,
      startDate: startDate,
      endDate: endDate,
      status: status,
      isUrgent: isUrgent,
    );
    _campaigns = [campaign, ..._campaigns];
    notifyListeners();
    await _storage.saveCampaigns(_campaigns);
    return campaign;
  }

  Future<void> updateCampaign(Campaign updated) async {
    _campaigns = [
      for (final c in _campaigns) c.id == updated.id ? updated : c,
    ];
    notifyListeners();
    await _storage.saveCampaigns(_campaigns);
  }

  Future<void> deleteCampaign(String campaignId) async {
    _campaigns = _campaigns.where((c) => c.id != campaignId).toList();
    _donations = _donations.where((d) => d.campaignId != campaignId).toList();
    notifyListeners();
    await Future.wait([
      _storage.saveCampaigns(_campaigns),
      _storage.saveDonations(_donations),
    ]);
  }

  Future<Donation> addDonation({
    required String donorId,
    required String campaignId,
    required double amount,
    required DateTime date,
    required PaymentMethod paymentMethod,
    DonationStatus status = DonationStatus.completed,
    DonationFrequency frequency = DonationFrequency.oneTime,
    bool isAnonymous = false,
    String referenceCode = '',
    String notes = '',
  }) async {
    final donation = Donation(
      id: IdGenerator.nextId('don'),
      receiptNumber: IdGenerator.nextReceiptNumber(date: date),
      donorId: donorId,
      campaignId: campaignId,
      amount: amount,
      date: date,
      paymentMethod: paymentMethod,
      status: status,
      frequency: frequency,
      isAnonymous: isAnonymous,
      referenceCode: referenceCode.trim(),
      notes: notes.trim(),
    );
    _donations = [donation, ..._donations];
    notifyListeners();
    await _storage.saveDonations(_donations);
    await _firebase.upsertDocument(
      collection: 'donations',
      docId: donation.id,
      data: donation.toJson(),
    );
    return donation;
  }

  Future<void> updateDonation(Donation updated) async {
    _donations = [
      for (final d in _donations) d.id == updated.id ? updated : d,
    ];
    notifyListeners();
    await _storage.saveDonations(_donations);
  }

  Future<void> updateDonationStatus(String donationId, DonationStatus status) async {
    final existing = findDonation(donationId);
    if (existing == null) return;
    await updateDonation(existing.copyWith(status: status));
  }

  Future<void> deleteDonation(String donationId) async {
    _donations = _donations.where((d) => d.id != donationId).toList();
    notifyListeners();
    await _storage.saveDonations(_donations);
  }

  Future<DonationPost> addDonationPost({
    required String title,
    required String description,
    required CampaignCategory category,
    required int quantity,
    required String unit,
    required ItemCondition condition,
    required String location,
    String landmark = '',
    String contactPhone = '',
    String postedBy = 'Community Member',
    List<DonationPhoto> photos = const [],
  }) async {
    final post = DonationPost(
      id: IdGenerator.nextId('post'),
      title: title.trim(),
      description: description.trim(),
      category: category,
      quantity: quantity,
      unit: unit,
      condition: condition,
      location: location.trim(),
      landmark: landmark.trim(),
      contactPhone: contactPhone.trim(),
      postedBy: postedBy.trim().isEmpty ? 'Community Member' : postedBy.trim(),
      postedAt: DateTime.now(),
      photos: List.unmodifiable(photos),
      status: DonationPostStatus.available,
    );
    _donationPosts = [post, ..._donationPosts];
    notifyListeners();
    await _storage.saveDonationPosts(_donationPosts);
    await _firebase.upsertDocument(
      collection: 'donation_posts',
      docId: post.id,
      data: post.toJson(),
    );
    return post;
  }

  Future<String?> uploadDonationPhotoToStorage({
    required String postId,
    required String photoId,
    required Uint8List bytes,
  }) {
    return _firebase.uploadBytes(
      path: 'donation_photos/$postId/$photoId.jpg',
      bytes: bytes,
    );
  }

  Future<void> updateDonationPost(DonationPost updated) async {
    _donationPosts = [
      for (final p in _donationPosts) p.id == updated.id ? updated : p,
    ];
    notifyListeners();
    await _storage.saveDonationPosts(_donationPosts);
  }

  Future<void> updateDonationPostStatus(
    String postId,
    DonationPostStatus status,
  ) async {
    _donationPosts = [
      for (final p in _donationPosts)
        p.id == postId ? p.copyWith(status: status) : p,
    ];
    notifyListeners();
    await _storage.saveDonationPosts(_donationPosts);
  }

  Future<void> deleteDonationPost(String postId) async {
    _donationPosts = _donationPosts.where((p) => p.id != postId).toList();
    notifyListeners();
    await _storage.saveDonationPosts(_donationPosts);
  }

  Future<DonationRequest> addDonationRequest({
    required String title,
    required String description,
    required CampaignCategory category,
    required int quantity,
    required String unit,
    required RequestUrgency urgency,
    required String location,
    String landmark = '',
    String contactPhone = '',
    String requesterName = 'Community Member',
    required DateTime neededBy,
  }) async {
    final request = DonationRequest(
      id: IdGenerator.nextId('req'),
      title: title.trim(),
      description: description.trim(),
      category: category,
      quantity: quantity,
      fulfilledQuantity: 0,
      unit: unit,
      urgency: urgency,
      location: location.trim(),
      landmark: landmark.trim(),
      contactPhone: contactPhone.trim(),
      requesterName: requesterName.trim().isEmpty
          ? 'Community Member'
          : requesterName.trim(),
      neededBy: neededBy,
      createdAt: DateTime.now(),
      status: DonationRequestStatus.open,
    );
    _donationRequests = [request, ..._donationRequests];
    notifyListeners();
    await _storage.saveDonationRequests(_donationRequests);
    await _firebase.upsertDocument(
      collection: 'donation_requests',
      docId: request.id,
      data: request.toJson(),
    );
    return request;
  }

  Future<void> updateDonationRequest(DonationRequest updated) async {
    _donationRequests = [
      for (final r in _donationRequests) r.id == updated.id ? updated : r,
    ];
    notifyListeners();
    await _storage.saveDonationRequests(_donationRequests);
  }

  Future<void> recordRequestFulfillment(String requestId, int amountAdded) async {
    if (amountAdded <= 0) return;
    _donationRequests = [
      for (final r in _donationRequests)
        if (r.id == requestId)
          () {
            final nextFulfilled =
                (r.fulfilledQuantity + amountAdded).clamp(0, r.quantity);
            final nextStatus = nextFulfilled >= r.quantity
                ? DonationRequestStatus.fulfilled
                : DonationRequestStatus.partiallyFulfilled;
            return r.copyWith(
              fulfilledQuantity: nextFulfilled,
              status: nextStatus,
            );
          }()
        else
          r,
    ];
    notifyListeners();
    await _storage.saveDonationRequests(_donationRequests);
  }

  Future<void> deleteDonationRequest(String requestId) async {
    _donationRequests =
        _donationRequests.where((r) => r.id != requestId).toList();
    notifyListeners();
    await _storage.saveDonationRequests(_donationRequests);
  }

  Future<DonationConnection> addConnection({
    required String itemTitle,
    required String donorName,
    required String receiverName,
    required String message,
    required String location,
    required CampaignCategory category,
    String contactPhone = '',
    bool isFromDonor = false,
  }) async {
    final connection = DonationConnection(
      id: IdGenerator.nextId('conn'),
      itemTitle: itemTitle.trim(),
      donorName: donorName.trim().isEmpty ? 'Donor' : donorName.trim(),
      receiverName:
          receiverName.trim().isEmpty ? 'Receiver' : receiverName.trim(),
      message: message.trim(),
      location: location.trim(),
      category: category,
      contactPhone: contactPhone.trim(),
      createdAt: DateTime.now(),
      status: ConnectionStatus.pending,
      isFromDonor: isFromDonor,
    );
    _connections = [connection, ..._connections];
    notifyListeners();
    await _storage.saveConnections(_connections);
    return connection;
  }

  Future<void> updateConnectionStatus(
    String connectionId,
    ConnectionStatus status,
  ) async {
    _connections = [
      for (final c in _connections)
        c.id == connectionId ? c.copyWith(status: status) : c,
    ];
    notifyListeners();
    await _storage.saveConnections(_connections);
  }

  Future<void> deleteConnection(String connectionId) async {
    _connections = _connections.where((c) => c.id != connectionId).toList();
    _messages =
        _messages.where((m) => m.connectionId != connectionId).toList();
    notifyListeners();
    await Future.wait([
      _storage.saveConnections(_connections),
      _storage.saveMessages(_messages),
    ]);
  }

  Future<ChatMessage> sendChatMessage({
    required String connectionId,
    required String senderName,
    required String text,
    bool isFromCurrentUser = true,
  }) async {
    final msg = ChatMessage(
      id: IdGenerator.nextId('msg'),
      connectionId: connectionId,
      senderName: senderName.trim().isEmpty ? 'You' : senderName.trim(),
      text: text.trim(),
      sentAt: DateTime.now(),
      isFromCurrentUser: isFromCurrentUser,
    );
    _messages = [..._messages, msg];
    notifyListeners();
    await _storage.saveMessages(_messages);
    return msg;
  }

  Future<void> updateTrackingStatus(
    String trackingId,
    TrackingStatus status, {
    String? notes,
  }) async {
    _trackings = [
      for (final t in _trackings)
        t.id == trackingId
            ? t.copyWith(
                status: status,
                updatedAt: DateTime.now(),
                notes: notes ?? t.notes,
              )
            : t,
    ];
    notifyListeners();
    await _storage.saveTrackings(_trackings);
  }

  Future<void> addNotification({
    required NotificationType type,
    required String title,
    required String body,
  }) async {
    final item = AppNotification(
      id: IdGenerator.nextId('notif'),
      type: type,
      title: title,
      body: body,
      createdAt: DateTime.now(),
      isRead: false,
    );
    _notifications = [item, ..._notifications];
    notifyListeners();
    await _storage.saveNotifications(_notifications);
  }

  Future<void> markNotificationRead(String id) async {
    _notifications = [
      for (final n in _notifications)
        n.id == id ? n.copyWith(isRead: true) : n,
    ];
    notifyListeners();
    await _storage.saveNotifications(_notifications);
  }

  Future<void> markAllNotificationsRead() async {
    _notifications = [
      for (final n in _notifications) n.copyWith(isRead: true),
    ];
    notifyListeners();
    await _storage.saveNotifications(_notifications);
  }

  Future<void> deleteNotification(String id) async {
    _notifications = _notifications.where((n) => n.id != id).toList();
    notifyListeners();
    await _storage.saveNotifications(_notifications);
  }

  Future<Complaint> addComplaint({
    required String subject,
    required String description,
    required String reporterName,
    String targetLabel = 'General',
  }) async {
    final complaint = Complaint(
      id: IdGenerator.nextId('cmp'),
      subject: subject.trim(),
      description: description.trim(),
      reporterName:
          reporterName.trim().isEmpty ? 'Community Member' : reporterName.trim(),
      targetLabel: targetLabel.trim().isEmpty ? 'General' : targetLabel.trim(),
      createdAt: DateTime.now(),
      status: ComplaintStatus.open,
    );
    _complaints = [complaint, ..._complaints];
    notifyListeners();
    await _storage.saveComplaints(_complaints);
    await _firebase.upsertDocument(
      collection: 'complaints',
      docId: complaint.id,
      data: complaint.toJson(),
    );
    return complaint;
  }

  Future<void> updateComplaintStatus(
    String id,
    ComplaintStatus status, {
    String? resolutionNote,
  }) async {
    _complaints = [
      for (final c in _complaints)
        c.id == id
            ? c.copyWith(
                status: status,
                resolutionNote: resolutionNote ?? c.resolutionNote,
              )
            : c,
    ];
    notifyListeners();
    await _storage.saveComplaints(_complaints);
  }

  Future<void> deleteComplaint(String id) async {
    _complaints = _complaints.where((c) => c.id != id).toList();
    notifyListeners();
    await _storage.saveComplaints(_complaints);
  }

  Future<SpamCheckResult> reportUser({
    required String targetName,
    required String reason,
    required String details,
    required String reporterName,
  }) async {
    final check = _spamGuard.checkSubmission(
      actionKey: 'report_$targetName',
      content: '$reason $details',
    );
    if (!check.allowed) return check;

    await addComplaint(
      subject: reason,
      description: details,
      reporterName: reporterName,
      targetLabel: 'User · $targetName',
    );
    await addNotification(
      type: NotificationType.statusUpdate,
      title: 'User Report Submitted',
      body: 'Report against $targetName ($reason) is queued for admin review.',
    );
    return const SpamCheckResult(allowed: true);
  }

  Future<void> updateSettings(AppSettings updated) async {
    _settings = updated;
    notifyListeners();
    await _storage.saveSettings(_settings);
  }

  Future<void> resetDemoData() async {
    _donors = SeedData.donors();
    _campaigns = SeedData.campaigns();
    _donations = SeedData.donations();
    _donationPosts = SeedData.donationPosts();
    _donationRequests = SeedData.donationRequests();
    _connections = SeedData.connections();
    _messages = SeedData.chatMessages();
    notifyListeners();
    await _storage.saveAll(
      donors: _donors,
      campaigns: _campaigns,
      donations: _donations,
      donationPosts: _donationPosts,
      donationRequests: _donationRequests,
      connections: _connections,
      messages: _messages,
      settings: _settings,
    );
  }

  Future<void> clearAllData() async {
    _donors = [];
    _campaigns = [];
    _donations = [];
    _donationPosts = [];
    _donationRequests = [];
    _connections = [];
    _messages = [];
    notifyListeners();
    await _storage.saveAll(
      donors: _donors,
      campaigns: _campaigns,
      donations: _donations,
      donationPosts: _donationPosts,
      donationRequests: _donationRequests,
      connections: _connections,
      messages: _messages,
      settings: _settings,
    );
  }
}
