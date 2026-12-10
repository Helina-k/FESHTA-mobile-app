import '../models/catalog_item_model.dart';
import '../models/chat_message_model.dart';
import '../models/event_booking_model.dart';
import '../models/user_model.dart';

abstract final class MockData {
  static final List<AppUser> users = [
    const AppUser(
      id: 'cust-1',
      fullName: 'Selamawit Tadesse',
      email: 'selam@feshta.et',
      phone: '+251 911 234 567',
      role: UserRole.customer,
    ),
    const AppUser(
      id: 'cust-2',
      fullName: 'Dawit Bekele',
      email: 'dawit.b@gmail.com',
      phone: '+251 912 345 678',
      role: UserRole.customer,
    ),
    const AppUser(
      id: 'cust-3',
      fullName: 'Hanna Mekonnen',
      email: 'hanna.m@outlook.com',
      phone: '+251 913 456 789',
      role: UserRole.customer,
      isActive: false,
    ),
    const AppUser(
      id: 'ops-1',
      fullName: 'Yonas Kebede',
      email: 'yonas.ops@feshta.et',
      phone: '+251 911 888 111',
      role: UserRole.operations,
      department: 'Senior Event Coordinator',
    ),
    const AppUser(
      id: 'ops-2',
      fullName: 'Meron Alemu',
      email: 'meron.ops@feshta.et',
      phone: '+251 911 888 222',
      role: UserRole.operations,
      department: 'Catering & Venue Lead',
    ),
    const AppUser(
      id: 'admin-1',
      fullName: 'Abebe Girma',
      email: 'admin@feshta.et',
      phone: '+251 911 000 001',
      role: UserRole.admin,
      department: 'System Administrator',
    ),
  ];

  static const List<CatalogItem> catalogItems = [
    // Food
    CatalogItem(
      id: 'food-1',
      name: 'Royal Ethiopian & Continental Buffet',
      description:
          'Traditional Doro Wat, Kitfo, Shiro, plus grilled medallions & pasta stations.',
      category: CatalogCategory.food,
      price: 1200,
      unit: 'per guest',
      isPopular: true,
    ),
    CatalogItem(
      id: 'food-2',
      name: 'Gourmet Plated 3-Course Dinner',
      description:
          'Artisanal starter, chef-curated main course, and signature dessert.',
      category: CatalogCategory.food,
      price: 1650,
      unit: 'per guest',
    ),
    CatalogItem(
      id: 'food-3',
      name: 'Cocktail Canapés & Grazing Table',
      description:
          '12 varieties of hot & cold hors d\'oeuvres for networking and receptions.',
      category: CatalogCategory.food,
      price: 850,
      unit: 'per guest',
    ),
    // Drinks
    CatalogItem(
      id: 'drink-1',
      name: 'Signature Mocktail & Coffee Ceremony',
      description:
          'Traditional Ethiopian Buna ceremony with fresh seasonal mocktails.',
      category: CatalogCategory.drinks,
      price: 450,
      unit: 'per guest',
      isPopular: true,
    ),
    CatalogItem(
      id: 'drink-2',
      name: 'Premium Open Bar & Tej Selection',
      description:
          'Curated wines, spirits, craft cocktails, and aged honey wine.',
      category: CatalogCategory.drinks,
      price: 950,
      unit: 'per guest',
    ),
    // Decoration
    CatalogItem(
      id: 'deco-1',
      name: 'Champagne & Ivory Floral Archway',
      description:
          'Fresh white roses, eucalyptus, gold candelabras, and silk table runners.',
      category: CatalogCategory.decoration,
      price: 45000,
      unit: 'package',
      isPopular: true,
    ),
    CatalogItem(
      id: 'deco-2',
      name: 'Modern Minimalist Stage & Lighting',
      description:
          'Warm ambient uplighting, custom monogram backdrop, and lounge seating.',
      category: CatalogCategory.decoration,
      price: 38000,
      unit: 'package',
    ),
    // Entertainment
    CatalogItem(
      id: 'ent-1',
      name: 'Live Ethio-Jazz Quintet',
      description:
          '3-hour live performance with full sound engineering and stage setup.',
      category: CatalogCategory.entertainment,
      price: 35000,
      unit: 'flat fee',
      isPopular: true,
    ),
    CatalogItem(
      id: 'ent-2',
      name: 'Professional DJ & MC Duo',
      description:
          'Bilingual MC, curated playlist, and club-grade audio system.',
      category: CatalogCategory.entertainment,
      price: 22000,
      unit: 'flat fee',
    ),
    // Venues
    CatalogItem(
      id: 'venue-1',
      name: 'Sheraton Addis – Lalibela Ballroom',
      description:
          'Grand luxury ballroom with crystal chandeliers and private terrace.',
      category: CatalogCategory.venue,
      price: 120000,
      unit: 'per day',
      capacity: 450,
      isPopular: true,
    ),
    CatalogItem(
      id: 'venue-2',
      name: 'Kuriftu Entoto Forest Pavilion',
      description:
          'Scenic mountain-view glass pavilion surrounded by eucalyptus forest.',
      category: CatalogCategory.venue,
      price: 85000,
      unit: 'per day',
      capacity: 220,
    ),
    CatalogItem(
      id: 'venue-3',
      name: 'Skylight Rooftop Garden',
      description:
          'Open-air city skyline terrace ideal for sunset cocktails and galas.',
      category: CatalogCategory.venue,
      price: 95000,
      unit: 'per day',
      capacity: 300,
    ),
  ];

