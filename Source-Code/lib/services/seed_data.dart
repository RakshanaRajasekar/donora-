import '../core/constants.dart';
import '../models/campaign.dart';
import '../models/donation.dart';
import '../models/app_notification.dart';
import '../models/chat_message.dart';
import '../models/complaint.dart';
import '../models/donation_connection.dart';
import '../models/donation_tracking.dart';
import '../models/donation_post.dart';
import '../models/donation_request.dart';
import '../models/donor.dart';

abstract final class SeedData {
  static List<Donor> donors({DateTime? now}) {
    final base = now ?? DateTime.now();
    return [
      Donor(
        id: 'donor_1',
        name: 'Ananya Sharma',
        email: 'ananya.sharma@example.org',
        phone: '+91 98201 44512',
        city: 'Bengaluru',
        organization: 'BrightPath Labs',
        notes: 'Prefers quarterly education updates and digital receipts.',
        joinedAt: base.subtract(const Duration(days: 220)),
      ),
      Donor(
        id: 'donor_2',
        name: 'Daniel Brooks',
        email: 'daniel.brooks@example.org',
        phone: '+1 415 555 0194',
        city: 'San Francisco',
        organization: 'Northstar Ventures',
        notes: 'Annual matching gift supporter for clean water drives.',
        joinedAt: base.subtract(const Duration(days: 190)),
      ),
      Donor(
        id: 'donor_3',
        name: 'Meera Nair',
        email: 'meera.nair@example.org',
        phone: '+91 94440 77821',
        city: 'Chennai',
        notes: 'Monthly recurring sponsor for maternal healthcare.',
        joinedAt: base.subtract(const Duration(days: 155)),
      ),
      Donor(
        id: 'donor_4',
        name: 'Lucas Meyer',
        email: 'lucas.meyer@example.org',
        phone: '+49 151 555 8291',
        city: 'Munich',
        organization: 'GreenLeaf Collective',
        notes: 'Focused on reforestation and climate resilience.',
        joinedAt: base.subtract(const Duration(days: 120)),
      ),
      Donor(
        id: 'donor_5',
        name: 'Priya Patel',
        email: 'priya.patel@example.org',
        phone: '+1 646 555 0148',
        city: 'New York',
        notes: 'Often contributes to emergency relief appeals.',
        joinedAt: base.subtract(const Duration(days: 84)),
      ),
      Donor(
        id: 'donor_6',
        name: 'Omar Hassan',
        email: 'omar.hassan@example.org',
        phone: '+44 7700 900412',
        city: 'London',
        organization: 'Harbor Civic Trust',
        notes: 'First-time community kitchen donor, interested in volunteering.',
        joinedAt: base.subtract(const Duration(days: 28)),
      ),
    ];
  }

