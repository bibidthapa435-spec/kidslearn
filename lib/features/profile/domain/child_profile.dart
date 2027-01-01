import '../../content/domain/learning_level.dart';

class ChildProfile {
  const ChildProfile({
    required this.nickname,
    required this.avatar,
    required this.level,
  });

  static const avatars = ['🐼', '🐯', '🐰', '🦁', '🐘', '🐵'];

  /// May be empty: a name is never required.
  final String nickname;
  final String avatar;
  final LearningLevel level;

  Map<String, Object> toMap() => {
    'nickname': nickname,
    'avatar': avatar,
    'level': level.name,
  };

  factory ChildProfile.fromMap(Map<dynamic, dynamic> map) {
    final nickname = map['nickname'];
    final avatar = map['avatar'];
    return ChildProfile(
      nickname: nickname is String ? nickname : '',
      avatar: avatars.contains(avatar) ? avatar as String : avatars.first,
      level:
          LearningLevel.values.asNameMap()[map['level']] ??
          LearningLevel.nursery,
    );
  }
}

abstract interface class ProfileRepository {
  ChildProfile? load();
  Future<void> save(ChildProfile profile);
}
