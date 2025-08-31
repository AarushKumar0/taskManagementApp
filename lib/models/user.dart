import 'package:hive/hive.dart';

part 'user.g.dart';

@HiveType(typeId: 3)  // Changed from 1 to 2 to avoid conflict with Task
class User extends HiveObject {
  @HiveField(0)
  String username;

  @HiveField(1)
  String passwordHash;

  User({
    required this.username,
    required this.passwordHash,
  });
}

