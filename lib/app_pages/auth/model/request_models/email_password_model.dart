class EmailPasswordModel {
  String? password;
  String? email;


  EmailPasswordModel(
      {this.password,
        this.email,});

  EmailPasswordModel.fromJson(Map<String, dynamic> json) {
    password = json['password'];
    email = json['email'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['password'] = password;
    data['email'] = email;
    return data;
  }
}
