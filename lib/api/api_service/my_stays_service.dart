import 'package:revun/api/api_url.dart';
import 'package:revun/api/base_service.dart';
import 'package:revun/models/reserve/add_occupant_request.dart';
import 'package:revun/models/reserve/reserve_request.dart';

class MyStaysService {
  /// Reserve a property (submit an offer to lease).
  /// `POST /api/v2/my-stays/reserve`
  static Future<Map<String, dynamic>?> reserve(ReserveRequest request) async {
    return BaseService().post(ApiUrl.reserveUrl, data: request.toJson());
  }

  /// Add an existing user as an occupant of the current stay.
  /// `POST /api/v2/my-stays/add-occupant`
  static Future<Map<String, dynamic>?> addOccupant(
    AddOccupantRequest request,
  ) async {
    return BaseService().post(ApiUrl.addOccupantUrl, data: request.toJson());
  }
}
