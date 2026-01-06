class User {
  final String id;
  final String name;
  final int age;
  final String photoUrl;
  final String bio;
  final double distance;
  final List<String> interests;
  final double openness;
  final double conscientiousness;
  final double extraversion;
  final double agreeableness;
  final double neuroticism;

  User({
    required this.id,
    required this.name,
    required this.age,
    required this.photoUrl,
    required this.bio,
    required this.distance,
    required this.interests,
    this.openness = 0.0,
    this.conscientiousness = 0.0,
    this.extraversion = 0.0,
    this.agreeableness = 0.0,
    this.neuroticism = 0.0,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'].toString(),
      name: json['name'],
      age: json['age'],
      photoUrl: json['photoUrl'] ?? '', // Handle null if necessary
      bio: json['bio'] ?? '',
      distance: (json['distance'] ?? 0).toDouble(), // Default 0 if missing from backend
      interests: List<String>.from(json['interests'] ?? []),
      openness: (json['trait_openness'] ?? 0).toDouble(),
      conscientiousness: (json['trait_conscientiousness'] ?? 0).toDouble(),
      extraversion: (json['trait_extraversion'] ?? 0).toDouble(),
      agreeableness: (json['trait_agreeableness'] ?? 0).toDouble(),
      neuroticism: (json['trait_neuroticism'] ?? 0).toDouble(),
    );
  }
}
