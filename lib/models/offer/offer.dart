import 'package:revun/models/tour_and_task/tour_and_task.dart';

enum OfferStatus {
  pending("Pending"),
  approved("Approved"),
  counterOffer("Counter-Offer Received"),
  active("Active"),
  noticeGiven("Notice Given"),
  counterNoticeGiven("Counter Notice Given"),
  declined("Declined");

  final String name;

  const OfferStatus(this.name);

  String getFormattedStatus() => name;
}

class Offer {
  String? id;
  String? propertyId;
  dynamic property2Id;
  String? tenantId;
  String? agentId;
  String? ownerId;
  String? buildingId;
  DateTime? date;
  DateTime? moveInDate;
  int? offerAmount;
  String? creditScore;
  String? sourceOfIncome;
  dynamic occupation;
  String? status;
  String? typeOfTour;
  DateTime? createdAt;
  DateTime? updatedAt;
  Property? property;

  String expiresIn;
  DateTime? offerDeadline;
  num? depositAmount;

  /// Amount of a counter offer received from the owner/agent, when the offer
  /// is in the "Counter-Offer Received" state. Null otherwise. [offerAmount]
  /// keeps the tenant's original monthly rent so both can be shown together.
  num? counterOfferAmount;
  num? additionalMonthlyRent;
  String? additionalNotes;
  String? contingencies;
  int? noOfOccupants;

  Offer({
    this.id,
    this.propertyId,
    this.property2Id,
    this.tenantId,
    this.agentId,
    this.ownerId,
    this.buildingId,
    this.date,
    this.moveInDate,
    this.offerAmount,
    this.creditScore,
    this.sourceOfIncome,
    this.occupation,
    this.status,
    this.typeOfTour,
    this.createdAt,
    this.updatedAt,
    this.property,
    required this.expiresIn,
    this.offerDeadline,
    this.depositAmount,
    this.counterOfferAmount,
    this.additionalMonthlyRent,
    this.additionalNotes,
    this.contingencies,
    this.noOfOccupants,
  });

  factory Offer.fromJson(Map<String, dynamic> json) => Offer(
    id: json["id"],
    propertyId: json["property_id"],
    property2Id: json["property2_id"],
    tenantId: json["tenant_id"],
    agentId: json["agent_id"],
    date: json["date"] == null ? null : DateTime.parse(json["date"]).toLocal(),
    moveInDate:
        json["move_in_date"] == null
            ? null
            : DateTime.parse(json["move_in_date"]).toLocal(),
    offerAmount: json["monthly_income"],
    creditScore: json["credit_score"],
    sourceOfIncome: json["source_of_income"],
    occupation: json["occupation"],
    status: json["status"],
    typeOfTour: json["type_of_tour"],
    createdAt:
        json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
    updatedAt:
        json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
    property:
        json["property"] == null ? null : Property.fromJson(json["property"]),
    expiresIn: json["expires_in"] ?? "",
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "property_id": propertyId,
    "property2_id": property2Id,
    "tenant_id": tenantId,
    "agent_id": agentId,
    "date": date?.toIso8601String(),
    "move_in_date": moveInDate?.toIso8601String(),
    "offer_amount": offerAmount,
    "credit_score": creditScore,
    "source_of_income": sourceOfIncome,
    "occupation": occupation,
    "status": status,
    "type_of_tour": typeOfTour,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
    "property": property?.toJson(),
    "expires_in": expiresIn,
  };
}
