import 'package:revun/api/api_url.dart';
import 'package:revun/api/base_service.dart';
import 'package:revun/models/identity_verification/persona_start_response.dart';

class PersonaService {
  /// Starts a Persona identity-verification inquiry on the backend.
  ///
  /// Returns the [inquiry_id] + [session_token] used to launch the native
  /// Persona SDK. Returns `null` on failure (an error toast is shown by
  /// [BaseService]).
  static Future<PersonaStartResponse?> start() async {
    final data = await BaseService().post(
      ApiUrl.personaStartUrl,
      isShowMessage: false,
    );
    if (data != null) {
      return PersonaStartResponse.fromJson(data);
    }
    return null;
  }
}
