// lib/pages/home_page.dart
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '/services/auth_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final AuthService _authService = AuthService();

  // Données utilisateur
  Map<String, dynamic> _userData = {};
  bool _isLoading = true;
  String _userName = 'Player';
  String _userRole = 'player';
  String _userLevel = 'LVL 1';
  String _userPosition = 'Player';
  String _userTeam = 'Team';
  int _userXp = 0;
  int _userLevelNumber = 1;
  int _xpToNextLevel = 1000;
  String _userInitials = 'P';

  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay = DateTime.now();
  CalendarFormat _calendarFormat = CalendarFormat.week;

  // Days that had a training session (used to draw a dot marker)
  final Set<DateTime> _trainingDays = {
    DateTime.now().subtract(const Duration(days: 2)),
    DateTime.now().subtract(const Duration(days: 1)),
    DateTime.now(),
  };

  // Notes / to-dos keyed by normalized date (year-month-day)
  final Map<DateTime, _DayNote> _notes = {};

  DateTime _normalize(DateTime day) => DateTime(day.year, day.month, day.day);

  bool _isTrainingDay(DateTime day) {
    return _trainingDays.any((d) => d.year == day.year && d.month == day.month && d.day == day.day);
  }

  bool _hasNote(DateTime day) => _notes.containsKey(_normalize(day));

  void _showNoteSheet(DateTime day) {
    final key = _normalize(day);
    final controller = TextEditingController(text: _notes[key]?.text ?? '');

    showModalBottomSheet(
      context: context,
      backgroundColor: card,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${key.day}/${key.month}/${key.year}',
                        style: const TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.black38),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: controller,
                    autofocus: true,
                    maxLines: 3,
                    style: const TextStyle(color: textColor, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Write a note or to-do for this day...',
                      hintStyle: const TextStyle(color: Colors.black38, fontSize: 13),
                      filled: true,
                      fillColor: bg,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      if (_notes.containsKey(key))
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Colors.black12),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: () {
                              setState(() => _notes.remove(key));
                              Navigator.pop(context);
                            },
                            child: const Text('Delete', style: TextStyle(color: Colors.black54)),
                          ),
                        ),
                      if (_notes.containsKey(key)) const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: orange,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () {
                            final text = controller.text.trim();
                            setState(() {
                              if (text.isEmpty) {
                                _notes.remove(key);
                              } else {
                                _notes[key] = _DayNote(text, done: _notes[key]?.done ?? false);
                              }
                            });
                            Navigator.pop(context);
                          },
                          child: const Text('Save', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  static const Color bg = Color(0xFFF8F9FA);
  static const Color card = Colors.white;
  static const Color orange = Color(0xFFFF5722);
  static const Color textColor = Color(0xFF1A1A1A);

  void _showNotifications(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'NOTIFICATIONS',
                    style: TextStyle(color: orange, fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1.0),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.black38),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const Divider(color: Colors.black12),
              const SizedBox(height: 10),
              _buildNotificationItem('Session update', "Today's shooting practice shifted to 18:00.", '10m ago'),
              _buildNotificationItem('New badge unlocked', 'You unlocked the "Sharp shooter" badge.', '2h ago'),
              _buildNotificationItem('Performance alert', 'Coach updated your weekly progress report.', '1d ago'),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNotificationItem(String title, String desc, String time) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: textColor, fontSize: 14, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(desc, style: const TextStyle(color: Colors.black54, fontSize: 12)),
              ],
            ),
          ),
          Text(time, style: const TextStyle(color: Colors.black38, fontSize: 10)),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    setState(() => _isLoading = true);
    try {
      final userData = await _authService.getUserData();
      if (userData != null) {
        setState(() {
          _userData = userData;
          _userName = userData['full_name'] ??
              '${userData['first_name'] ?? ''} ${userData['last_name'] ?? ''}'.trim() ?? 'Player';
          _userRole = userData['role'] ?? 'player';

          // Récupérer les informations supplémentaires
          _userPosition = userData['position'] ?? 'Player';
          _userTeam = userData['team'] ?? 'Team';
          _userLevelNumber = userData['level'] ?? 1;
          _userXp = userData['xp'] ?? 0;
          _userLevel = 'LVL $_userLevelNumber';

          // Initiales pour l'avatar
          final names = _userName.split(' ');
          if (names.length >= 2) {
            _userInitials = '${names[0][0]}${names[1][0]}'.toUpperCase();
          } else if (names.isNotEmpty && names[0].isNotEmpty) {
            _userInitials = names[0][0].toUpperCase();
          }

          _isLoading = false;
        });
      } else {
        // Données par défaut
        setState(() {
          _userName = 'Player';
          _userInitials = 'P';
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('❌ Erreur chargement données: $e');
      setState(() {
        _userName = 'Player';
        _userInitials = 'P';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: bg,
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.sports_basketball, color: orange, size: 18),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'HoopFlow',
                    style: TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 0.3),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.notifications_none, color: Colors.black54),
                    onPressed: () => _showNotifications(context),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Profile Card - AVEC DONNÉES RÉELLES
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: card,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: orange.withOpacity(0.08)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(colors: [orange, Color(0xFFFFC107)]),
                          ),
                          child: CircleAvatar(
                            radius: 26,
                            backgroundColor: bg,
                            child: Text(
                              _userInitials,
                              style: TextStyle(
                                color: orange,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      _userName,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.w800),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: orange.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      _userLevel,
                                      style: const TextStyle(color: orange, fontSize: 9, fontWeight: FontWeight.w800),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '$_userPosition • ${_userRole.toUpperCase()}',
                                style: const TextStyle(color: Colors.black54, fontSize: 11, fontWeight: FontWeight.w500),
                              ),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: _userXp / _xpToNextLevel,
                                  minHeight: 6,
                                  backgroundColor: Colors.black.withOpacity(0.05),
                                  valueColor: const AlwaysStoppedAnimation<Color>(orange),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$_userXp / $_xpToNextLevel XP to Level ${_userLevelNumber + 1}',
                                style: const TextStyle(color: Colors.black38, fontSize: 9, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(child: _buildInfoTile(Icons.height, 'Height', '1.85 m')),
                        Expanded(child: _buildInfoTile(Icons.monitor_weight_outlined, 'Weight', '78 kg')),
                        Expanded(child: _buildInfoTile(Icons.tag, 'Jersey', '#23')),
                        Expanded(child: _buildInfoTile(Icons.groups_outlined, 'Team', _userTeam)),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 30,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          _buildBadgeChip(Icons.sports_basketball, 'Sharp Shooter'),
                          const SizedBox(width: 8),
                          _buildBadgeChip(Icons.local_fire_department, '12-Day Streak'),
                          const SizedBox(width: 8),
                          _buildBadgeChip(Icons.groups, 'Team Player'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Calendar Card
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: card,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ],
                  border: Border.all(color: orange.withOpacity(0.03)),
                ),
                child: Column(
                  children: [
                    TableCalendar(
                      firstDay: DateTime.utc(2024, 1, 1),
                      lastDay: DateTime.utc(2030, 12, 31),
                      focusedDay: _focusedDay,
                      calendarFormat: _calendarFormat,
                      startingDayOfWeek: StartingDayOfWeek.monday,
                      selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                      onDaySelected: (selectedDay, focusedDay) {
                        setState(() {
                          _selectedDay = selectedDay;
                          _focusedDay = focusedDay;
                        });
                        _showNoteSheet(selectedDay);
                      },
                      onFormatChanged: (format) {
                        setState(() => _calendarFormat = format);
                      },
                      onPageChanged: (focusedDay) {
                        _focusedDay = focusedDay;
                      },
                      headerStyle: const HeaderStyle(
                        formatButtonVisible: false,
                        titleCentered: true,
                        titleTextStyle: TextStyle(color: textColor, fontSize: 14, fontWeight: FontWeight.w700),
                        leftChevronIcon: Icon(Icons.chevron_left, color: Colors.black54, size: 20),
                        rightChevronIcon: Icon(Icons.chevron_right, color: Colors.black54, size: 20),
                      ),
                      daysOfWeekStyle: const DaysOfWeekStyle(
                        weekdayStyle: TextStyle(color: Colors.black45, fontSize: 11, fontWeight: FontWeight.w600),
                        weekendStyle: TextStyle(color: Colors.black45, fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                      calendarStyle: CalendarStyle(
                        outsideDaysVisible: false,
                        defaultTextStyle: const TextStyle(color: textColor, fontSize: 13, fontWeight: FontWeight.w500),
                        weekendTextStyle: const TextStyle(color: textColor, fontSize: 13, fontWeight: FontWeight.w500),
                        todayDecoration: BoxDecoration(
                          color: orange.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        todayTextStyle: const TextStyle(color: orange, fontSize: 13, fontWeight: FontWeight.w700),
                        selectedDecoration: const BoxDecoration(color: orange, shape: BoxShape.circle),
                        selectedTextStyle: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700),
                        markerDecoration: const BoxDecoration(color: orange, shape: BoxShape.circle),
                        markersAlignment: Alignment.bottomCenter,
                        markerSize: 5,
                      ),
                      eventLoader: (day) => _isTrainingDay(day) ? const [1] : const [],
                      calendarBuilders: CalendarBuilders(
                        defaultBuilder: (context, day, focusedDay) {
                          if (_hasNote(day)) {
                            final bool done = _notes[_normalize(day)]!.done;
                            final Color c = done ? Colors.teal.shade600 : Colors.orange.shade700;
                            return Container(
                              margin: const EdgeInsets.all(4),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: c.withOpacity(0.08),
                                shape: BoxShape.circle,
                                border: Border.all(color: c, width: 1.2),
                              ),
                              child: Text(
                                '${day.day}',
                                style: TextStyle(color: c, fontSize: 13, fontWeight: FontWeight.w700),
                              ),
                            );
                          }
                          return null;
                        },
                        selectedBuilder: (context, day, focusedDay) {
                          final bool hasNote = _hasNote(day);
                          final bool done = hasNote ? _notes[_normalize(day)]!.done : false;
                          final Color c = hasNote ? (done ? Colors.teal.shade600 : Colors.orange.shade700) : orange;
                          return Container(
                            margin: const EdgeInsets.all(4),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(color: c, shape: BoxShape.circle),
                            child: Text(
                              '${day.day}',
                              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700),
                            ),
                          );
                        },
                        markerBuilder: (context, day, events) {
                          if (!_isTrainingDay(day)) return const SizedBox.shrink();
                          return Positioned(
                            bottom: 4,
                            child: Container(
                              width: 5,
                              height: 5,
                              decoration: const BoxDecoration(color: orange, shape: BoxShape.circle),
                            ),
                          );
                        },
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _calendarFormat = _calendarFormat == CalendarFormat.week
                              ? CalendarFormat.month
                              : CalendarFormat.week;
                        });
                      },
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Icon(
                          _calendarFormat == CalendarFormat.week ? Icons.expand_more : Icons.expand_less,
                          color: Colors.black38,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              if (_selectedDay != null && _hasNote(_selectedDay!))
                Builder(
                  builder: (context) {
                    final key = _normalize(_selectedDay!);
                    final note = _notes[key]!;
                    final Color c = note.done ? Colors.teal.shade700 : Colors.orange.shade700;
                    return Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: c.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: c.withOpacity(0.2)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GestureDetector(
                            onTap: () => setState(() => note.done = !note.done),
                            child: Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Icon(
                                note.done ? Icons.check_circle : Icons.radio_button_unchecked,
                                color: c,
                                size: 20,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${key.day}/${key.month}/${key.year}',
                                  style: TextStyle(color: c, fontSize: 11, fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  note.text,
                                  style: TextStyle(
                                    color: note.done ? Colors.black38 : textColor,
                                    fontSize: 13,
                                    decoration: note.done ? TextDecoration.lineThrough : TextDecoration.none,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () => _showNoteSheet(_selectedDay!),
                            child: const Icon(Icons.chevron_right, color: Colors.black38, size: 18),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: orange, size: 15),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(color: Colors.black45, fontSize: 9, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: textColor, fontSize: 12, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }

  Widget _buildBadgeChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: orange.withOpacity(0.06),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: orange.withOpacity(0.15)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: orange, size: 13),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(color: Colors.black87, fontSize: 10, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _DayNote {
  String text;
  bool done;
  _DayNote(this.text, {this.done = false});
}