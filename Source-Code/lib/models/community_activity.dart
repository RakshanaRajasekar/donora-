import '../core/constants.dart';

class CommunityActivity {
  const CommunityActivity({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    required this.distanceKm,
    required this.dateLabel,
    required this.organizer,
    required this.participants,
    this.isJoined = false,
  });

  final String id;
  final String title;
  final String description;
  final CampaignCategory category;
  final String location;
  final double distanceKm;
  final String dateLabel;
  final String organizer;
  final int participants;
  final bool isJoined;

  CommunityActivity copyWith({
    int? participants,
    bool? isJoined,
  }) {
    return CommunityActivity(
      id: id,
      title: title,
      description: description,
      category: category,
      location: location,
      distanceKm: distanceKm,
      dateLabel: dateLabel,
      organizer: organizer,
      participants: participants ?? this.participants,
      isJoined: isJoined ?? this.isJoined,
    );
  }

  static List<CommunityActivity> defaults() {
    return const [
      CommunityActivity(
        id: 'act_1',
        title: 'Weekend Food Drive & Packing',
        description:
            'Help sort and pack dry ration kits for 60 local families near Indiranagar.',
        category: CampaignCategory.food,
        location: 'Indiranagar, Bengaluru',
        distanceKm: 1.8,
        dateLabel: 'Sat · 9:00 AM',
        organizer: 'BrightPath Volunteers',
        participants: 24,
      ),
      CommunityActivity(
        id: 'act_2',
        title: 'Winter Clothes Sorting Camp',
        description:
            'Fold, categorize, and label donated jackets and blankets for shelter distribution.',
        category: CampaignCategory.clothes,
        location: 'Anna Nagar, Chennai',
        distanceKm: 2.4,
        dateLabel: 'Sun · 10:30 AM',
        organizer: 'Hope Shelter Home',
        participants: 18,
      ),
      CommunityActivity(
        id: 'act_3',
        title: 'School Book Donation Booth',
        description:
            'Collect and organize textbooks and stationery kits for neighborhood youth libraries.',
        category: CampaignCategory.books,
        location: 'Koregaon Park, Pune',
        distanceKm: 3.1,
        dateLabel: 'Wed · 4:00 PM',
        organizer: 'Vidya Learning Circle',
        participants: 15,
      ),
      CommunityActivity(
        id: 'act_4',
        title: 'Community First-Aid Kit Assembly',
        description:
            'Assemble sealed first-aid and hygiene packs for mobile health clinic visits.',
        category: CampaignCategory.medicalSupplies,
        location: 'Dadar West, Mumbai',
        distanceKm: 4.0,
        dateLabel: 'Fri · 5:30 PM',
        organizer: 'CareBridge Clinic',
        participants: 12,
      ),
    ];
  }
}
