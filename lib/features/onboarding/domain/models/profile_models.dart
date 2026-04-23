class UserProfile {
  final String fullName;
  final String nickname;
  final int age;
  final String gender;

  UserProfile({
    required this.fullName,
    required this.nickname,
    required this.age,
    required this.gender,
  });

  Map<String, dynamic> toJson() => {
    'fullName': fullName,
    'nickname': nickname,
    'age': age,
    'gender': gender,
  };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    fullName: json['fullName'] as String,
    nickname: json['nickname'] as String,
    age: json['age'] as int,
    gender: json['gender'] as String,
  );
}

class AiProfile {
  final String fullName;
  final String nickname;
  final String gender;
  final String nature;

  AiProfile({
    required this.fullName,
    required this.nickname,
    required this.gender,
    required this.nature,
  });

  Map<String, dynamic> toJson() => {
    'fullName': fullName,
    'nickname': nickname,
    'gender': gender,
    'nature': nature,
  };

  factory AiProfile.fromJson(Map<String, dynamic> json) => AiProfile(
    fullName: json['fullName'] as String,
    nickname: json['nickname'] as String,
    gender: json['gender'] as String,
    nature: json['nature'] as String,
  );
}
