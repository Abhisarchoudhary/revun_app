import 'package:rypm_app/models/properties_list_model.dart';

class SimilarPropertiesResponse {
  int? statusCode;
  bool? success;
  String? message;
  SimilarPropertiesData? data;

  SimilarPropertiesResponse({
    this.statusCode,
    this.success,
    this.message,
    this.data,
  });

  factory SimilarPropertiesResponse.fromJson(Map<String, dynamic> json) =>
      SimilarPropertiesResponse(
        statusCode: json["statusCode"],
        success: json["success"],
        message: json["message"],
        data:
            json["data"] == null
                ? null
                : SimilarPropertiesData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
    "statusCode": statusCode,
    "success": success,
    "message": message,
    "data": data?.toJson(),
  };
}

class SimilarPropertiesData {
  PropertiesListData? referenceProperty;
  List<PropertiesListData>? similarProperties;
  int? totalFound;
  SearchCriteria? searchCriteria;

  SimilarPropertiesData({
    this.referenceProperty,
    this.similarProperties,
    this.totalFound,
    this.searchCriteria,
  });

  factory SimilarPropertiesData.fromJson(Map<String, dynamic> json) =>
      SimilarPropertiesData(
        referenceProperty:
            json["reference_property"] == null
                ? null
                : PropertiesListData.fromJson(json["reference_property"]),
        similarProperties:
            json["similar_properties"] == null
                ? []
                : List<PropertiesListData>.from(
                  json["similar_properties"]!.map(
                    (x) => PropertiesListData.fromJson(x),
                  ),
                ),
        totalFound: json["total_found"],
        searchCriteria:
            json["search_criteria"] == null
                ? null
                : SearchCriteria.fromJson(json["search_criteria"]),
      );

  Map<String, dynamic> toJson() => {
    "reference_property": referenceProperty?.toJson(),
    "similar_properties":
        similarProperties == null
            ? []
            : List<dynamic>.from(similarProperties!.map((x) => x.toJson())),
    "total_found": totalFound,
    "search_criteria": searchCriteria?.toJson(),
  };
}

// class SimilarProperty {
//   String? id;
//   String? name;
//   dynamic propertyType;
//   int? marketedPrice;
//   int? totalAreaSqFt;
//   String? bedrooms;
//   String? bathrooms;
//   String? latitude;
//   String? longitude;
//   String? city;
//   String? address;
//   String? thumbnailImage;
//   PropertyDetails? propertyDetails;
//   int? similarityScore;
//
//   SimilarProperty({
//     this.id,
//     this.name,
//     this.propertyType,
//     this.marketedPrice,
//     this.totalAreaSqFt,
//     this.bedrooms,
//     this.bathrooms,
//     this.latitude,
//     this.longitude,
//     this.city,
//     this.address,
//     this.thumbnailImage,
//     this.propertyDetails,
//     this.similarityScore,
//   });
//
//   factory SimilarProperty.fromJson(Map<String, dynamic> json) {
//     var randomListOfCityCordinates = [
//       {"lat": "43.6532", "long": "-79.3832"}, // Toronto
//       {"lat": "43.651070", "long": "-79.347015"}, // Toronto CN Tower
//       {"lat": "43.6426", "long": "-79.3871"}, // Toronto Rogers Centre
//       {"lat": "43.70011", "long": "-79.4163"}, // Toronto City Hall
//       {"lat": "43.7615", "long": "-79.4111"}, // North York
//       {"lat": "43.5890", "long": "-79.6441"}, // Etobicoke
//       {"lat": "43.7730", "long": "-79.3350"}, // Scarborough
//       {"lat": "43.4723", "long": "-79.6970"}, // Mississauga
//       {"lat": "43.8372", "long": "-79.5083"}, // Markham
//       {"lat": "43.8561", "long": "-79.3370"}, // Richmond Hill
//     ];
//     Random random = Random();
//     int randomIndex = random.nextInt(randomListOfCityCordinates.length);
//     if (json["latitude"] == null ||
//         json["latitude"] == 0 ||
//         json["latitude"] == "" ||
//         json["latitude"] == "0") {
//       json["latitude"] = randomListOfCityCordinates[randomIndex]["lat"];
//     }
//     if (json["longitude"] == null ||
//         json["longitude"] == 0 ||
//         json["longitude"] == "" ||
//         json["longitude"] == "0") {
//       json["longitude"] = randomListOfCityCordinates[randomIndex]["long"];
//     }
//     return SimilarProperty(
//       id: json["id"],
//       name: json["name"],
//       propertyType: json["property_type"],
//       marketedPrice: json["marketed_price"],
//       totalAreaSqFt: json["total_area_sq_ft"],
//       bedrooms: json["bedrooms"].toString(),
//       bathrooms: json["bathrooms"].toString(),
//       latitude: json["latitude"],
//       longitude: json["longitude"],
//       city: json["city"],
//       address: json["address"],
//       thumbnailImage: json["thumbnail_image"],
//       propertyDetails:
//           json["property_details"] == null
//               ? null
//               : PropertyDetails.fromJson(json["property_details"]),
//       similarityScore: json["similarity_score"],
//     );
//   }
//
//   Map<String, dynamic> toJson() => {
//     "id": id,
//     "name": name,
//     "property_type": propertyType,
//     "marketed_price": marketedPrice,
//     "total_area_sq_ft": totalAreaSqFt,
//     "bedrooms": bedrooms,
//     "bathrooms": bathrooms,
//     "latitude": latitude,
//     "longitude": longitude,
//     "city": city,
//     "address": address,
//     "thumbnail_image": thumbnailImage,
//     "property_details": propertyDetails?.toJson(),
//     "similarity_score": similarityScore,
//   };
// }

class PropertyDetails {
  int? numberOfParkingSpaces;

  PropertyDetails({this.numberOfParkingSpaces});

  factory PropertyDetails.fromJson(Map<String, dynamic> json) =>
      PropertyDetails(numberOfParkingSpaces: json["number_of_parking_spaces"]);

  Map<String, dynamic> toJson() => {
    "number_of_parking_spaces": numberOfParkingSpaces,
  };
}

class SearchCriteria {
  int? radiusKm;
  int? limit;

  SearchCriteria({this.radiusKm, this.limit});

  factory SearchCriteria.fromJson(Map<String, dynamic> json) =>
      SearchCriteria(radiusKm: json["radius_km"], limit: json["limit"]);

  Map<String, dynamic> toJson() => {"radius_km": radiusKm, "limit": limit};
}
