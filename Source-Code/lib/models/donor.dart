class Donor {
  const Donor({
    required this.id,
    required this.name,
    required this.email,
    this.phone = '',
    this.city = '',
    this.organization = '',
    this.notes = '',
    required this.joinedAt,
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final String city;
  final String organization;
  final String notes;
  final DateTime joinedAt;

  Donor copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? city,
    String? organization,
    String? notes,
    DateTime? joinedAt,
  }) {
    return Donor(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      city: city ?? this.city,
      organization: organization ?? this.organization,
      notes: notes ?? this.notes,
      joinedAt: joinedAt ?? this.joinedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'phone': phone,
        'city': city,
        'organization': organization,
        'notes': notes,
        'joinedAt': joinedAt.toIso8601String(),
      };

  factory Donor.fromJson(Map<String, dynamic> json) => Donor(
        id: json['id'] as String,
        name: json['name'] as String,
        email: (json['email'] as String?) ?? '',
        phone: (json['phone'] as String?) ?? '',
        city: (json['city'] as String?) ?? '',
        organization: (json['organization'] as String?) ?? '',
        notes: (json['notes'] as String?) ?? '',
        joinedAt: DateTime.tryParse((json['joinedAt'] as String?) ?? '') ?? DateTime.now(),
      );
}
