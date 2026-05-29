class MagicLinkRequestModel {
  final String? email;
  final String? role;

  MagicLinkRequestModel({this.email, this.role});

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (email != null && email!.isNotEmpty) {
      data['email'] = email;
    }
    if (role != null && role!.isNotEmpty) {
      data['role'] = role;
    }
    return data;
  }
}
