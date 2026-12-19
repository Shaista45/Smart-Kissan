class User {
  final String? id;
  final String fullName;
  final String fullNameUr;
  final String email;
  final String location;
  final String locationUr;
  final List<String> primaryCrops;

  const User({
    this.id,
    required this.fullName,
    this.fullNameUr = '',
    required this.email,
    required this.location,
    this.locationUr = '',
    this.primaryCrops = const ['Maize', 'Sorghum'],
  });

  factory User.guest() => const User(
    fullName: 'Guest Farmer',
    fullNameUr: 'مہمان کسان',
    email: '',
    location: 'Lahore, Pakistan',
    locationUr: 'لاہور، پاکستان',
  );

  User copyWith({
    String? id,
    String? fullName,
    String? fullNameUr,
    String? email,
    String? location,
    String? locationUr,
    List<String>? primaryCrops,
  }) {
    return User(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      fullNameUr: fullNameUr ?? this.fullNameUr,
      email: email ?? this.email,
      location: location ?? this.location,
      locationUr: locationUr ?? this.locationUr,
      primaryCrops: primaryCrops ?? this.primaryCrops,
    );
  }

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'full_name': fullName,
    'full_name_ur': fullNameUr,
    'email': email,
    'location': location,
    'location_ur': locationUr,
    'primary_crops': primaryCrops,
  };

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'] as String?,
    fullName: (json['full_name'] as String?) ?? 'Guest Farmer',
    fullNameUr: (json['full_name_ur'] as String?) ?? '',
    email: (json['email'] as String?) ?? '',
    location: (json['location'] as String?) ?? 'Lahore, Pakistan',
    locationUr: (json['location_ur'] as String?) ?? '',
    primaryCrops: List<String>.from(
      json['primary_crops'] as List<dynamic>? ?? const ['Maize', 'Sorghum'],
    ),
  );
}
