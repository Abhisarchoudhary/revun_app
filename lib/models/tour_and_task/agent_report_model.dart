class AgentReportModel {
  final String agentId;
  final String? tourId;
  final String type;
  final String reason;
  final String? description;

  AgentReportModel({
    required this.agentId,
    this.tourId,
    this.type = "TOUR",
    required this.reason,
    this.description,
  });

  Map<String, dynamic> toJson() => {
    "agent_id": agentId,
    "tour_id": tourId,
    "type": type,
    "reason": reason,
    if (description != null) "description": description,
  };
}
