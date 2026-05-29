import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../ui/app_theme.dart';
import '../../ui/neumorphic_container.dart';
import 'team_model.dart';
import 'team_service.dart';

class TeamScreen extends ConsumerStatefulWidget {
  const TeamScreen({super.key});

  @override
  ConsumerState<TeamScreen> createState() => _TeamScreenState();
}

class _TeamScreenState extends ConsumerState<TeamScreen> {
  final _teamService = TeamService();
  List<Team> _teams = [];
  Team? _selectedTeam;

  @override
  void initState() {
    super.initState();
    _loadSampleTeams();
  }

  void _loadSampleTeams() {
    setState(() {
      _teams = [
        Team()
          ..id = '1'
          ..name = 'Engineering Team'
          ..description = 'Core product development team'
          ..color = '#4A90D9'
          ..members = [
            TeamMember()
              ..id = '1'
              ..name = 'Sarah Chen'
              ..email = 'sarah@company.com'
              ..timeZone = 'Asia/Tokyo'
              ..city = 'Tokyo'
              ..role = 'Tech Lead',
            TeamMember()
              ..id = '2'
              ..name = 'James Wilson'
              ..email = 'james@company.com'
              ..timeZone = 'America/New_York'
              ..city = 'New York'
              ..role = 'Senior Developer',
            TeamMember()
              ..id = '3'
              ..name = 'Emma Schmidt'
              ..email = 'emma@company.com'
              ..timeZone = 'Europe/Berlin'
              ..city = 'Berlin'
              ..role = 'Developer',
          ],
        Team()
          ..id = '2'
          ..name = 'Design Team'
          ..description = 'UI/UX and brand design'
          ..color = '#9B59B6'
          ..members = [
            TeamMember()
              ..id = '4'
              ..name = 'Maria Santos'
              ..email = 'maria@company.com'
              ..timeZone = 'America/Sao_Paulo'
              ..city = 'São Paulo'
              ..role = 'Design Lead',
            TeamMember()
              ..id = '5'
              ..name = 'Raj Patel'
              ..email = 'raj@company.com'
              ..timeZone = 'Asia/Mumbai'
              ..city = 'Mumbai'
              ..role = 'UI Designer',
          ],
      ];
      _selectedTeam = _teams.first;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildTeamSelector(),
            Expanded(child: _buildTeamContent()),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTeamDialog,
        backgroundColor: AppTheme.primaryBlue,
        child: const Icon(Icons.group_add, color: Colors.white),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Teams',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
              ),
              Text(
                'Collaborate across time zones',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
          IconButton(
            onPressed: _showTeamOverlapAnalysis,
            icon: const Icon(Icons.analytics),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              padding: const EdgeInsets.all(12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTeamSelector() {
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _teams.length,
        itemBuilder: (context, index) {
          final team = _teams[index];
          final isSelected = _selectedTeam?.id == team.id;
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ChoiceChip(
              label: Text(team.name),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) setState(() => _selectedTeam = team);
              },
              selectedColor: AppTheme.primaryBlue.withValues(alpha: 0.2),
              avatar: CircleAvatar(
                backgroundColor: _parseColor(team.color),
                radius: 12,
                child: Text(
                  '${team.members.length}',
                  style: const TextStyle(fontSize: 10, color: Colors.white),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTeamContent() {
    if (_selectedTeam == null) {
      return _buildEmptyState();
    }

    final team = _selectedTeam!;
    final memberStatuses = _teamService.getTeamStatus(team.members);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Team overview card
        _buildTeamOverviewCard(team, memberStatuses),
        const SizedBox(height: 20),
        
        // Members section
        _buildSectionHeader('Team Members', Icons.people),
        const SizedBox(height: 12),
        ...memberStatuses.map((status) => _buildMemberCard(status)),
        
        const SizedBox(height: 20),
        
        // Overlap analysis
        _buildOverlapCard(team),
        
        const SizedBox(height: 80), // Space for FAB
      ],
    );
  }

  Widget _buildTeamOverviewCard(Team team, List<MemberStatus> statuses) {
    final availableCount = statuses.where((s) => s.isAvailable).length;
    final totalCount = statuses.length;

    return NeumorphicCard(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: _parseColor(team.color),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.groups, color: Colors.white),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        team.name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (team.description != null)
                        Text(
                          team.description!,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildStatChip(
                  icon: Icons.check_circle,
                  label: '$availableCount/$totalCount available',
                  color: Colors.green,
                ),
                const SizedBox(width: 12),
                _buildStatChip(
                  icon: Icons.public,
                  label: '${_getUniqueTimeZones(team.members)} time zones',
                  color: AppTheme.primaryBlue,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatChip({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey.shade700),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade800,
          ),
        ),
      ],
    );
  }

  Widget _buildMemberCard(MemberStatus status) {
    final member = status.member;
    final localTime = _teamService.getFormattedLocalTime(member);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: NeumorphicCard(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Avatar with status
              Stack(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: _getAvatarColor(member.name),
                    child: Text(
                      member.name.substring(0, 1).toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: status.isAvailable ? Colors.green : Colors.grey,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      member.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (member.role != null)
                      Text(
                        member.role!,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    Text(
                      '${member.city} • ${status.statusMessage}',
                      style: TextStyle(
                        fontSize: 12,
                        color: status.isAvailable ? Colors.green : Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Time
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    localTime,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    _teamService.getTimeZoneDisplayName(member.timeZone),
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }


  Widget _buildOverlapCard(Team team) {
    final overlap = _teamService.findTeamOverlap(members: team.members, daysToCheck: 1);
    final excellentSlots = overlap.slots.where((s) => s.quality == 'excellent').toList();

    return NeumorphicCard(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.schedule, color: AppTheme.primaryBlue),
                const SizedBox(width: 8),
                const Text(
                  'Today\'s Overlap',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              overlap.summary,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
            if (excellentSlots.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text(
                'Best times (everyone available):',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: excellentSlots.take(6).map((slot) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
                    ),
                    child: Text(
                      '${slot.startTime.hour.toString().padLeft(2, '0')}:00',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.green,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _showTeamOverlapAnalysis(),
                icon: const Icon(Icons.analytics),
                label: const Text('View Full Analysis'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.groups_outlined, size: 64, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            'No teams yet',
            style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 8),
          Text(
            'Create a team to track availability',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  Color _parseColor(String? colorHex) {
    if (colorHex == null) return AppTheme.primaryBlue;
    try {
      return Color(int.parse(colorHex.replaceFirst('#', '0xFF')));
    } catch (e) {
      return AppTheme.primaryBlue;
    }
  }

  Color _getAvatarColor(String name) {
    final colors = [
      Colors.blue, Colors.purple, Colors.teal,
      Colors.orange, Colors.pink, Colors.indigo,
    ];
    return colors[name.hashCode % colors.length];
  }

  int _getUniqueTimeZones(List<TeamMember> members) {
    return members.map((m) => m.timeZone).toSet().length;
  }

  void _showAddTeamDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create Team'),
        content: const Text('Team creation coming soon!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showTeamOverlapAnalysis() {
    if (_selectedTeam == null) return;

    final team = _selectedTeam!;
    final overlap = _teamService.findTeamOverlap(members: team.members, daysToCheck: 5);
    final suggestions = _teamService.suggestRecurringMeetingTimes(
      members: team.members,
      durationMinutes: 60,
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(top: 12),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  const Icon(Icons.analytics, color: AppTheme.primaryBlue),
                  const SizedBox(width: 12),
                  Text(
                    '${team.name} Analysis',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  // Summary
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Weekly Overview',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          overlap.summary,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${overlap.totalOverlapHours} hours of full team availability this week',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.primaryBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Recurring meeting suggestions
                  if (suggestions.isNotEmpty) ...[
                    const Text(
                      'Suggested Recurring Meeting Times',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...suggestions.take(5).map((slot) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.event_repeat, color: Colors.green, size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${slot.dayName} at ${slot.utcHour}:00 UTC',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  slot.memberLocalTimes.entries
                                      .map((e) => '${e.key}: ${e.value}')
                                      .join(' • '),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
