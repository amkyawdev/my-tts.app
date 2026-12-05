enum Gender {
  male,
  female,
  unspecified;

  String get label => switch (this) {
    Gender.male => 'male',
    Gender.female => 'female',
    Gender.unspecified => 'unspecified',
  };
}

class UserProfile {
  const UserProfile({
    this.name = '',
    this.email = '',
    this.phone = '',
    this.gender = Gender.unspecified,
    this.avatarIndex = 0,
  });

  final String name;
  final String email;
  final String phone;
  final Gender gender;
  final int avatarIndex;

  bool get isComplete => name.trim().isNotEmpty && email.trim().isNotEmpty;

  UserProfile copyWith({
    String? name,
    String? email,
    String? phone,
    Gender? gender,
    int? avatarIndex,
  }) => UserProfile(
    name: name ?? this.name,
    email: email ?? this.email,
    phone: phone ?? this.phone,
    gender: gender ?? this.gender,
    avatarIndex: avatarIndex ?? this.avatarIndex,
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    'phone': phone,
    'gender': gender.name,
    'avatarIndex': avatarIndex,
  };

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
    name: j['name'] as String? ?? '',
    email: j['email'] as String? ?? '',
    phone: j['phone'] as String? ?? '',
    gender: Gender.values.asNameMap()[j['gender'] as String? ?? ''] ?? Gender.unspecified,
    avatarIndex: (j['avatarIndex'] as num?)?.toInt() ?? 0,
  );
}
