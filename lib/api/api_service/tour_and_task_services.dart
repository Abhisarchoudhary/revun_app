import 'dart:developer';

import 'package:revun/api/api_url.dart';
import 'package:revun/api/base_service.dart';
import 'package:revun/models/tour_and_task/agent_rating_model.dart';
import 'package:revun/models/tour_and_task/agent_ratings_response.dart';
import 'package:revun/models/tour_and_task/agent_report_model.dart';
import 'package:revun/models/tour_and_task/create_tour_model.dart';
import 'package:revun/models/tour_and_task/tour_and_task.dart';
import 'package:revun/models/tour_and_task/tour_slots.dart';
import 'package:revun/models/tour_and_task/tour_user_details.dart';
import 'package:revun/models/tour_details_model.dart';

class TourAndTaskServices {
  static Future<TourSlotsResponse?> fetchTourSlots(String propertyId) async {
    var data = await BaseService().get(ApiUrl.getTourSlotsUrl(propertyId));
    if (data != null) {
      return TourSlotsResponse.fromJson(data);
    }
    return null;
  }

  static Future<TourUserDataResponse?> fetchUserData() async {
    var data = await BaseService().get(ApiUrl.getUserDetailsUrl);
    if (data != null) {
      return TourUserDataResponse.fromJson(data);
    }
    return null;
  }

  static Future<UpdatedTourResponse?> createTour(
    CreateTourRequest request,
  ) async {
    var data = await BaseService().post(
      ApiUrl.createTourUrl,
      data: request.toJson(),
    );
    if (data != null) {
      return UpdatedTourResponse.fromJson(data);
    }
    return null;
  }

  static Future<UpdatedTourResponse?> rescheduleTour(
    String tourId,
    DateTime date,
  ) async {
    var data = await BaseService().put(
      ApiUrl.updateTour(tourId),
      data: {
        "status": "pending".toUpperCase(),
        "date": date.toUtc().toIso8601String(),
      },
    );
    if (data != null) {
      return UpdatedTourResponse.fromJson(data);
    }
    return null;
  }

  static Future<UpdatedTourResponse?> cancelTour(String tourId) async {
    var data = await BaseService().put(
      ApiUrl.updateTour(tourId),
      data: {"status": "cancelled".toUpperCase()},
    );
    if (data != null) {
      return UpdatedTourResponse.fromJson(data);
    }
    return null;
  }

  static Future<UpdatedTourResponse?> confirmTour(String tourId) async {
    var data = await BaseService().put(
      ApiUrl.updateTour(tourId),
      data: {"status": "confirmed".toUpperCase()},
    );
    if (data != null) {
      return UpdatedTourResponse.fromJson(data);
    }
    return null;
  }

  static Future<UpdatedTourResponse?> runningLateTourUpdate(
    String tourId,
    DateTime newDateTime,
  ) async {
    var data = await BaseService().put(
      ApiUrl.updateTour(tourId),
      data: {"date": newDateTime.toUtc().toIso8601String()},
    );
    if (data != null) {
      return UpdatedTourResponse.fromJson(data);
    }
    return null;
  }

  static Future<TourAndTaskResponse?> fetchTourAndTaskList(
    DateTime? date,
    String? status,
    String? startDate,
    String? endDate,
  ) async {
    print("date ==> ${startDate}");
    print("date utc ==> ${(date)?.toUtc().toIso8601String()}");
    String date1 = "";
    String date2 = "";

    if (startDate != null) {
      date1 = DateTime.parse(startDate).toUtc().toIso8601String();
    }
    log("date1 ==> $date1");
    if (endDate != null) {
      date2 = DateTime.parse(endDate).toUtc().toIso8601String();
    }
    var data = await BaseService().get(
      ApiUrl.fetchTourAndTaskList,
      queryParameters: /*date != null ?*/ {
        // "date": (date).toUtc().toIso8601String(),
        "status": status == 'All' ? null : status?.toUpperCase(),
        "start_date": date1,
        "end_date": date2,
      } /*: null*/,
    );
    if (data != null) {
      return TourAndTaskResponse.fromJson(data);
    }
    return null;
  }

  static Future<TaskData?> fetchTaskDetails(String taskId) async {
    var data = await BaseService().get("${ApiUrl.taskScheduling}/$taskId");
    if (data != null) {
      return TaskData.fromJson(data['data']);
    }
    return null;
  }

  static Future<TourDetailsData?> fetchTourDetails(String tourId) async {
    var data = await BaseService().get(
      "${ApiUrl.fetchTourAndTaskList}/$tourId",
    );
    if (data != null) {
      return TourDetailsData.fromJson(data['data']);
    }
    return null;
  }

  static Future<bool> inviteGuestToTour({
    required String tourId,
    required String guestId,
  }) async {
    var data = await BaseService().post(
      ApiUrl.tourInvitesUrl(tourId),
      data: {"guest_id": guestId},
    );
    return data != null;
  }

  static Future<String?> createTask({postData}) async {
    var data = await BaseService().post(ApiUrl.taskScheduling, data: postData);
    log("create event data ==> ${data}");
    if (data != null) {
      final inner = data['data'];
      if (inner is Map && inner['id'] != null) {
        return inner['id'].toString();
      }
      return '';
    }
    return null;
  }

  static Future<AgentRatingsResponse?> fetchAgentRatings(
    String agentId, {
    int page = 1,
    int limit = 10,
  }) async {
    var data = await BaseService().get(
      ApiUrl.agentRatingsByAgentUrl(agentId),
      queryParameters: {"page": page, "limit": limit},
    );
    if (data != null) {
      return AgentRatingsResponse.fromJson(data);
    }
    return null;
  }

  static Future<bool> submitAgentRating(AgentRatingModel model) async {
    var data = await BaseService().post(
      ApiUrl.agentRatingsUrl,
      data: model.toJson(),
    );
    return data != null;
  }

  static Future<bool> submitAgentReport(AgentReportModel model) async {
    var data = await BaseService().post(
      ApiUrl.agentReportsUrl,
      data: model.toJson(),
    );
    return data != null;
  }
}
