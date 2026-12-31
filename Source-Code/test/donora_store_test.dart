import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:donora/core/constants.dart';
import 'package:donora/models/donation_post.dart';
import 'package:donora/providers/donora_store.dart';
import 'package:donora/services/export_service.dart';
import 'package:donora/services/firebase_service.dart';
import 'package:donora/services/messaging_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('DonoraStore seeds initial data and persists across reloads', () async {
    final store = DonoraStore();
    await store.initialize();

    expect(store.initialized, isTrue);
    expect(store.donors, isNotEmpty);
    expect(store.campaigns, isNotEmpty);
    expect(store.donations, isNotEmpty);
    expect(store.totalRaised, greaterThan(0));

    final initialRaised = store.totalRaised;
    await store.addDonation(
      donorId: store.donors.first.id,
      campaignId: store.campaigns.first.id,
      amount: 500,
      date: DateTime.now(),
      paymentMethod: PaymentMethod.upi,
      status: DonationStatus.completed,
    );

    expect(store.totalRaised, equals(initialRaised + 500));

    final reloaded = DonoraStore();
    await reloaded.initialize();
    expect(reloaded.totalRaised, equals(initialRaised + 500));
  });

  test('DonoraStore CRUD updates campaign and donor analytics', () async {
    final store = DonoraStore();
    await store.initialize();
    await store.clearAllData();

    final donor = await store.addDonor(
      name: 'Riya Verma',
      email: 'riya@example.org',
      city: 'Pune',
    );
    final campaign = await store.addCampaign(
      title: 'School Library Drive',
      description: 'Books for 3 community schools',
      category: CampaignCategory.books,
      goalAmount: 2000,
      startDate: DateTime.now(),
      endDate: DateTime.now().add(const Duration(days: 30)),
    );
    final donation = await store.addDonation(
      donorId: donor.id,
      campaignId: campaign.id,
      amount: 1200,
      date: DateTime.now(),
      paymentMethod: PaymentMethod.bankTransfer,
      status: DonationStatus.pending,
    );

    expect(store.campaignRaised(campaign.id), 0);
    expect(store.totalPending, 1200);

    await store.updateDonationStatus(donation.id, DonationStatus.completed);
    expect(store.campaignRaised(campaign.id), 1200);
    expect(store.donorTotal(donor.id), 1200);
    expect(store.donorTier(donor.id), DonorTier.patron);

    final csv = ExportService.buildDonationsCsv(
      donations: store.donations,
      donorsById: store.donorsById,
      campaignsById: store.campaignsById,
      currencyCode: 'USD',
    );
    expect(csv, contains('Riya Verma'));
    expect(csv, contains('School Library Drive'));
    expect(csv, contains('1200.00'));

    final receipt = ExportService.buildReceiptText(
      donation: store.findDonation(donation.id)!,
      donor: donor,
      campaign: campaign,
      settings: store.settings,
    );
    expect(receipt, contains(donation.receiptNumber));
    expect(receipt, contains('DONATION RECEIPT'));

    await store.deleteDonor(donor.id);
    expect(store.donors, isEmpty);
    expect(store.donations, isEmpty);
  });

  test('CampaignCategory supports all 7 item categories and legacy aliases', () {
    final labels = CampaignCategory.values.map((c) => c.label).toList();
    expect(
      labels,
      equals([
        'Food',
        'Clothes',
        'Books',
        'Educational Materials',
        'Household Items',
        'Medical Supplies',
        'Others',
      ]),
    );
    expect(CampaignCategory.fromName('foodWater'), CampaignCategory.food);
    expect(
      CampaignCategory.fromName('education'),
      CampaignCategory.educationalMaterials,
    );
    expect(
      CampaignCategory.fromName('healthcare'),
      CampaignCategory.medicalSupplies,
    );
    expect(
      CampaignCategory.fromName('disasterRelief'),
      CampaignCategory.householdItems,
    );
    expect(CampaignCategory.fromName('community'), CampaignCategory.others);
  });

  test('DonoraStore supports DonationPost CRUD and persists across reloads',
      () async {
    final store = DonoraStore();
    await store.initialize();
    final initialCount = store.donationPosts.length;
    expect(initialCount, greaterThan(0));

    final created = await store.addDonationPost(
      title: 'School Notebooks Bundle',
      description: 'Unused ruled notebooks and geometry kits for students.',
      category: CampaignCategory.educationalMaterials,
      quantity: 25,
      unit: 'sets',
      condition: ItemCondition.brandNew,
      location: 'Indiranagar, Bengaluru',
      landmark: 'Near City Library',
      photos: const [
        DonationPhoto(
          id: 'p_test',
          label: 'Notebooks Stack',
          accentHex: 0xFF1E88A8,
        ),
      ],
    );

    expect(store.donationPosts.length, initialCount + 1);
    expect(created.quantitySummary, '25 sets');

    await store.updateDonationPostStatus(
      created.id,
      DonationPostStatus.claimed,
    );

    final reloaded = DonoraStore();
    await reloaded.initialize();
    final match = reloaded.donationPosts.firstWhere((p) => p.id == created.id);
    expect(match.status, DonationPostStatus.claimed);
    expect(match.photos.first.label, 'Notebooks Stack');

    await reloaded.deleteDonationPost(created.id);
    expect(reloaded.donationPosts.length, initialCount);
  });

  test('DonoraStore supports DonationRequest CRUD, fulfillment, and persistence',
      () async {
    final store = DonoraStore();
    await store.initialize();
    final initialCount = store.donationRequests.length;
    expect(initialCount, greaterThan(0));

    final req = await store.addDonationRequest(
      title: 'Winter Blankets for Shelter',
      description: 'Need clean warm blankets for elderly residents.',
      category: CampaignCategory.householdItems,
      quantity: 20,
      unit: 'items',
      urgency: RequestUrgency.high,
      location: 'Mylapore, Chennai',
      landmark: 'Near Bus Stand',
      neededBy: DateTime.now().add(const Duration(days: 7)),
    );

    expect(store.donationRequests.length, initialCount + 1);
    expect(req.status, DonationRequestStatus.open);

    await store.recordRequestFulfillment(req.id, 8);
    var updated = store.donationRequests.firstWhere((r) => r.id == req.id);
    expect(updated.fulfilledQuantity, 8);
    expect(updated.remainingQuantity, 12);
    expect(updated.status, DonationRequestStatus.partiallyFulfilled);

    await store.recordRequestFulfillment(req.id, 12);
    final reloaded = DonoraStore();
    await reloaded.initialize();
    updated = reloaded.donationRequests.firstWhere((r) => r.id == req.id);
    expect(updated.status, DonationRequestStatus.fulfilled);
    expect(updated.progress, 1.0);

    await reloaded.deleteDonationRequest(req.id);
    expect(reloaded.donationRequests.length, initialCount);
  });

  test('DonoraStore supports DonationConnection accept/reject and persistence',
      () async {
    final store = DonoraStore();
    await store.initialize();
    final initialCount = store.connections.length;
    expect(initialCount, greaterThan(0));

    final conn = await store.addConnection(
      itemTitle: 'School Books Bundle',
      donorName: 'Ananya Sharma',
      receiverName: 'Hope Library',
      message: 'Can deliver on Saturday morning.',
      location: 'Indiranagar, Bengaluru',
      category: CampaignCategory.books,
    );
    expect(conn.status, ConnectionStatus.pending);

    await store.updateConnectionStatus(conn.id, ConnectionStatus.accepted);
    var reloaded = DonoraStore();
    await reloaded.initialize();
    var match = reloaded.connections.firstWhere((c) => c.id == conn.id);
    expect(match.status, ConnectionStatus.accepted);

    await reloaded.updateConnectionStatus(conn.id, ConnectionStatus.rejected);
    reloaded = DonoraStore();
    await reloaded.initialize();
    match = reloaded.connections.firstWhere((c) => c.id == conn.id);
    expect(match.status, ConnectionStatus.rejected);

    await reloaded.deleteConnection(conn.id);
    expect(reloaded.connections.length, initialCount);
  });

  test('DonoraStore persists in-app chat messages per connection', () async {
    final store = DonoraStore();
    await store.initialize();

    final connId = store.connections.first.id;
    final initialCount = store.messagesForConnection(connId).length;

    await store.sendChatMessage(
      connectionId: connId,
      senderName: 'Ananya Sharma',
      text: 'Picking up at 4 PM today!',
      isFromCurrentUser: true,
    );

    final reloaded = DonoraStore();
    await reloaded.initialize();
    final messages = reloaded.messagesForConnection(connId);
    expect(messages.length, initialCount + 1);
    expect(messages.last.text, 'Picking up at 4 PM today!');
  });

  test('DonoraStore updates and persists all 5 tracking statuses', () async {
    final store = DonoraStore();
    await store.initialize();
    expect(store.trackings.length, greaterThanOrEqualTo(5));

    final firstId = store.trackings.first.id;
    await store.updateTrackingStatus(firstId, TrackingStatus.completed);

    final reloaded = DonoraStore();
    await reloaded.initialize();
    final updated = reloaded.trackings.firstWhere((t) => t.id == firstId);
    expect(updated.status, TrackingStatus.completed);
  });

  test('DonoraStore manages and persists real-time notifications', () async {
    final store = DonoraStore();
    await store.initialize();
    final initialUnread = store.unreadNotificationCount;
    expect(initialUnread, greaterThan(0));

    await store.addNotification(
      type: NotificationType.message,
      title: 'New Message',
      body: 'Pickup confirmed for 5 PM.',
    );
    expect(store.unreadNotificationCount, initialUnread + 1);

    await store.markAllNotificationsRead();
    final reloaded = DonoraStore();
    await reloaded.initialize();
    expect(reloaded.unreadNotificationCount, 0);
  });

  test('DonoraStore manages and persists complaints for Admin Dashboard',
      () async {
    final store = DonoraStore();
    await store.initialize();
    final initialCount = store.complaints.length;
    expect(initialCount, greaterThan(0));

    final created = await store.addComplaint(
      subject: 'Late Pickup',
      description: 'Pickup arrived 1 hour late.',
      reporterName: 'Ananya Sharma',
      targetLabel: 'TRK-2026-101',
    );
    expect(store.complaints.length, initialCount + 1);

    await store.updateComplaintStatus(
      created.id,
      ComplaintStatus.resolved,
      resolutionNote: 'Confirmed with volunteer.',
    );

    final reloaded = DonoraStore();
    await reloaded.initialize();
    final match = reloaded.complaints.firstWhere((c) => c.id == created.id);
    expect(match.status, ComplaintStatus.resolved);
    expect(match.resolutionNote, 'Confirmed with volunteer.');

    await reloaded.deleteComplaint(created.id);
    expect(reloaded.complaints.length, initialCount);
  });

  test('SpamGuard blocks rapid duplicates and reportUser files admin complaint',
      () async {
    final store = DonoraStore();
    await store.initialize();
    final initialComplaints = store.complaints.length;

    final first = await store.reportUser(
      targetName: 'Test User',
      reason: 'No-Show at Pickup',
      details: 'Did not arrive at scheduled pickup time.',
      reporterName: 'Ananya Sharma',
    );
    expect(first.allowed, isTrue);
    expect(store.complaints.length, initialComplaints + 1);

    final rapidDuplicate = await store.reportUser(
      targetName: 'Test User',
      reason: 'No-Show at Pickup',
      details: 'Did not arrive at scheduled pickup time.',
      reporterName: 'Ananya Sharma',
    );
    expect(rapidDuplicate.allowed, isFalse);
  });

  test('FirebaseService and MessagingService fall back safely when unconfigured',
      () async {
    final firebase = FirebaseService();
    final available = await firebase.initialize();
    expect(firebase.isInitialized, isTrue);
    expect(available, isFalse);

    final messaging = MessagingService(firebaseService: firebase);
    await messaging.initialize();
    expect(messaging.fcmToken, isNull);
    await messaging.dispose();
  });
}
