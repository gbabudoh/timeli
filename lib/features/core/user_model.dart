import 'package:hive/hive.dart';

part 'user_model.g.dart';

@HiveType(typeId: 0)
class User extends HiveObject {
  @HiveField(0)
  String id = DateTime.now().millisecondsSinceEpoch.toString();
  
  @HiveField(1)
  late String name;
  
  @HiveField(2)
  late String email;
  
  @HiveField(3)
  String? profileImageUrl;
  
  // User preferences
  @HiveField(4)
  bool voiceEnabled = true;
  
  @HiveField(5)
  String preferredVoice = 'default';
  
  @HiveField(6)
  bool notificationsEnabled = true;
  
  // Time preferences
  @HiveField(7)
  String defaultTimeZone = 'UTC';
  
  @HiveField(8)
  bool use24HourFormat = false;
  
  // Saved cities for The Pulse
  @HiveField(9)
  List<String> savedCities = [];
  
  // Golden Window preferences
  @HiveField(10)
  int workingHoursStart = 9; // 9 AM
  
  @HiveField(11)
  int workingHoursEnd = 17; // 5 PM
  
  @HiveField(12)
  List<String> preferredMeetingDays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'];
  
  @HiveField(13)
  DateTime createdAt = DateTime.now();
  
  @HiveField(14)
  DateTime updatedAt = DateTime.now();
}