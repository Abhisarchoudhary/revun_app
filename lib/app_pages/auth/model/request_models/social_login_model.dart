class SocialLoginModel {
  final String? provider;
  final String? providerId;

  SocialLoginModel({
    this.provider,
    this.providerId,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {
      "provider": provider,
      "provider_id": providerId,
    };
    return json;
  }
}