  static List<Campaign> campaigns({DateTime? now}) {
    final base = now ?? DateTime.now();
    return [
      Campaign(
        id: 'camp_1',
        title: 'Community Food & Meal Kits',
        description:
            'Distributing nutritious dry ration packs and daily warm meals to families in need.',
        category: CampaignCategory.food,
        goalAmount: 15000,
        startDate: base.subtract(const Duration(days: 90)),
        endDate: base.add(const Duration(days: 42)),
        status: CampaignStatus.active,
        isUrgent: true,
      ),
      Campaign(
        id: 'camp_2',
        title: 'Student Educational Materials',
        description:
            'Providing notebooks, backpacks, stationery kits, and lab tools for 120 rural students.',
        category: CampaignCategory.educationalMaterials,
        goalAmount: 12000,
        startDate: base.subtract(const Duration(days: 110)),
        endDate: base.add(const Duration(days: 65)),
        status: CampaignStatus.active,
      ),
      Campaign(
        id: 'camp_3',
        title: 'Essential Medical Supplies',
        description:
            'Stocking local community clinics with first-aid kits, medicines, and maternal care supplies.',
        category: CampaignCategory.medicalSupplies,
        goalAmount: 10000,
        startDate: base.subtract(const Duration(days: 75)),
        endDate: base.add(const Duration(days: 24)),
        status: CampaignStatus.active,
        isUrgent: true,
      ),
      Campaign(
        id: 'camp_4',
        title: 'Winter Clothes Drive',
        description:
            'Collecting clean coats, blankets, and everyday clothing for shelters and senior homes.',
        category: CampaignCategory.clothes,
        goalAmount: 6000,
        startDate: base.subtract(const Duration(days: 140)),
        endDate: base.subtract(const Duration(days: 10)),
        status: CampaignStatus.completed,
      ),
      Campaign(
        id: 'camp_5',
        title: 'Shelter Household Essentials',
        description:
            'Supplying cookware, bedding, solar lamps, and hygiene kits for displaced families.',
        category: CampaignCategory.householdItems,
        goalAmount: 8000,
        startDate: base.subtract(const Duration(days: 40)),
        endDate: base.add(const Duration(days: 18)),
        status: CampaignStatus.active,
      ),
      Campaign(
        id: 'camp_6',
        title: 'Neighborhood Library Books',
        description:
            'Gathering storybooks, exam guides, and reference books for three youth reading rooms.',
        category: CampaignCategory.books,
        goalAmount: 5000,
        startDate: base.subtract(const Duration(days: 30)),
        endDate: base.add(const Duration(days: 50)),
        status: CampaignStatus.active,
      ),
      Campaign(
        id: 'camp_7',
        title: 'General Community Support',
        description:
            'Flexible support covering transport, packaging, and miscellaneous urgent neighborhood needs.',
        category: CampaignCategory.others,
        goalAmount: 4000,
        startDate: base.subtract(const Duration(days: 20)),
        endDate: base.add(const Duration(days: 75)),
        status: CampaignStatus.active,
      ),
    ];
  }

