import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../models/app_settings.dart';
import '../models/campaign.dart';
import '../models/donation.dart';
import '../models/donor.dart';
import '../services/seed_data.dart';
import '../services/storage_service.dart';
import '../utils/id_generator.dart';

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
  DonoraStore({StorageService? storageService})
      : _storage = storageService ?? StorageService();

  final StorageService _storage;

  List<Donor> _donors = [];
  List<Campaign> _campaigns = [];
  List<Donation> _donations = [];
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
      _settings = snapshot.settings;
    } else {
      _donors = SeedData.donors();
      _campaigns = SeedData.campaigns();
      _donations = SeedData.donations();
      _settings = snapshot.settings;
      await _storage.saveAll(
        donors: _donors,
        campaigns: _campaigns,
        donations: _donations,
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
          campLookup[donation.campaignId]?.category ?? CampaignCategory.community;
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

  Future<void> updateSettings(AppSettings updated) async {
    _settings = updated;
    notifyListeners();
    await _storage.saveSettings(_settings);
  }

  Future<void> resetDemoData() async {
    _donors = SeedData.donors();
    _campaigns = SeedData.campaigns();
    _donations = SeedData.donations();
    notifyListeners();
    await _storage.saveAll(
      donors: _donors,
      campaigns: _campaigns,
      donations: _donations,
      settings: _settings,
    );
  }

  Future<void> clearAllData() async {
    _donors = [];
    _campaigns = [];
    _donations = [];
    notifyListeners();
    await _storage.saveAll(
      donors: _donors,
      campaigns: _campaigns,
      donations: _donations,
      settings: _settings,
    );
  }
}
