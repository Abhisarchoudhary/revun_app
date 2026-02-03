// To parse this JSON data, do
//
//     final googleReviewModel = googleReviewModelFromJson(jsonString);

import 'dart:convert';

GoogleReviewModel googleReviewModelFromJson(String str) => GoogleReviewModel.fromJson(json.decode(str));

String googleReviewModelToJson(GoogleReviewModel data) => json.encode(data.toJson());

class GoogleReviewModel {
  List<dynamic>? htmlAttributions;
  Result? result;
  String? status;

  GoogleReviewModel({
    this.htmlAttributions,
    this.result,
    this.status,
  });

  factory GoogleReviewModel.fromJson(Map<String, dynamic> json) => GoogleReviewModel(
    htmlAttributions: json["html_attributions"] == null ? [] : List<dynamic>.from(json["html_attributions"]!.map((x) => x)),
    result: json["result"] == null ? null : Result.fromJson(json["result"]),
    status: json["status"],
  );

  Map<String, dynamic> toJson() => {
    "html_attributions": htmlAttributions == null ? [] : List<dynamic>.from(htmlAttributions!.map((x) => x)),
    "result": result?.toJson(),
    "status": status,
  };
}

class Result {
  String? formattedPhoneNumber;
  Geometry? geometry;
  EditorialSummary? editorialSummary;
  double? rating;
  List<Review>? reviews;
  int? userRatingsTotal;
  String? website;

  Result({
    this.formattedPhoneNumber,
    this.geometry,
    this.editorialSummary,
    this.rating,
    this.reviews,
    this.userRatingsTotal,
    this.website,
  });

  factory Result.fromJson(Map<String, dynamic> json) => Result(
    formattedPhoneNumber: json["formatted_phone_number"],
    geometry: json["geometry"] == null ? null : Geometry.fromJson(json["geometry"]),
    editorialSummary: json["editorial_summary"] == null ? null : EditorialSummary.fromJson(json["editorial_summary"]),
    rating: json["rating"]?.toDouble(),
    reviews: json["reviews"] == null ? [] : List<Review>.from(json["reviews"]!.map((x) => Review.fromJson(x))),
    userRatingsTotal: json["user_ratings_total"],
    website: json["website"],
  );

  Map<String, dynamic> toJson() => {
    "formatted_phone_number": formattedPhoneNumber,
    "geometry": geometry?.toJson(),
    "editorial_summary": editorialSummary?.toJson(),
    "rating": rating,
    "reviews": reviews == null ? [] : List<dynamic>.from(reviews!.map((x) => x.toJson())),
    "user_ratings_total": userRatingsTotal,
    "website": website,
  };
}
class EditorialSummary {
  String? language;
  String? overview;

  EditorialSummary({
    this.language,
    this.overview,
  });

  factory EditorialSummary.fromJson(Map<String, dynamic> json) => EditorialSummary(
    language: json["language"],
    overview: json["overview"],
  );

  Map<String, dynamic> toJson() => {
    "language": language,
    "overview": overview,
  };
}

class Geometry {
  Location? location;
  Viewport? viewport;

  Geometry({
    this.location,
    this.viewport,
  });

  factory Geometry.fromJson(Map<String, dynamic> json) => Geometry(
    location: json["location"] == null ? null : Location.fromJson(json["location"]),
    viewport: json["viewport"] == null ? null : Viewport.fromJson(json["viewport"]),
  );

  Map<String, dynamic> toJson() => {
    "location": location?.toJson(),
    "viewport": viewport?.toJson(),
  };
}

class Location {
  double? lat;
  double? lng;

  Location({
    this.lat,
    this.lng,
  });

  factory Location.fromJson(Map<String, dynamic> json) => Location(
    lat: json["lat"]?.toDouble(),
    lng: json["lng"]?.toDouble(),
  );

  Map<String, dynamic> toJson() => {
    "lat": lat,
    "lng": lng,
  };
}

class Viewport {
  Location? northeast;
  Location? southwest;

  Viewport({
    this.northeast,
    this.southwest,
  });

  factory Viewport.fromJson(Map<String, dynamic> json) => Viewport(
    northeast: json["northeast"] == null ? null : Location.fromJson(json["northeast"]),
    southwest: json["southwest"] == null ? null : Location.fromJson(json["southwest"]),
  );

  Map<String, dynamic> toJson() => {
    "northeast": northeast?.toJson(),
    "southwest": southwest?.toJson(),
  };
}

class Review {
  String? authorName;
  String? authorUrl;
  String? language;
  String? originalLanguage;
  String? profilePhotoUrl;
  int? rating;
  String? relativeTimeDescription;
  String? text;
  int? time;
  bool? translated;

  Review({
    this.authorName,
    this.authorUrl,
    this.language,
    this.originalLanguage,
    this.profilePhotoUrl,
    this.rating,
    this.relativeTimeDescription,
    this.text,
    this.time,
    this.translated,
  });

  factory Review.fromJson(Map<String, dynamic> json) => Review(
    authorName: json["author_name"],
    authorUrl: json["author_url"],
    language: json["language"],
    originalLanguage: json["original_language"],
    profilePhotoUrl: json["profile_photo_url"],
    rating: json["rating"],
    relativeTimeDescription: json["relative_time_description"],
    text: json["text"],
    time: json["time"],
    translated: json["translated"],
  );

  Map<String, dynamic> toJson() => {
    "author_name": authorName,
    "author_url": authorUrl,
    "language": language,
    "original_language": originalLanguage,
    "profile_photo_url": profilePhotoUrl,
    "rating": rating,
    "relative_time_description": relativeTimeDescription,
    "text": text,
    "time": time,
    "translated": translated,
  };
}