  static List<Donation> donations({DateTime? now}) {
    final base = now ?? DateTime.now();
    return [
      Donation(
        id: 'don_1',
        receiptNumber: 'DNR-202612-1041',
        donorId: 'donor_2',
        campaignId: 'camp_1',
        amount: 2500,
        date: base.subtract(const Duration(days: 2)),
        paymentMethod: PaymentMethod.bankTransfer,
        status: DonationStatus.completed,
        referenceCode: 'WIRE-88412',
        notes: 'Q4 matching contribution for Phase 2 wells.',
      ),
      Donation(
        id: 'don_2',
        receiptNumber: 'DNR-202612-1042',
        donorId: 'donor_1',
        campaignId: 'camp_2',
        amount: 1200,
        date: base.subtract(const Duration(days: 5)),
        paymentMethod: PaymentMethod.upi,
        status: DonationStatus.completed,
        frequency: DonationFrequency.quarterly,
        referenceCode: 'UPI-602198',
        notes: 'Covers two semester scholarships.',
      ),
      Donation(
        id: 'don_3',
        receiptNumber: 'DNR-202612-1043',
        donorId: 'donor_3',
        campaignId: 'camp_3',
        amount: 450,
        date: base.subtract(const Duration(days: 9)),
        paymentMethod: PaymentMethod.card,
        status: DonationStatus.completed,
        frequency: DonationFrequency.monthly,
        referenceCode: 'CARD-4490',
      ),
      Donation(
        id: 'don_4',
        receiptNumber: 'DNR-202612-1044',
        donorId: 'donor_5',
        campaignId: 'camp_5',
        amount: 750,
        date: base.subtract(const Duration(days: 14)),
        paymentMethod: PaymentMethod.card,
        status: DonationStatus.pending,
        referenceCode: 'AUTH-9912',
        notes: 'Awaiting settlement confirmation.',
      ),
      Donation(
        id: 'don_5',
        receiptNumber: 'DNR-202611-1038',
        donorId: 'donor_4',
        campaignId: 'camp_4',
        amount: 1800,
        date: base.subtract(const Duration(days: 34)),
        paymentMethod: PaymentMethod.bankTransfer,
        status: DonationStatus.completed,
        referenceCode: 'SEPA-33104',
        notes: 'Sponsored 750 native saplings.',
      ),
      Donation(
        id: 'don_6',
        receiptNumber: 'DNR-202611-1035',
        donorId: 'donor_1',
        campaignId: 'camp_1',
        amount: 950,
        date: base.subtract(const Duration(days: 42)),
        paymentMethod: PaymentMethod.upi,
        status: DonationStatus.completed,
        referenceCode: 'UPI-581022',
      ),
      Donation(
        id: 'don_7',
        receiptNumber: 'DNR-202610-1029',
        donorId: 'donor_2',
        campaignId: 'camp_2',
        amount: 1600,
        date: base.subtract(const Duration(days: 68)),
        paymentMethod: PaymentMethod.bankTransfer,
        status: DonationStatus.completed,
        referenceCode: 'WIRE-77201',
      ),
      Donation(
        id: 'don_8',
        receiptNumber: 'DNR-202610-1024',
        donorId: 'donor_3',
        campaignId: 'camp_3',
        amount: 450,
        date: base.subtract(const Duration(days: 72)),
        paymentMethod: PaymentMethod.card,
        status: DonationStatus.completed,
        frequency: DonationFrequency.monthly,
        referenceCode: 'CARD-4490',
      ),
      Donation(
        id: 'don_9',
        receiptNumber: 'DNR-202609-1018',
        donorId: 'donor_5',
        campaignId: 'camp_4',
        amount: 600,
        date: base.subtract(const Duration(days: 96)),
        paymentMethod: PaymentMethod.upi,
        status: DonationStatus.completed,
        isAnonymous: true,
        referenceCode: 'UPI-410089',
        notes: 'Donor requested anonymous public credit.',
      ),
      Donation(
        id: 'don_10',
        receiptNumber: 'DNR-202609-1011',
        donorId: 'donor_6',
        campaignId: 'camp_5',
        amount: 220,
        date: base.subtract(const Duration(days: 122)),
        paymentMethod: PaymentMethod.cash,
        status: DonationStatus.completed,
        notes: 'Collected at harbor neighborhood fundraiser.',
      ),
      Donation(
        id: 'don_11',
        receiptNumber: 'DNR-202608-1007',
        donorId: 'donor_4',
        campaignId: 'camp_1',
        amount: 1100,
        date: base.subtract(const Duration(days: 148)),
        paymentMethod: PaymentMethod.bankTransfer,
        status: DonationStatus.completed,
        referenceCode: 'SEPA-29018',
      ),
      Donation(
        id: 'don_12',
        receiptNumber: 'DNR-202608-1002',
        donorId: 'donor_3',
        campaignId: 'camp_2',
        amount: 300,
        date: base.subtract(const Duration(days: 162)),
        paymentMethod: PaymentMethod.check,
        status: DonationStatus.refunded,
        referenceCode: 'CHK-1049',
        notes: 'Duplicate entry refunded to donor.',
      ),
    ];
  }

  static List<DonationPost> donationPosts({DateTime? now}) {
    final base = now ?? DateTime.now();
    return [
      DonationPost(
        id: 'post_1',
        title: 'Fresh Rice & Lentil Grocery Packs',
        description:
            'Sealed family ration bags with rice, dal, cooking oil, and spices. Best before 8 months.',
        category: CampaignCategory.food,
        quantity: 20,
        unit: 'packets',
        condition: ItemCondition.brandNew,
        location: 'Indiranagar, Bengaluru',
        landmark: 'Near Metro Gate 2',
        contactPhone: '+91 98201 44512',
        postedBy: 'Ananya Sharma',
        postedAt: base.subtract(const Duration(hours: 6)),
        photos: const [
          DonationPhoto(
            id: 'ph_1',
            label: 'Ration Packs',
            accentHex: 0xFF0E7C66,
            caption: '20 sealed grocery kits',
          ),
          DonationPhoto(
            id: 'ph_2',
            label: 'Dry Staples',
            accentHex: 0xFF1F8A5B,
            caption: 'Rice & lentil close-up',
          ),
        ],
      ),
      DonationPost(
        id: 'post_2',
        title: 'Warm Jackets & Blankets Bundle',
        description:
            'Clean, freshly laundered winter coats and wool blankets suitable for adults and teenagers.',
        category: CampaignCategory.clothes,
        quantity: 14,
        unit: 'items',
        condition: ItemCondition.gentlyUsed,
        location: 'Anna Nagar, Chennai',
        landmark: 'Opposite Community Park',
        contactPhone: '+91 94440 77821',
        postedBy: 'Meera Nair',
        postedAt: base.subtract(const Duration(days: 1)),
        photos: const [
          DonationPhoto(
            id: 'ph_3',
            label: 'Winter Coats',
            accentHex: 0xFF6B5B95,
            caption: 'Folded & sanitized',
          ),
        ],
      ),
      DonationPost(
        id: 'post_3',
        title: 'High School Science & Math Books',
        description:
            'Clean textbooks, exam prep guides, and geometry sets ready for students.',
        category: CampaignCategory.books,
        quantity: 32,
        unit: 'items',
        condition: ItemCondition.likeNew,
        location: 'Koregaon Park, Pune',
        landmark: 'Lane 6 Library Corner',
        postedBy: 'Riya Verma',
        postedAt: base.subtract(const Duration(days: 2)),
        photos: const [
          DonationPhoto(
            id: 'ph_4',
            label: 'Textbook Stack',
            accentHex: 0xFF2C6E9B,
            caption: 'Grades 9 to 12',
          ),
        ],
      ),
    ];
  }

