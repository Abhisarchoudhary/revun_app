class CreateTourRequest {
  final String? propertyId;
  final DateTime? moveInDate;
  final int? monthlyIncome;
  final String? creditScore;
  final String? sourceOfIncome;
  final String? occupation;
  final DateTime? date;
  final String? agentId;
  final String? status;
  final String? typeOfTour;

  CreateTourRequest({
    this.propertyId,
    this.moveInDate,
    this.monthlyIncome,
    this.creditScore,
    this.sourceOfIncome,
    this.occupation,
    this.date,
    this.agentId,
    this.status,
    this.typeOfTour,
  });

  factory CreateTourRequest.fromJson(Map<String, dynamic> json) =>
      CreateTourRequest(
        propertyId: json["property_id"],
        moveInDate:
            json["move_in_date"] == null
                ? null
                : DateTime.parse(json["move_in_date"]),
        monthlyIncome: json["monthly_income"],
        creditScore: json["credit_score"],
        sourceOfIncome: json["source_of_income"],
        occupation: json["occupation"],
        date: json["date"] == null ? null : DateTime.parse(json["date"]),
        agentId: json["agent_id"],
        status: json["status"],
        typeOfTour: json["type_of_tour"],
      );

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};

    if (propertyId != null) data['property_id'] = propertyId;
    if (moveInDate != null) {
      data['move_in_date'] = moveInDate!.toIso8601String();
    }
    if (monthlyIncome != null) data['monthly_income'] = monthlyIncome;
    if (creditScore != null) data['credit_score'] = creditScore;
    if (sourceOfIncome != null) data['source_of_income'] = sourceOfIncome;
    if (occupation != null && occupation!.isNotEmpty) {
      data['occupation'] = occupation;
    }
    if (date != null) data['date'] = date!.toIso8601String();
    if (agentId != null) data['agent_id'] = agentId;
    if (status != null) data['status'] = status;
    if (typeOfTour != null) data['type_of_tour'] = typeOfTour;

    return data;
  }
}
