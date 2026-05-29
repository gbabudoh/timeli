import 'package:timezone/timezone.dart' as tz;
import 'team_model.dart';

class TeamService {
  static final TeamService _instance = TeamService._internal();
  factory TeamService() => _instance;
  TeamService._internal();

  /// Safely get timezone location, returns UTC if not found
  tz.Location _safeGetLocation(String timeZone) {
    try {
      return tz.getLocation(timeZone);
    } catch (e) {
      return tz.UTC;
    }
  }

  /// Find overlapping work hours for all team members
  TeamOverlapResult findTeamOverlap({
    required List<TeamMember> members,
    int daysToCheck = 5,
  }) {
    if (members.isEmpty) {
      return TeamOverlapResult(
        slots: [],
        totalOverlapHours: 0,
        summary: 'No team members to analyze',
      );
    }

    final slots = <TeamAvailabilitySlot>[];
    final now = DateTime.now();

    for (int day = 0; day < daysToCheck; day++) {
      final checkDate = now.add(Duration(days: day));
      
      // Skip weekends (check if any member works on this day)
      final dayOfWeek = checkDate.weekday;
      final membersWorkingToday = members.where((m) => m.workDays.contains(dayOfWeek)).toList();
      
      if (membersWorkingToday.isEmpty) continue;

      // Check each hour of the day
      for (int hour = 0; hour < 24; hour++) {
        final slotStart = DateTime(checkDate.year, checkDate.month, checkDate.day, hour);
        final slotEnd = slotStart.add(const Duration(hours: 1));
        
        final available = <TeamMember>[];
        final unavailable = <TeamMember>[];
        
        for (final member in members) {
          if (_isMemberAvailable(member, slotStart)) {
            available.add(member);
          } else {
            unavailable.add(member);
          }
        }
        
        if (available.isNotEmpty) {
          final percentage = available.length / members.length * 100;
          String quality;
          
          if (percentage == 100) {
            quality = 'excellent';
          } else if (percentage >= 75) {
            quality = 'good';
          } else if (percentage >= 50) {
            quality = 'fair';
          } else {
            quality = 'poor';
          }
          
          slots.add(TeamAvailabilitySlot(
            startTime: slotStart,
            endTime: slotEnd,
            availableMembers: available,
            unavailableMembers: unavailable,
            availabilityPercentage: percentage,
            quality: quality,
          ));
        }
      }
    }

    // Find best slot (100% availability preferred)
    TeamAvailabilitySlot? bestSlot;
    for (final slot in slots) {
      if (slot.availabilityPercentage == 100) {
        bestSlot = slot;
        break;
      }
      if (bestSlot == null || slot.availabilityPercentage > bestSlot.availabilityPercentage) {
        bestSlot = slot;
      }
    }

    // Calculate total overlap hours
    final excellentSlots = slots.where((s) => s.quality == 'excellent').length;
    
    // Generate summary
    String summary;
    if (excellentSlots > 0) {
      summary = 'Found $excellentSlots hours where everyone is available';
    } else if (slots.isNotEmpty) {
      final bestPercentage = bestSlot?.availabilityPercentage.round() ?? 0;
      summary = 'Best overlap: $bestPercentage% of team available';
    } else {
      summary = 'No overlapping work hours found';
    }

    return TeamOverlapResult(
      slots: slots,
      totalOverlapHours: excellentSlots,
      summary: summary,
      bestSlot: bestSlot,
    );
  }

  bool _isMemberAvailable(TeamMember member, DateTime utcTime) {
    final location = _safeGetLocation(member.timeZone);
    final localTime = tz.TZDateTime.from(utcTime, location);
    
    // Check if it's a workday
    if (!member.workDays.contains(localTime.weekday)) {
      return false;
    }
    
    // Check if it's during work hours
    return localTime.hour >= member.workStartHour && localTime.hour < member.workEndHour;
  }

  /// Get current status of all team members
  List<MemberStatus> getTeamStatus(List<TeamMember> members) {
    final now = DateTime.now().toUtc();
    
    return members.map((member) {
      final location = _safeGetLocation(member.timeZone);
      final localTime = tz.TZDateTime.from(now, location);
      
      final isWorkday = member.workDays.contains(localTime.weekday);
      final isWorkHours = localTime.hour >= member.workStartHour && 
                          localTime.hour < member.workEndHour;
      
      String status;
      String statusMessage;
      
      if (!isWorkday) {
        status = 'off';
        statusMessage = 'Day off';
      } else if (isWorkHours) {
        status = 'working';
        statusMessage = 'Working';
      } else if (localTime.hour < member.workStartHour) {
        status = 'before_work';
        statusMessage = 'Starts at ${member.workStartHour}:00';
      } else {
        status = 'after_work';
        statusMessage = 'Finished for today';
      }
      
      return MemberStatus(
        member: member,
        localTime: localTime,
        status: status,
        statusMessage: statusMessage,
        isAvailable: isWorkday && isWorkHours,
      );
    }).toList();
  }

  /// Get formatted local time for a member
  String getFormattedLocalTime(TeamMember member) {
    final now = DateTime.now().toUtc();
    final location = _safeGetLocation(member.timeZone);
    final localTime = tz.TZDateTime.from(now, location);
    
    return '${localTime.hour.toString().padLeft(2, '0')}:${localTime.minute.toString().padLeft(2, '0')}';
  }

  /// Get time zone display name
  String getTimeZoneDisplayName(String timeZone) {
    final parts = timeZone.split('/');
    if (parts.length > 1) {
      return parts.last.replaceAll('_', ' ');
    }
    return timeZone;
  }

  /// Suggest best recurring meeting time for a team
  List<RecurringMeetingSlot> suggestRecurringMeetingTimes({
    required List<TeamMember> members,
    required int durationMinutes,
  }) {
    final suggestions = <RecurringMeetingSlot>[];
    
    // Check each day of the week
    for (int dayOfWeek = 1; dayOfWeek <= 5; dayOfWeek++) {
      // Check each hour
      for (int hour = 0; hour < 24; hour++) {
        int availableCount = 0;
        final memberTimes = <String, String>{};
        
        for (final member in members) {
          if (!member.workDays.contains(dayOfWeek)) continue;
          
          // Convert to member's local time
          final location = _safeGetLocation(member.timeZone);
          final now = DateTime.now();
          final utcTime = DateTime.utc(now.year, now.month, now.day, hour);
          final localTime = tz.TZDateTime.from(utcTime, location);
          
          if (localTime.hour >= member.workStartHour && 
              localTime.hour < member.workEndHour) {
            availableCount++;
            memberTimes[member.name] = '${localTime.hour}:00';
          }
        }
        
        if (availableCount == members.length) {
          suggestions.add(RecurringMeetingSlot(
            dayOfWeek: dayOfWeek,
            utcHour: hour,
            memberLocalTimes: memberTimes,
            allAvailable: true,
          ));
        }
      }
    }
    
    return suggestions;
  }
}

class MemberStatus {
  final TeamMember member;
  final DateTime localTime;
  final String status;
  final String statusMessage;
  final bool isAvailable;

  MemberStatus({
    required this.member,
    required this.localTime,
    required this.status,
    required this.statusMessage,
    required this.isAvailable,
  });
}

class RecurringMeetingSlot {
  final int dayOfWeek;
  final int utcHour;
  final Map<String, String> memberLocalTimes;
  final bool allAvailable;

  RecurringMeetingSlot({
    required this.dayOfWeek,
    required this.utcHour,
    required this.memberLocalTimes,
    required this.allAvailable,
  });

  String get dayName {
    const days = ['', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return days[dayOfWeek];
  }
}