  static List<DonationRequest> donationRequests({DateTime? now}) {
    final base = now ?? DateTime.now();
    return [
      DonationRequest(
        id: 'req_1',
        title: 'Dry Ration Kits for 15 Families',
        description:
            'Seeking rice, pulses, cooking oil, and wheat flour for daily-wage families affected by seasonal rains.',
        category: CampaignCategory.food,
        quantity: 15,
        fulfilledQuantity: 6,
        unit: 'packets',
        urgency: RequestUrgency.critical,
        location: 'Mylapore, Chennai',
        landmark: 'Near Community Shelter Hall',
        contactPhone: '+91 94440 77821',
        requesterName: 'Harbor Relief Volunteers',
        neededBy: base.add(const Duration(days: 5)),
        createdAt: base.subtract(const Duration(hours: 10)),
        status: DonationRequestStatus.partiallyFulfilled,
      ),
      DonationRequest(
        id: 'req_2',
        title: 'Notebooks & Stationery for Grade 6–8',
        description:
            'Ruled notebooks, pens, geometry boxes, and school bags needed before the new term starts.',
        category: CampaignCategory.educationalMaterials,
        quantity: 40,
        fulfilledQuantity: 10,
        unit: 'sets',
        urgency: RequestUrgency.high,
        location: 'Whitefield, Bengaluru',
        landmark: 'Government Middle School',
        requesterName: 'Vidya Learning Circle',
        neededBy: base.add(const Duration(days: 12)),
        createdAt: base.subtract(const Duration(days: 1)),
        status: DonationRequestStatus.partiallyFulfilled,
      ),
      DonationRequest(
        id: 'req_3',
        title: 'First-Aid & Basic Medicine Packs',
        description:
            'Bandages, antiseptics, ORS sachets, and digital thermometers for our weekly mobile clinic.',
        category: CampaignCategory.medicalSupplies,
        quantity: 25,
        fulfilledQuantity: 0,
        unit: 'boxes',
        urgency: RequestUrgency.high,
        location: 'Dadar West, Mumbai',
        landmark: 'Opposite Municipal Dispensary',
        requesterName: 'CareBridge Clinic',
        neededBy: base.add(const Duration(days: 9)),
        createdAt: base.subtract(const Duration(days: 2)),
        status: DonationRequestStatus.open,
      ),
    ];
  }

