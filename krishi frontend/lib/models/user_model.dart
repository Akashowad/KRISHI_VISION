class UserModel {
  final String id;
  final String name;
  final String phone;

  UserModel({
    required this.id,
    required this.name,
    required this.phone,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> userJson =
        Map<String, dynamic>.from(json["user"] ?? json);

    return UserModel(
      id: (userJson["id"] ??
              userJson["uid"] ??
              userJson["firebase_uid"] ??
              userJson["email"] ??
              userJson["phone"] ??
              "")
          .toString(),
      name: (userJson["name"] ?? "Farmer").toString(),
      phone: (userJson["phone"] ?? "").toString(),
    );
  }
}
