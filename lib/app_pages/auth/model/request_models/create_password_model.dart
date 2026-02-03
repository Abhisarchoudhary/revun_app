class CreatePasswordModel {
  String? password;
  String? confirmPassword;


  CreatePasswordModel(
      {this.password,
        this.confirmPassword,});

  CreatePasswordModel.fromJson(Map<String, dynamic> json) {
    password = json['password'];
    confirmPassword = json['confirm_password'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['password'] = password;
    data['confirm_password'] = confirmPassword;
    return data;
  }
}