  static List<DonationConnection> connections({DateTime? now}) {
    final base = now ?? DateTime.now();
    return [
      DonationConnection(
        id: 'conn_1',
        itemTitle: 'Fresh Rice & Lentil Grocery Packs',
        donorName: 'Ananya Sharma',
        receiverName: 'Harbor Relief Volunteers',
        message: 'We can pick up 10 sealed ration packs for families near Mylapore.',
        location: 'Indiranagar, Bengaluru',
        category: CampaignCategory.food,
        contactPhone: '+91 98201 44512',
        createdAt: base.subtract(const Duration(hours: 3)),
        status: ConnectionStatus.pending,
      ),
      DonationConnection(
        id: 'conn_2',
        itemTitle: 'Notebooks & Stationery for Grade 6–8',
        donorName: 'Daniel Brooks',
        receiverName: 'Vidya Learning Circle',
        message: 'I have 15 unused geometry boxes and notebook sets ready to drop off.',
        location: 'Whitefield, Bengaluru',
        category: CampaignCategory.educationalMaterials,
        contactPhone: '+1 415 555 0194',
        createdAt: base.subtract(const Duration(hours: 14)),
        status: ConnectionStatus.pending,
        isFromDonor: true,
      ),
      DonationConnection(
        id: 'conn_3',
        itemTitle: 'Warm Jackets & Blankets Bundle',
        donorName: 'Meera Nair',
        receiverName: 'Hope Shelter Home',
        message: 'Confirmed pickup at 5 PM opposite Community Park.',
        location: 'Anna Nagar, Chennai',
        category: CampaignCategory.clothes,
        contactPhone: '+91 94440 77821',
        createdAt: base.subtract(const Duration(days: 1)),
        status: ConnectionStatus.accepted,
      ),
    ];
  }

  static List<ChatMessage> chatMessages({DateTime? now}) {
    final base = now ?? DateTime.now();
    return [
      ChatMessage(
        id: 'msg_1',
        connectionId: 'conn_1',
        senderName: 'Harbor Relief Volunteers',
        text: 'Hello Ananya! We saw your rice and lentil packs. Are 10 packs still available?',
        sentAt: base.subtract(const Duration(hours: 2, minutes: 30)),
        isFromCurrentUser: false,
      ),
      ChatMessage(
        id: 'msg_2',
        connectionId: 'conn_1',
        senderName: 'Ananya Sharma',
        text: 'Yes, all 20 packs are sealed and ready. You can pick up 10 near Metro Gate 2.',
        sentAt: base.subtract(const Duration(hours: 2, minutes: 10)),
        isFromCurrentUser: true,
      ),
      ChatMessage(
        id: 'msg_3',
        connectionId: 'conn_3',
        senderName: 'Hope Shelter Home',
        text: 'Thank you so much for the warm jackets and blankets! See you at 5 PM.',
        sentAt: base.subtract(const Duration(hours: 18)),
        isFromCurrentUser: false,
      ),
    ];
  }

  static List<DonationTracking> trackings({DateTime? now}) {
    final base = now ?? DateTime.now();
    return [
      DonationTracking(
        id: 'trk_1',
        trackingCode: 'TRK-2026-101',
        itemTitle: 'Fresh Rice & Lentil Grocery Packs',
        donorName: 'Ananya Sharma',
        receiverName: 'Harbor Relief Volunteers',
        quantitySummary: '10 packets',
        location: 'Indiranagar, Bengaluru',
        category: CampaignCategory.food,
        status: TrackingStatus.inProgress,
        updatedAt: base.subtract(const Duration(hours: 2)),
        notes: 'Volunteer en route for afternoon pickup.',
      ),
      DonationTracking(
        id: 'trk_2',
        trackingCode: 'TRK-2026-102',
        itemTitle: 'Notebooks & Stationery Sets',
        donorName: 'Daniel Brooks',
        receiverName: 'Vidya Learning Circle',
        quantitySummary: '15 sets',
        location: 'Whitefield, Bengaluru',
        category: CampaignCategory.educationalMaterials,
        status: TrackingStatus.accepted,
        updatedAt: base.subtract(const Duration(hours: 9)),
        notes: 'Confirmed for Friday morning drop-off.',
      ),
      DonationTracking(
        id: 'trk_3',
        trackingCode: 'TRK-2026-103',
        itemTitle: 'First-Aid & Medicine Packs',
        donorName: 'CareBridge Partner',
        receiverName: 'Dadar Municipal Clinic',
        quantitySummary: '25 boxes',
        location: 'Dadar West, Mumbai',
        category: CampaignCategory.medicalSupplies,
        status: TrackingStatus.pending,
        updatedAt: base.subtract(const Duration(days: 1)),
        notes: 'Awaiting donor confirmation.',
      ),
      DonationTracking(
        id: 'trk_4',
        trackingCode: 'TRK-2026-104',
        itemTitle: 'Warm Jackets & Blankets Bundle',
        donorName: 'Meera Nair',
        receiverName: 'Hope Shelter Home',
        quantitySummary: '14 items',
        location: 'Anna Nagar, Chennai',
        category: CampaignCategory.clothes,
        status: TrackingStatus.completed,
        updatedAt: base.subtract(const Duration(days: 2)),
        notes: 'Delivered and verified by shelter manager.',
      ),
      DonationTracking(
        id: 'trk_5',
        trackingCode: 'TRK-2026-105',
        itemTitle: 'Household Cookware Set',
        donorName: 'Lucas Meyer',
        receiverName: 'City Aid Center',
        quantitySummary: '4 boxes',
        location: 'Koregaon Park, Pune',
        category: CampaignCategory.householdItems,
        status: TrackingStatus.cancelled,
        updatedAt: base.subtract(const Duration(days: 3)),
        notes: 'Cancelled due to duplicate fulfillment.',
      ),
    ];
  }

