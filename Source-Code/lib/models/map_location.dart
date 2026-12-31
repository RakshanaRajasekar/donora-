import 'package:material_ui/material_ui.dart';

enum MapPinType {
  donor('Donors', Color(0xFF0E7C66), Icons.volunteer_activism_outlined),
  receiver('Receivers', Color(0xFFD9772B), Icons.groups_outlined),
  donation('Locations', Color(0xFF2C6E9B), Icons.location_on_outlined);

  const MapPinType(this.label, this.color, this.icon);

  final String label;
  final Color color;
  final IconData icon;
}

class MapPin {
  const MapPin({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.address,
    required this.type,
    required this.latitude,
    required this.longitude,
    required this.distanceKm,
    required this.mapX,
    required this.mapY,
    this.contactPhone = '',
  });

  final String id;
  final String title;
  final String subtitle;
  final String address;
  final MapPinType type;
  final double latitude;
  final double longitude;
  final double distanceKm;

  /// Normalized position (0.1 .. 0.9) on the interactive preview map canvas.
  final double mapX;
  final double mapY;
  final String contactPhone;

  String get googleMapsUrl =>
      'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude';

  static List<MapPin> samplePins() {
    return const [
      MapPin(
        id: 'pin_1',
        title: 'Ananya Sharma',
        subtitle: '20 Rice & Lentil Grocery Packs',
        address: 'Indiranagar, Bengaluru',
        type: MapPinType.donor,
        latitude: 12.9719,
        longitude: 77.6412,
        distanceKm: 1.4,
        mapX: 0.28,
        mapY: 0.30,
        contactPhone: '+91 98201 44512',
      ),
      MapPin(
        id: 'pin_2',
        title: 'Harbor Relief Volunteers',
        subtitle: 'Needs 15 Dry Ration Kits',
        address: 'Mylapore, Chennai',
        type: MapPinType.receiver,
        latitude: 13.0339,
        longitude: 80.2619,
        distanceKm: 2.1,
        mapX: 0.72,
        mapY: 0.34,
        contactPhone: '+91 94440 77821',
      ),
      MapPin(
        id: 'pin_3',
        title: 'Donora Community Hub',
        subtitle: 'Drop-off & Sorting Center',
        address: 'Koramangala, Bengaluru',
        type: MapPinType.donation,
        latitude: 12.9352,
        longitude: 77.6245,
        distanceKm: 0.9,
        mapX: 0.50,
        mapY: 0.52,
        contactPhone: '+91 80411 22334',
      ),
      MapPin(
        id: 'pin_4',
        title: 'Meera Nair',
        subtitle: '14 Warm Jackets & Blankets',
        address: 'Anna Nagar, Chennai',
        type: MapPinType.donor,
        latitude: 13.0850,
        longitude: 80.2101,
        distanceKm: 3.2,
        mapX: 0.24,
        mapY: 0.68,
        contactPhone: '+91 94440 77821',
      ),
      MapPin(
        id: 'pin_5',
        title: 'Vidya Learning Circle',
        subtitle: 'Needs 40 Stationery Sets',
        address: 'Whitefield, Bengaluru',
        type: MapPinType.receiver,
        latitude: 12.9698,
        longitude: 77.7499,
        distanceKm: 4.5,
        mapX: 0.76,
        mapY: 0.66,
      ),
    ];
  }
}
