import 'package:hive/hive.dart';

part 'contact_model.g.dart';

@HiveType(typeId: 4)
class TimeZoneContact extends HiveObject {
  @HiveField(0)
  String id = DateTime.now().millisecondsSinceEpoch.toString();

  @HiveField(1)
  late String name;

  @HiveField(2)
  String? phoneNumber;

  @HiveField(3)
  String? email;

  @HiveField(4)
  late String timeZone;

  @HiveField(5)
  late String city;

  @HiveField(6)
  String? country;

  @HiveField(7)
  String? avatarUrl;

  @HiveField(8)
  bool isFavorite = false;

  @HiveField(9)
  String? notes;

  @HiveField(10)
  List<String> tags = [];

  @HiveField(11)
  int workStartHour = 9;

  @HiveField(12)
  int workEndHour = 17;

  @HiveField(13)
  List<int> workDays = [1, 2, 3, 4, 5]; // Monday to Friday

  @HiveField(14)
  DateTime createdAt = DateTime.now();

  @HiveField(15)
  DateTime? lastContactedAt;

  @HiveField(16)
  ContactAvailabilityPreference availabilityPreference = ContactAvailabilityPreference.businessHours;
}

@HiveType(typeId: 5)
enum ContactAvailabilityPreference {
  @HiveField(0)
  businessHours,
  
  @HiveField(1)
  anytime,
  
  @HiveField(2)
  custom,
}

class ContactAvailability {
  final TimeZoneContact contact;
  final DateTime localTime;
  final bool isAvailable;
  final bool isBusinessHours;
  final bool isWeekend;
  final String status;
  final String statusMessage;
  final DateTime? nextAvailableTime;

  ContactAvailability({
    required this.contact,
    required this.localTime,
    required this.isAvailable,
    required this.isBusinessHours,
    required this.isWeekend,
    required this.status,
    required this.statusMessage,
    this.nextAvailableTime,
  });
}

class ContactGroup {
  final String id;
  final String name;
  final String? description;
  final List<String> contactIds;
  final String? color;
  final DateTime createdAt;

  ContactGroup({
    required this.id,
    required this.name,
    this.description,
    required this.contactIds,
    this.color,
    required this.createdAt,
  });
}
