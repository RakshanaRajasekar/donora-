import 'package:material_ui/material_ui.dart';

import 'constants.dart';

class DonationGuide {
  const DonationGuide({
    required this.id,
    required this.title,
    required this.summary,
    required this.category,
    required this.icon,
    required this.steps,
    required this.keywords,
  });

  final String id;
  final String title;
  final String summary;
  final CampaignCategory category;
  final IconData icon;
  final List<String> steps;
  final List<String> keywords;
}

abstract final class DonationGuidesCatalog {
  static const List<DonationGuide> all = [
    DonationGuide(
      id: 'guide_food',
      title: 'How to Donate Food Safely',
      summary: 'Best practices for packing sealed dry rations and checking expiry dates.',
      category: CampaignCategory.food,
      icon: Icons.restaurant_outlined,
      steps: [
        'Choose non-perishable items like rice, lentils, cooking oil, oats, or sealed dry snacks.',
        'Check that every packet is unopened and has at least 2–3 months before expiry.',
        'Label packs with contents and quantity, and keep them dry during handoff.',
        'Include a pickup landmark and convenient time window when posting.',
      ],
      keywords: ['food', 'ration', 'meal', 'grocery', 'expiry', 'kitchen'],
    ),
    DonationGuide(
      id: 'guide_clothes',
      title: 'Preparing Clothes & Blankets',
      summary: 'Quick checklist to make donated clothing dignified and ready to wear.',
      category: CampaignCategory.clothes,
      icon: Icons.checkroom_outlined,
      steps: [
        'Wash, dry, and fold all clothes and blankets before packing.',
        'Separate items by age group (kids, teens, adults) and season.',
        'Skip heavily torn or stained garments; ensure zippers and buttons work.',
        'Attach clear photos and list approximate sizes in the description.',
      ],
      keywords: ['clothes', 'clothing', 'winter', 'jacket', 'blanket', 'wear'],
    ),
    DonationGuide(
      id: 'guide_books',
      title: 'Donating Books & Educational Materials',
      summary: 'How to organize textbooks, notebooks, and stationery for learners.',
      category: CampaignCategory.educationalMaterials,
      icon: Icons.school_outlined,
      steps: [
        'Group textbooks by grade level or subject (Math, Science, Language).',
        'Bundle unused notebooks, pens, pencils, and geometry tools into student sets.',
        'Ensure pages are intact and readable without missing chapters.',
        'Tag posts under Books or Educational Materials so schools can find them fast.',
      ],
      keywords: ['books', 'school', 'education', 'notebooks', 'stationery', 'study'],
    ),
    DonationGuide(
      id: 'guide_medical',
      title: 'Medical Supplies & Safety Guide',
      summary: 'Handling first-aid kits, hygiene essentials, and basic supplies responsibly.',
      category: CampaignCategory.medicalSupplies,
      icon: Icons.medical_services_outlined,
      steps: [
        'Donate only sealed, unexpired first-aid items, bandages, antiseptics, and ORS packs.',
        'Avoid posting prescription-only medicines without clinic verification.',
        'Store temperature-sensitive items properly before delivery.',
        'Share exact quantities and expiry dates clearly in the post description.',
      ],
      keywords: ['medical', 'health', 'clinic', 'first aid', 'medicine', 'hygiene'],
    ),
    DonationGuide(
      id: 'guide_household',
      title: 'Packing Household Items',
      summary: 'Tips for sharing cookware, bedding, lamps, and daily-use essentials.',
      category: CampaignCategory.householdItems,
      icon: Icons.chair_outlined,
      steps: [
        'Confirm appliances, lamps, or utensils are clean and in safe working order.',
        'Wrap fragile items carefully in newspaper or cloth before boxing.',
        'Note whether pickup assistance is required for heavier items.',
        'Mark condition honestly (New, Like New, Gently Used, or Fair).',
      ],
      keywords: ['household', 'kitchen', 'utensils', 'bedding', 'lamp', 'furniture'],
    ),
    DonationGuide(
      id: 'guide_request',
      title: 'How to Submit an Effective Request',
      summary: 'Write clear donation requests so donors can fulfill urgent needs quickly.',
      category: CampaignCategory.others,
      icon: Icons.campaign_outlined,
      steps: [
        'Use a specific title stating the item and who it helps (e.g., 15 Ration Kits for Families).',
        'Set an accurate quantity, unit, and realistic Needed-By date.',
        'Choose the right urgency level (Reserve Critical for immediate emergencies).',
        'Include a clear drop-off landmark and update fulfillment progress as help arrives.',
      ],
      keywords: ['request', 'help', 'urgent', 'guide', 'how to', 'submit', 'community'],
    ),
  ];
}