  static const List<EventPackage> packages = [
    EventPackage(
      id: 'pkg-1',
      name: 'The Ivory Royal Wedding',
      tagline: 'Timeless elegance with full-service coordination',
      eventType: 'Wedding',
      basePrice: 380000,
      guestRange: '150 – 300 Guests',
      includedServices: [
        'Royal Ethiopian & Continental Buffet',
        'Champagne & Ivory Floral Archway',
        'Live Ethio-Jazz Quintet',
        'Dedicated FESHTA Lead Coordinator',
      ],
      isFeatured: true,
    ),
    EventPackage(
      id: 'pkg-2',
      name: 'Executive Summit & Gala',
      tagline: 'Polished corporate hosting with seamless AV',
      eventType: 'Corporate',
      basePrice: 210000,
      guestRange: '80 – 200 Guests',
      includedServices: [
        'Cocktail Canapés & Grazing Table',
        'Modern Minimalist Stage & Lighting',
        'Signature Mocktail & Coffee Ceremony',
      ],
      isFeatured: true,
    ),
    EventPackage(
      id: 'pkg-3',
      name: 'Intimate Milestone Soirée',
      tagline: 'Warm, curated celebration for birthdays & anniversaries',
      eventType: 'Birthday',
      basePrice: 115000,
      guestRange: '30 – 80 Guests',
      includedServices: [
        'Gourmet Plated 3-Course Dinner',
        'Professional DJ & MC Duo',
        'Custom Table Styling',
      ],
    ),
  ];

  static final List<EventBooking> bookings = [
    EventBooking(
      id: 'BK-2026-014',
      title: 'Selam & Brook Wedding',
      eventType: 'Wedding',
      customerId: 'cust-1',
      customerName: 'Selamawit Tadesse',
      eventDate: DateTime(2026, 12, 26),
      guestCount: 220,
      venueName: 'Sheraton Addis – Lalibela Ballroom',
      selectedServices: [
        'Royal Ethiopian & Continental Buffet',
        'Champagne & Ivory Floral Archway',
        'Live Ethio-Jazz Quintet',
      ],
      totalBudget: 480000,
      estimatedCost: 464000,
      status: BookingStatus.confirmed,
      notes: 'Prefer white & champagne gold table linens.',
    ),
    EventBooking(
      id: 'BK-2026-019',
      title: 'TechBridge Annual Gala',
      eventType: 'Corporate',
      customerId: 'cust-2',
      customerName: 'Dawit Bekele',
      eventDate: DateTime(2027, 1, 14),
      guestCount: 150,
      venueName: 'Skylight Rooftop Garden',
      selectedServices: [
        'Cocktail Canapés & Grazing Table',
        'Modern Minimalist Stage & Lighting',
        'Professional DJ & MC Duo',
      ],
      totalBudget: 300000,
      estimatedCost: 282500,
      status: BookingStatus.pending,
      notes: 'Need wireless lapel mics for 3 keynote speakers.',
    ),
    EventBooking(
      id: 'BK-2026-008',
      title: 'Tadesse 60th Birthday',
      eventType: 'Birthday',
      customerId: 'cust-1',
      customerName: 'Selamawit Tadesse',
      eventDate: DateTime(2026, 11, 18),
      guestCount: 65,
      venueName: 'Kuriftu Entoto Forest Pavilion',
      selectedServices: [
        'Gourmet Plated 3-Course Dinner',
        'Signature Mocktail & Coffee Ceremony',
      ],
      totalBudget: 230000,
      estimatedCost: 221500,
      status: BookingStatus.completed,
    ),
  ];

  static final List<ChatMessage> chatMessages = [
    ChatMessage(
      id: 'm-1',
      senderName: 'Yonas Kebede (FESHTA)',
      isFromCustomer: false,
      text:
          'Selam! Welcome to FESHTA Concierge. Your floral mockup for Dec 26 is ready for review.',
      timestamp: DateTime(2026, 12, 10, 10, 15),
    ),
    ChatMessage(
      id: 'm-2',
      senderName: 'Selamawit Tadesse',
      isFromCustomer: true,
      text:
          'Thank you Yonas! Can we also add 20 extra guests to the buffet count?',
      timestamp: DateTime(2026, 12, 10, 10, 22),
    ),
    ChatMessage(
      id: 'm-3',
      senderName: 'Yonas Kebede (FESHTA)',
      isFromCustomer: false,
      text:
          'Of course! I have updated your catering estimate and notified our kitchen team.',
      timestamp: DateTime(2026, 12, 10, 10, 25),
    ),
  ];

  static final List<AppNotification> notifications = [
    AppNotification(
      id: 'n-1',
      title: 'Booking Confirmed',
      body: 'Selam & Brook Wedding (BK-2026-014) has been confirmed by Operations.',
      timestamp: DateTime(2026, 12, 10, 9, 30),
    ),
    AppNotification(
      id: 'n-2',
      title: 'New Message from Concierge',
      body: 'Yonas Kebede sent you an update regarding your floral mockup.',
      timestamp: DateTime(2026, 12, 10, 10, 25),
    ),
    AppNotification(
      id: 'n-3',
      title: 'Payment Milestone Reminder',
      body: '50% deposit for Sheraton Addis venue is due 14 days before event.',
      timestamp: DateTime(2026, 12, 9, 16, 0),
      isRead: true,
    ),
  ];
}
