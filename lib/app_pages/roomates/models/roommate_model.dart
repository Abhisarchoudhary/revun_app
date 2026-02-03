import 'package:equatable/equatable.dart';

class RoommateModel extends Equatable {
  final String id;
  final String name;
  final String age;
  final String occupation;
  final String location;
  final String profileImageUrl;
  final String bio;
  final List<String> interests;
  final bool isBookmarked;
  final bool isOnline;
  final double compatibilityScore;
  final String budget;
  final String moveInDate;
  final String preferredLocation;

  const RoommateModel({
    required this.id,
    required this.name,
    required this.age,
    required this.occupation,
    required this.location,
    required this.profileImageUrl,
    required this.bio,
    required this.interests,
    this.isBookmarked = false,
    this.isOnline = false,
    this.compatibilityScore = 0.0,
    required this.budget,
    required this.moveInDate,
    required this.preferredLocation,
  });

  RoommateModel copyWith({
    String? id,
    String? name,
    String? age,
    String? occupation,
    String? location,
    String? profileImageUrl,
    String? bio,
    List<String>? interests,
    bool? isBookmarked,
    bool? isOnline,
    double? compatibilityScore,
    String? budget,
    String? moveInDate,
    String? preferredLocation,
  }) {
    return RoommateModel(
      id: id ?? this.id,
      name: name ?? this.name,
      age: age ?? this.age,
      occupation: occupation ?? this.occupation,
      location: location ?? this.location,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      bio: bio ?? this.bio,
      interests: interests ?? this.interests,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      isOnline: isOnline ?? this.isOnline,
      compatibilityScore: compatibilityScore ?? this.compatibilityScore,
      budget: budget ?? this.budget,
      moveInDate: moveInDate ?? this.moveInDate,
      preferredLocation: preferredLocation ?? this.preferredLocation,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    age,
    occupation,
    location,
    profileImageUrl,
    bio,
    interests,
    isBookmarked,
    isOnline,
    compatibilityScore,
    budget,
    moveInDate,
    preferredLocation,
  ];
}
