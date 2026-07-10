class UserModel {
  final String fullName;
  final String phoneNumber;

  const UserModel({
    required this.fullName,
    required this.phoneNumber,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      fullName: (json['fullName'] ?? '') as String,
      phoneNumber: (json['phoneNumber'] ?? '') as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      'phoneNumber': phoneNumber,
    };
  }
}
