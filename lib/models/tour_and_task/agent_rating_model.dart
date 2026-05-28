class AgentRatingModel {
  final String agentId;
  final String tourId;
  final String type;
  final int rating;
  final List<String> tags;
  final String? comment;

  AgentRatingModel({
    required this.agentId,
    required this.tourId,
    this.type = "TOUR",
    required this.rating,
    this.tags = const [],
    this.comment,
  });

  Map<String, dynamic> toJson() => {
    "agent_id": agentId,
    "tour_id": tourId,
    "type": type,
    "rating": rating,
    "tags": tags,
    if (comment != null) "comment": comment,
  };
}
