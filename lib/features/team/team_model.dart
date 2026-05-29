import 'package:hive/hive.dart';

part 'team_model.g.dart';

@HiveType(typeId: 6)
class Team extends HiveObject {
  @HiveField(0)
  String id = DateTime.now().millisecondsSinceEpoch.toString();

  @HiveField(1)
  late String name;

  @HiveField(2)
  String? description;

  @HiveField(3)
  List<TeamMember> members = [];

  @HiveField(4)
  String? color;

  @HiveField(5)
  DateTime createdAt = DateTime.now();

  @HiveField(6)
  DateTime updatedAt = DateTime.now();
}

@HiveType(typeId: 7)
class TeamMember extends HiveObject {
  @HiveField(0)
  String id = DateTime.now().millisecondsSinceEpoch.toString();

  @HiveField(1)
  late String name;

  @HiveField(2)
  String? email;

  @HiveField(3)
  late String timeZone;

  @HiveField(4)
  late String city;

  @HiveField(5)
  String? role;

  @HiveField(6)
  int workStartHour = 9;

  @HiveField(7)
  int workEndHour = 17;

  @HiveField(8)
  List<int> workDays = [1, 2, 3, 4, 5];

  @HiveField(9)
  bool isActive = true;
}

class TeamAvailabilitySlot {
  final DateTime startTime;
  final DateTime endTime;
  final List<TeamMember> availableMembers;
  final List<TeamMember> unavailableMembers;
  final double availabilityPercentage;
  final String quality; // 'excellent', 'good', 'fair', 'poor'

  TeamAvailabilitySlot({
    required this.startTime,
    required this.endTime,
    required this.availableMembers,
    required this.unavailableMembers,
    required this.availabilityPercentage,
    required this.quality,
  });
}

class TeamOverlapResult {
  final List<TeamAvailabilitySlot> slots;
  final int totalOverlapHours;
  final String summary;
  final TeamAvailabilitySlot? bestSlot;

  TeamOverlapResult({
    required this.slots,
    required this.totalOverlapHours,
    required this.summary,
    this.bestSlot,
  });
}