  static List<AppNotification> notifications({DateTime? now}) {
    final base = now ?? DateTime.now();
    return [
      AppNotification(
        id: 'notif_1',
        type: NotificationType.newDonation,
        title: 'New Donation Posted',
        body: 'Ananya Sharma posted 20 packets of Fresh Rice & Lentil Grocery Packs.',
        createdAt: base.subtract(const Duration(minutes: 25)),
        isRead: false,
      ),
      AppNotification(
        id: 'notif_2',
        type: NotificationType.donationRequest,
        title: 'Urgent Donation Request',
        body: 'Harbor Relief Volunteers requested 15 Dry Ration Kits in Chennai.',
        createdAt: base.subtract(const Duration(hours: 2)),
        isRead: false,
      ),
      AppNotification(
        id: 'notif_3',
        type: NotificationType.acceptedRequest,
        title: 'Request Accepted',
        body: 'Meera Nair accepted the connection for Warm Jackets & Blankets Bundle.',
        createdAt: base.subtract(const Duration(hours: 5)),
        isRead: false,
      ),
      AppNotification(
        id: 'notif_4',
        type: NotificationType.message,
        title: 'New Message',
        body: 'Harbor Relief Volunteers: "Are 10 packs still available?"',
        createdAt: base.subtract(const Duration(hours: 6)),
        isRead: true,
      ),
      AppNotification(
        id: 'notif_5',
        type: NotificationType.statusUpdate,
        title: 'Tracking Status Updated',
        body: 'TRK-2026-101 is now In Progress — volunteer en route.',
        createdAt: base.subtract(const Duration(hours: 8)),
        isRead: true,
      ),
    ];
  }

  static List<Complaint> complaints({DateTime? now}) {
    final base = now ?? DateTime.now();
    return [
      Complaint(
        id: 'cmp_1',
        subject: 'Delayed Pickup Coordination',
        description:
            'Volunteer arrived 2 hours after the scheduled pickup window for ration packs.',
        reporterName: 'Ananya Sharma',
        targetLabel: 'Pickup · TRK-2026-101',
        createdAt: base.subtract(const Duration(hours: 4)),
        status: ComplaintStatus.open,
      ),
      Complaint(
        id: 'cmp_2',
        subject: 'Unclear Item Quantity Listed',
        description:
            'Post description mentioned 20 books but only 12 were available at drop-off.',
        reporterName: 'Vidya Learning Circle',
        targetLabel: 'Post · High School Books',
        createdAt: base.subtract(const Duration(days: 1)),
        status: ComplaintStatus.inReview,
        resolutionNote: 'Contacted donor to update remaining quantity.',
      ),
      Complaint(
        id: 'cmp_3',
        subject: 'Duplicate Receipt Entry',
        description:
            'Same bank transfer reference was logged twice in the ledger.',
        reporterName: 'Meera Nair',
        targetLabel: 'Donation · DNR-202608-1002',
        createdAt: base.subtract(const Duration(days: 3)),
        status: ComplaintStatus.resolved,
        resolutionNote: 'Duplicate entry marked as Refunded.',
      ),
    ];
  }
}
