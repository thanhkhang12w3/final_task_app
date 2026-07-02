class UserProfile {
  final String username;
  final String displayName;
  final String birthDate;  // dd/MM/yyyy
  final String address;
  final String? avatarPath; // đường dẫn file ảnh trên máy (null = chưa đặt)

  const UserProfile({
    required this.username,
    this.displayName = '',
    this.birthDate = '',
    this.address = '',
    this.avatarPath,
  });

  UserProfile copyWith({
    String? displayName,
    String? birthDate,
    String? address,
    String? avatarPath,
    bool clearAvatar = false,
  }) {
    return UserProfile(
      username: username,
      displayName: displayName ?? this.displayName,
      birthDate: birthDate ?? this.birthDate,
      address: address ?? this.address,
      avatarPath: clearAvatar ? null : (avatarPath ?? this.avatarPath),
    );
  }

  Map<String, dynamic> toJson() => {
        'username': username,
        'displayName': displayName,
        'birthDate': birthDate,
        'address': address,
        'avatarPath': avatarPath,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        username: json['username'] as String,
        displayName: json['displayName'] as String? ?? '',
        birthDate: json['birthDate'] as String? ?? '',
        address: json['address'] as String? ?? '',
        avatarPath: json['avatarPath'] as String?,
      );
}
