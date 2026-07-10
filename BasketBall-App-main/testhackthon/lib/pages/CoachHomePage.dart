// lib/pages/CoachHomePage.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '/services/auth_service.dart';
import '/services/coach_service.dart';

class CoachHomePage extends StatefulWidget {
  const CoachHomePage({super.key});

  @override
  State<CoachHomePage> createState() => _CoachHomePageState();
}

class _CoachHomePageState extends State<CoachHomePage> {
  final AuthService _authService = AuthService();
  final CoachService _coachService = CoachService();

  int _currentTab = 0;
  bool _isLoading = true;
  bool _isRefreshing = false;

  // ============================================================
  // STATISTIQUES COACH
  // ============================================================
  int totalJoueurs = 0;
  int testsDisponibles = 0;
  int testsEnCours = 0;
  int testsTermines = 0;
  double presenceMoyenne = 0.0;

  // Active Session
  Map<String, dynamic>? _activeTestSession;
  int _activePlayerIndex = 0;
  final TextEditingController _scoreController = TextEditingController();

  // ============================================================
  // PROFIL COACH
  // ============================================================
  Map<String, dynamic> coachProfile = {
    'name': '',
    'email': '',
    'phone': '',
    'specialization': 'Basketball Performance',
    'experience': '8 ans',
    'team': 'Elite HoopFlow Academy',
    'certifications': ['FIBA Level 2', 'Sports Science', 'Nutrition'],
  };

  // ============================================================
  // LISTES
  // ============================================================
  List<Map<String, dynamic>> joueurs = [];
  List<Map<String, dynamic>> tests = [];
  List<Map<String, dynamic>> exercises = [];

  // Attendance
  Map<int, bool> _attendanceStatus = {};
  Map<String, dynamic>? _selectedExercise;

  // Colors
  static const Color bg = Color(0xFFF8F9FA);
  static const Color card = Colors.white;
  static const Color orange = Color(0xFFFF5722);
  static const Color textColor = Color(0xFF1A1A1A);
  static const Color textMuted = Color(0xFF6C757D);

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
    _loadData();
  }

  Future<void> _loadUserProfile() async {
    try {
      final userData = await _authService.getUserData();
      if (userData != null) {
        setState(() {
          coachProfile['name'] = userData['first_name'] ?? 'Coach';
          coachProfile['email'] = userData['email'] ?? '';
          coachProfile['phone'] = userData['phone'] ?? '+213 555 123 456';
        });
      }
    } catch (e) {
      debugPrint('❌ Erreur chargement profil: $e');
    }
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final stats = await _coachService.getDashboardStats();
      final playersData = await _coachService.getPlayers();
      final testsData = await _coachService.getTests();
      final exercisesData = await _coachService.getExercises();

      setState(() {
        totalJoueurs = stats['total_players'] ?? 0;
        testsDisponibles = stats['tests_available'] ?? 0;
        testsEnCours = stats['tests_in_progress'] ?? 0;
        testsTermines = stats['tests_completed'] ?? 0;
        presenceMoyenne = stats['attendance_rate'] ?? 0.0;

        joueurs = playersData.map((p) => {
          'id': p['id'],
          'nom': p['name'],
          'email': p['email'],
          'poids': p['weight'] ?? 70,
          'taille': p['height'] ?? 180,
          'role': p['role'] ?? 'Meneur',
          'present': p['is_present'] ?? true,
        }).toList();

        tests = testsData.map((t) => {
          'id': t['id'],
          'nom': t['name'],
          'description': t['description'] ?? '',
          'type': t['test_type'] ?? 'Technique',
          'duree': t['duration'] ?? '10 min',
          'joueurs': 1,
          'status': t['status'] == 'todo' ? 'Disponible' :
          t['status'] == 'in_progress' ? 'En cours' : 'Terminé',
          'status_code': t['status'] ?? 'todo',
          'player_name': t['player_name'] ?? 'Inconnu',
          'player_id': t['player'],
          'deadline': t['deadline'] ?? '2026-07-20',
          'result': t['result'],
        }).toList();

        exercises = exercisesData.map((e) => {
          'id': e['id'],
          'name': e['name'],
          'category': e['category'] ?? 'Général',
          'icon': _getIconFromName(e['icon_name'] ?? 'sports_basketball'),
          'color': _getColorFromString(e['color'] ?? 'blue'),
          'description': e['description'] ?? '',
          'duration': e['duration'] ?? '10 min',
          'difficulty': e['difficulty'] ?? 'Beginner',
        }).toList();

        _isLoading = false;
        _isRefreshing = false;
      });

      _initializeAttendance();
    } catch (e) {
      setState(() {
        _isLoading = false;
        _isRefreshing = false;
      });
      _showSnackBar('❌ Erreur: ${e.toString()}');
    }
  }

  IconData _getIconFromName(String iconName) {
    switch (iconName) {
      case 'sports_basketball': return Icons.sports_basketball;
      case 'waves': return Icons.waves;
      case 'track_changes': return Icons.track_changes;
      case 'sports_score': return Icons.sports_score;
      case 'cached': return Icons.cached;
      case 'shield': return Icons.shield;
      default: return Icons.fitness_center;
    }
  }

  Color _getColorFromString(String colorName) {
    switch (colorName.toLowerCase()) {
      case 'blue': return Colors.blue;
      case 'purple': return Colors.purple;
      case 'orange': return Colors.orange;
      case 'green': return Colors.green;
      case 'red': return Colors.red;
      case 'teal': return Colors.teal;
      default: return Colors.blue;
    }
  }

  void _initializeAttendance() {
    for (var player in joueurs) {
      _attendanceStatus[player['id']] = player['present'];
    }
  }

  // ============================================================
  // GESTION DES JOUEURS
  // ============================================================

  void _showAddPlayerDialog() {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController emailController = TextEditingController();
    final TextEditingController weightController = TextEditingController();
    final TextEditingController heightController = TextEditingController();
    String selectedRole = 'Meneur';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 24,
                right: 24,
                top: 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '👤 Ajouter un joueur',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: textColor),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: nameController,
                    style: const TextStyle(color: textColor),
                    decoration: InputDecoration(
                      labelText: 'Nom complet *',
                      labelStyle: const TextStyle(color: textMuted),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: bg,
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: orange, width: 2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: emailController,
                    style: const TextStyle(color: textColor),
                    decoration: InputDecoration(
                      labelText: 'Email',
                      labelStyle: const TextStyle(color: textMuted),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: bg,
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: orange, width: 2),
                      ),
                    ),
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: weightController,
                          style: const TextStyle(color: textColor),
                          decoration: InputDecoration(
                            labelText: 'Poids (kg)',
                            labelStyle: const TextStyle(color: textMuted),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            filled: true,
                            fillColor: bg,
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: orange, width: 2),
                            ),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: heightController,
                          style: const TextStyle(color: textColor),
                          decoration: InputDecoration(
                            labelText: 'Taille (cm)',
                            labelStyle: const TextStyle(color: textMuted),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            filled: true,
                            fillColor: bg,
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: orange, width: 2),
                            ),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: selectedRole,
                    dropdownColor: card,
                    style: const TextStyle(color: textColor),
                    decoration: InputDecoration(
                      labelText: 'Rôle',
                      labelStyle: const TextStyle(color: textMuted),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: bg,
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: orange, width: 2),
                      ),
                    ),
                    items: ['Meneur', 'Attaquant', 'Défenseur', 'Gardien', 'Milieu']
                        .map((role) => DropdownMenuItem<String>(
                      value: role,
                      child: Text(role, style: const TextStyle(color: textColor)),
                    ))
                        .toList(),
                    onChanged: (value) => setModalState(() => selectedRole = value!),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: orange,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      onPressed: () async {
                        if (nameController.text.trim().isEmpty) {
                          _showSnackBar('⚠️ Veuillez entrer un nom');
                          return;
                        }

                        try {
                          final newPlayer = await _coachService.createPlayer({
                            'name': nameController.text.trim(),
                            'email': emailController.text.trim(),
                            'weight': int.tryParse(weightController.text) ?? 70,
                            'height': int.tryParse(heightController.text) ?? 180,
                            'role': selectedRole,
                            'is_present': true,
                          });

                          setState(() {
                            joueurs.add({
                              'id': newPlayer['id'],
                              'nom': newPlayer['name'],
                              'email': newPlayer['email'],
                              'poids': newPlayer['weight'] ?? 70,
                              'taille': newPlayer['height'] ?? 180,
                              'role': newPlayer['role'] ?? 'Meneur',
                              'present': newPlayer['is_present'] ?? true,
                            });
                            totalJoueurs++;
                            _attendanceStatus[newPlayer['id']] = true;
                          });

                          Navigator.pop(context);
                          _showSnackBar('✅ Joueur ajouté avec succès');
                          _loadData();
                        } catch (e) {
                          _showSnackBar('❌ ${e.toString()}');
                        }
                      },
                      child: const Text(
                        'Ajouter le joueur',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showEditPlayerDialog(Map<String, dynamic> player) {
    final TextEditingController nameController = TextEditingController(text: player['nom']);
    final TextEditingController emailController = TextEditingController(text: player['email']);
    final TextEditingController weightController = TextEditingController(text: player['poids'].toString());
    final TextEditingController heightController = TextEditingController(text: player['taille'].toString());
    String selectedRole = player['role'] ?? 'Meneur';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 24,
                right: 24,
                top: 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '✏️ Modifier ${player['nom']}',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: textColor),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: nameController,
                    style: const TextStyle(color: textColor),
                    decoration: InputDecoration(
                      labelText: 'Nom complet *',
                      labelStyle: const TextStyle(color: textMuted),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: bg,
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: orange, width: 2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: emailController,
                    style: const TextStyle(color: textColor),
                    decoration: InputDecoration(
                      labelText: 'Email',
                      labelStyle: const TextStyle(color: textMuted),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: bg,
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: orange, width: 2),
                      ),
                    ),
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: weightController,
                          style: const TextStyle(color: textColor),
                          decoration: InputDecoration(
                            labelText: 'Poids (kg)',
                            labelStyle: const TextStyle(color: textMuted),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            filled: true,
                            fillColor: bg,
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: orange, width: 2),
                            ),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: heightController,
                          style: const TextStyle(color: textColor),
                          decoration: InputDecoration(
                            labelText: 'Taille (cm)',
                            labelStyle: const TextStyle(color: textMuted),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            filled: true,
                            fillColor: bg,
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: orange, width: 2),
                            ),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: selectedRole,
                    dropdownColor: card,
                    style: const TextStyle(color: textColor),
                    decoration: InputDecoration(
                      labelText: 'Rôle',
                      labelStyle: const TextStyle(color: textMuted),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: bg,
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: orange, width: 2),
                      ),
                    ),
                    items: ['Meneur', 'Attaquant', 'Défenseur', 'Gardien', 'Milieu']
                        .map((role) => DropdownMenuItem<String>(
                      value: role,
                      child: Text(role, style: const TextStyle(color: textColor)),
                    ))
                        .toList(),
                    onChanged: (value) => setModalState(() => selectedRole = value!),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: orange,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      onPressed: () async {
                        if (nameController.text.trim().isEmpty) {
                          _showSnackBar('⚠️ Veuillez entrer un nom');
                          return;
                        }

                        try {
                          await _coachService.updatePlayer(player['id'], {
                            'name': nameController.text.trim(),
                            'email': emailController.text.trim(),
                            'weight': int.tryParse(weightController.text) ?? 70,
                            'height': int.tryParse(heightController.text) ?? 180,
                            'role': selectedRole,
                            'is_present': player['present'],
                          });

                          setState(() {
                            final index = joueurs.indexWhere((j) => j['id'] == player['id']);
                            if (index != -1) {
                              joueurs[index]['nom'] = nameController.text.trim();
                              joueurs[index]['email'] = emailController.text.trim();
                              joueurs[index]['poids'] = int.tryParse(weightController.text) ?? 70;
                              joueurs[index]['taille'] = int.tryParse(heightController.text) ?? 180;
                              joueurs[index]['role'] = selectedRole;
                            }
                          });

                          Navigator.pop(context);
                          _showSnackBar('✅ Joueur modifié avec succès');
                          _loadData();
                        } catch (e) {
                          _showSnackBar('❌ ${e.toString()}');
                        }
                      },
                      child: const Text(
                        'Modifier le joueur',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _deletePlayer(int id, String nom) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('🗑️ Supprimer le joueur', style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
        content: Text(
          'Êtes-vous sûr de vouloir supprimer le joueur "$nom" ?',
          style: const TextStyle(color: textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler', style: TextStyle(color: textMuted)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await _coachService.deletePlayer(id);
                setState(() {
                  joueurs.removeWhere((j) => j['id'] == id);
                  totalJoueurs--;
                  _attendanceStatus.remove(id);
                });
                _showSnackBar('✅ Joueur supprimé');
                _loadData();
              } catch (e) {
                _showSnackBar('❌ ${e.toString()}');
              }
            },
            child: const Text('Supprimer', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _togglePresence(int id) {
    setState(() {
      _attendanceStatus[id] = !(_attendanceStatus[id] ?? false);
      final index = joueurs.indexWhere((j) => j['id'] == id);
      if (index != -1) {
        joueurs[index]['present'] = _attendanceStatus[id]!;
      }
      _updatePresenceMoyenne();
    });
  }

  void _updatePresenceMoyenne() {
    final presents = joueurs.where((j) => j['present'] == true).length;
    presenceMoyenne = joueurs.isEmpty ? 0 : (presents / joueurs.length) * 100;
  }

  // ============================================================
  // GESTION DES TESTS
  // ============================================================

  void _showAddTestDialog() {
    final TextEditingController titleController = TextEditingController();
    final TextEditingController descriptionController = TextEditingController();
    int? selectedPlayerId;
    DateTime? selectedDate;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 24,
                right: 24,
                top: 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '📝 Créer un test',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: textColor),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: titleController,
                    style: const TextStyle(color: textColor),
                    decoration: InputDecoration(
                      labelText: 'Nom du test',
                      labelStyle: const TextStyle(color: textMuted),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: bg,
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: orange, width: 2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descriptionController,
                    style: const TextStyle(color: textColor),
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: 'Description',
                      labelStyle: const TextStyle(color: textMuted),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: bg,
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: orange, width: 2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    value: selectedPlayerId,
                    dropdownColor: card,
                    style: const TextStyle(color: textColor),
                    decoration: InputDecoration(
                      labelText: 'Joueur *',
                      labelStyle: const TextStyle(color: textMuted),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: bg,
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: orange, width: 2),
                      ),
                    ),
                    items: joueurs.map((p) => DropdownMenuItem<int>(
                      value: p['id'],
                      child: Text(p['nom'], style: const TextStyle(color: textColor)),
                    )).toList(),
                    onChanged: (value) => setModalState(() => selectedPlayerId = value),
                    hint: const Text('Sélectionner un joueur', style: TextStyle(color: textMuted)),
                  ),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now().add(const Duration(days: 7)),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (picked != null) setModalState(() => selectedDate = picked);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.calendar_today, color: orange, size: 20),
                          const SizedBox(width: 12),
                          Text(
                            selectedDate == null
                                ? 'Sélectionner une date limite'
                                : '📅 ${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
                            style: TextStyle(
                              color: selectedDate == null ? textMuted : textColor,
                              fontWeight: selectedDate == null ? FontWeight.normal : FontWeight.w500,
                            ),
                          ),
                          const Spacer(),
                          const Icon(Icons.arrow_forward_ios, size: 16, color: textMuted),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: orange,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      onPressed: () async {
                        if (titleController.text.trim().isEmpty) {
                          _showSnackBar('⚠️ Veuillez entrer un nom');
                          return;
                        }
                        if (selectedPlayerId == null) {
                          _showSnackBar('⚠️ Veuillez sélectionner un joueur');
                          return;
                        }
                        if (selectedDate == null) {
                          _showSnackBar('⚠️ Veuillez sélectionner une date');
                          return;
                        }

                        try {
                          final newTest = await _coachService.createTest({
                            'name': titleController.text.trim(),
                            'description': descriptionController.text.trim(),
                            'player': selectedPlayerId,
                            'deadline': selectedDate!.toIso8601String().split('T')[0],
                            'status': 'todo',
                          });

                          setState(() {
                            tests.add({
                              'id': newTest['id'],
                              'nom': newTest['name'],
                              'description': newTest['description'] ?? '',
                              'type': 'Technique',
                              'duree': '10 min',
                              'joueurs': 1,
                              'status': 'Disponible',
                              'status_code': 'todo',
                              'player_name': newTest['player_name'] ?? 'Inconnu',
                              'player_id': newTest['player'],
                              'deadline': newTest['deadline'] ?? '',
                              'result': null,
                            });
                            testsDisponibles++;
                          });

                          Navigator.pop(context);
                          _showSnackBar('✅ Test créé avec succès');
                          _loadData();
                        } catch (e) {
                          _showSnackBar('❌ ${e.toString()}');
                        }
                      },
                      child: const Text(
                        'Créer le test',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _demarrerTest(int id) async {
    try {
      await _coachService.updateTestStatus(id, 'in_progress');
      await _loadData();

      final test = tests.firstWhere((t) => t['id'] == id);
      setState(() {
        _activeTestSession = test;
        _activePlayerIndex = joueurs.indexWhere((j) => j['id'] == test['player_id']);
        if (_activePlayerIndex == -1) _activePlayerIndex = 0;
        _scoreController.clear();
      });
      _showSnackBar('✅ Test démarré');
    } catch (e) {
      _showSnackBar('❌ ${e.toString()}');
    }
  }

  void _terminerTest(int id) async {
    try {
      final result = _scoreController.text.isNotEmpty ? _scoreController.text : 'Validé';
      await _coachService.updateTestStatus(id, 'completed', result: result);
      setState(() {
        _activeTestSession = null;
      });
      await _loadData();
      _showSnackBar('✅ Test terminé avec succès');
    } catch (e) {
      _showSnackBar('❌ ${e.toString()}');
    }
  }

  void _deleteTest(int id, String nom) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('🗑️ Supprimer le test', style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
        content: Text(
          'Êtes-vous sûr de vouloir supprimer le test "$nom" ?',
          style: const TextStyle(color: textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler', style: TextStyle(color: textMuted)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await _coachService.deleteTest(id);
                await _loadData();
                _showSnackBar('✅ Test supprimé');
              } catch (e) {
                _showSnackBar('❌ ${e.toString()}');
              }
            },
            child: const Text('Supprimer', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // GESTION DES EXERCICES
  // ============================================================

  void _showExerciseDetails(Map<String, dynamic> exercise) {
    setState(() {
      _selectedExercise = exercise;
      for (var player in joueurs) {
        _attendanceStatus[player['id']] = player['present'];
      }
    });

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.9,
          maxChildSize: 0.95,
          minChildSize: 0.5,
          builder: (context, scrollController) {
            final Color exerciseColor = exercise['color'] as Color;

            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 12),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: exerciseColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            exercise['icon'] as IconData,
                            color: exerciseColor,
                            size: 30,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                exercise['name'],
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: textColor,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  _buildInfoChip(exercise['category'] ?? 'Général', exerciseColor),
                                  const SizedBox(width: 6),
                                  _buildInfoChip(exercise['difficulty'] ?? 'Débutant', Colors.grey),
                                ],
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.grey),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 24, thickness: 1),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '📝 Description',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          exercise['description'] ?? '',
                          style: TextStyle(
                            color: Colors.grey[600],
                            height: 1.5,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _buildInfoContainer(
                                '⏱️ Duration',
                                exercise['duration'] ?? '10 min',
                                Colors.blue[50]!,
                                Colors.blue,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildInfoContainer(
                                '🎯 Difficulty',
                                exercise['difficulty'] ?? 'Débutant',
                                Colors.orange[50]!,
                                Colors.orange,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Text(
                              '👥 Présences',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: orange.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${_attendanceStatus.values.where((v) => v == true).length}/${joueurs.length}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: orange,
                                ),
                              ),
                            ),
                          ],
                        ),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              final allPresent = _attendanceStatus.values.every((v) => v == true);
                              for (var player in joueurs) {
                                _attendanceStatus[player['id']] = !allPresent;
                                player['present'] = !allPresent;
                              }
                              _updatePresenceMoyenne();
                            });
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: orange,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _attendanceStatus.values.every((v) => v == true)
                                    ? Icons.check_box
                                    : Icons.check_box_outline_blank,
                                size: 20,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _attendanceStatus.values.every((v) => v == true)
                                    ? 'Tout désélectionner'
                                    : 'Tout sélectionner',
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ListView.builder(
                      controller: scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: joueurs.length,
                      itemBuilder: (context, index) {
                        final player = joueurs[index];
                        final isPresent = _attendanceStatus[player['id']] ?? false;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: isPresent ? Colors.green[50] : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isPresent ? Colors.green[200]! : Colors.grey[200]!,
                              width: 1,
                            ),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            leading: CircleAvatar(
                              radius: 22,
                              backgroundColor: isPresent ? Colors.green[100] : Colors.grey[200],
                              child: Text(
                                player['nom'].substring(0, 1),
                                style: TextStyle(
                                  color: isPresent ? Colors.green[700] : Colors.grey[600],
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            title: Text(
                              player['nom'],
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: textColor,
                                fontSize: 15,
                              ),
                            ),
                            subtitle: Text(
                              '${player['role']} • ${player['taille']}cm • ${player['poids']}kg',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 12,
                              ),
                            ),
                            trailing: GestureDetector(
                              onTap: () => _togglePresence(player['id']),
                              child: Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: isPresent ? Colors.green : Colors.grey[300],
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  isPresent ? Icons.check : Icons.close,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: orange,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        onPressed: () async {
                          try {
                            final attendanceData = _attendanceStatus.entries.map((entry) {
                              return {
                                'player_id': entry.key,
                                'is_present': entry.value,
                              };
                            }).toList();

                            await _coachService.bulkUpdateAttendance(
                              exercise['id'],
                              attendanceData,
                            );

                            for (var player in joueurs) {
                              player['present'] = _attendanceStatus[player['id']] ?? false;
                            }
                            _updatePresenceMoyenne();
                            await _loadData();
                            Navigator.pop(context);
                            _showSnackBar('✅ Présences sauvegardées');
                          } catch (e) {
                            _showSnackBar('❌ ${e.toString()}');
                          }
                        },
                        child: const Text(
                          'Sauvegarder les présences',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildInfoChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _buildInfoContainer(String label, String value, Color bgColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(color: Colors.grey[600], fontSize: 10),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: textColor,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  // ============================================================
  // UTILS
  // ============================================================

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: textColor)),
        backgroundColor: Colors.white,
        elevation: 4,
        margin: const EdgeInsets.all(16),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _handleLogout() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Déconnexion', style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
        content: const Text('Êtes-vous sûr de vouloir vous déconnecter ?', style: TextStyle(color: textMuted)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler', style: TextStyle(color: textMuted)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _authService.logout();
              if (mounted) {
                Navigator.pushReplacementNamed(context, '/login');
              }
            },
            child: const Text('Se déconnecter', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    if (_activeTestSession != null) {
      return _buildActiveSessionLayout();
    }

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: card,
        elevation: 0,
        title: Text(
          _currentTab == 0 ? 'Coach Dashboard' :
          _currentTab == 1 ? 'Tests' :
          _currentTab == 2 ? 'Exercices' :
          _currentTab == 3 ? 'Joueurs' : 'Mon Profil',
          style: const TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: orange),
            onPressed: _loadData,
            tooltip: 'Rafraîchir',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : IndexedStack(
        index: _currentTab,
        children: [
          _buildOverviewTab(),
          _buildTestsTab(),
          _buildExercisesTab(),
          _buildPlayersTab(),
          _buildProfileTab(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          backgroundColor: card,
          selectedItemColor: orange,
          unselectedItemColor: Colors.grey[400],
          currentIndex: _currentTab,
          elevation: 0,
          onTap: (int index) => setState(() => _currentTab = index),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.dashboard_outlined), label: 'Dashboard'),
            BottomNavigationBarItem(icon: Icon(Icons.science_outlined), label: 'Tests'),
            BottomNavigationBarItem(icon: Icon(Icons.fitness_center), label: 'Exercices'),
            BottomNavigationBarItem(icon: Icon(Icons.people_outlined), label: 'Joueurs'),
            BottomNavigationBarItem(icon: Icon(Icons.person_outlined), label: 'Profil'),
          ],
        ),
      ),
      floatingActionButton: _currentTab == 1
          ? FloatingActionButton(
        onPressed: _showAddTestDialog,
        backgroundColor: orange,
        child: const Icon(Icons.add, color: Colors.white),
      )
          : _currentTab == 3
          ? FloatingActionButton(
        onPressed: _showAddPlayerDialog,
        backgroundColor: orange,
        child: const Icon(Icons.add, color: Colors.white),
      )
          : null,
    );
  }

  // ============================================================
  // TAB 1: OVERVIEW
  // ============================================================
  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '📊 Vue d\'ensemble',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor),
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.3,
            children: [
              _kpiCard('$totalJoueurs', 'Joueurs', Icons.people, Colors.blue),
              _kpiCard('$testsDisponibles', 'Tests dispo', Icons.science, Colors.amber),
              _kpiCard('$testsEnCours', 'En cours', Icons.pending_actions, orange),
              _kpiCard('${presenceMoyenne.toStringAsFixed(0)}%', 'Présence', Icons.trending_up, Colors.green),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: card,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.sports_basketball, color: orange, size: 28),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '👨‍🏫 Coach Dashboard',
                        style: TextStyle(fontWeight: FontWeight.bold, color: textColor, fontSize: 16),
                      ),
                      Text(
                        'Gérez vos joueurs, tests et présences',
                        style: TextStyle(color: textMuted, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _kpiCard(String value, String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 24),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: textColor),
              ),
              Text(
                label,
                style: TextStyle(fontSize: 11, color: Colors.grey[600]),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // TAB 2: TESTS
  // ============================================================
  Widget _buildTestsTab() {
    if (tests.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.science_outlined, size: 64, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text('Aucun test disponible', style: TextStyle(color: textMuted)),
            const SizedBox(height: 8),
            Text('Cliquez sur + pour en ajouter', style: TextStyle(color: textMuted, fontSize: 12)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: tests.length,
      itemBuilder: (context, index) {
        final test = tests[index];
        return _testCard(test);
      },
    );
  }

  Widget _testCard(Map<String, dynamic> test) {
    Color statusColor;
    IconData statusIcon;

    switch (test['status_code']) {
      case 'todo':
        statusColor = Colors.green;
        statusIcon = Icons.access_time;
        break;
      case 'in_progress':
        statusColor = Colors.orange;
        statusIcon = Icons.pending;
        break;
      case 'completed':
        statusColor = Colors.blue;
        statusIcon = Icons.check_circle;
        break;
      default:
        statusColor = Colors.grey;
        statusIcon = Icons.help;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  test['nom'],
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textColor),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(statusIcon, color: statusColor, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      test['status'],
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('👤 ${test['player_name']}', style: TextStyle(color: textMuted, fontSize: 13)),
          if (test['description'] != null && test['description'].isNotEmpty)
            Text(test['description'], style: TextStyle(color: textMuted, fontSize: 12)),
          const SizedBox(height: 8),
          Text('📅 ${test['deadline']}', style: TextStyle(color: textMuted, fontSize: 12)),
          if (test['result'] != null && test['result'].isNotEmpty)
            Text('🏆 Résultat: ${test['result']}', style: TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (test['status_code'] == 'todo')
                ElevatedButton.icon(
                  onPressed: () => _demarrerTest(test['id']),
                  icon: const Icon(Icons.play_arrow, size: 16),
                  label: const Text('Démarrer'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: orange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              if (test['status_code'] == 'in_progress')
                ElevatedButton.icon(
                  onPressed: () => _terminerTest(test['id']),
                  icon: const Icon(Icons.check, size: 16),
                  label: const Text('Terminer'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              if (test['status_code'] == 'completed')
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle, size: 16, color: Colors.green.shade700),
                      const SizedBox(width: 4),
                      Text(
                        test['result'] ?? 'Terminé',
                        style: TextStyle(color: Colors.green.shade700, fontWeight: FontWeight.w600, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                onPressed: () => _deleteTest(test['id'], test['nom']),
                iconSize: 20,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // TAB 3: EXERCICES
  // ============================================================
  Widget _buildExercisesTab() {
    if (exercises.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.fitness_center, size: 64, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text('Aucun exercice disponible', style: TextStyle(color: textMuted)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: exercises.length,
      itemBuilder: (context, index) {
        final exercise = exercises[index];
        return GestureDetector(
          onTap: () => _showExerciseDetails(exercise),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: card,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
              border: Border.all(
                color: (exercise['color'] as Color).withOpacity(0.15),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: (exercise['color'] as Color).withOpacity(0.10),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    exercise['icon'] as IconData,
                    color: exercise['color'] as Color,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exercise['name'],
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          _buildCategoryChip(exercise['category'] ?? 'Général', exercise['color'] as Color),
                          _buildCategoryChip(exercise['difficulty'] ?? 'Débutant', Colors.grey),
                          _buildCategoryChip(exercise['duration'] ?? '10 min', Colors.blue),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        exercise['description'] ?? '',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: orange.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward_ios,
                    color: orange,
                    size: 16,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // TAB 4: PLAYERS (JOUEURS)
  // ============================================================
  Widget _buildPlayersTab() {
    if (joueurs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline, size: 64, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text('Aucun joueur enregistré', style: TextStyle(color: textMuted)),
            const SizedBox(height: 8),
            Text('Cliquez sur + pour ajouter un joueur', style: TextStyle(color: textMuted, fontSize: 12)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: joueurs.length,
      itemBuilder: (context, index) {
        final player = joueurs[index];
        return _playerCard(player);
      },
    );
  }

  Widget _playerCard(Map<String, dynamic> player) {
    final isPresent = player['present'] ?? false;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isPresent ? Colors.green[50] : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: isPresent ? Colors.green[200]! : Colors.grey[200]!,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: isPresent ? Colors.green[100] : Colors.grey[200],
                child: Text(
                  player['nom'].substring(0, 1).toUpperCase(),
                  style: TextStyle(
                    color: isPresent ? Colors.green[700] : Colors.grey[600],
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      player['nom'],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: textColor,
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          '${player['role']}',
                          style: TextStyle(
                            color: orange,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '• ${player['taille']}cm • ${player['poids']}kg',
                          style: TextStyle(
                            color: textMuted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      player['email'],
                      style: TextStyle(
                        color: textMuted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isPresent ? Colors.green[100] : Colors.red[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  isPresent ? '✅ Présent' : '❌ Absent',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: isPresent ? Colors.green[700] : Colors.red[700],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              // Bouton Présence/Absence
              OutlinedButton.icon(
                onPressed: () => _togglePresence(player['id']),
                icon: Icon(
                  isPresent ? Icons.close : Icons.check,
                  size: 16,
                  color: isPresent ? Colors.red : Colors.green,
                ),
                label: Text(
                  isPresent ? 'Marquer absent' : 'Marquer présent',
                  style: TextStyle(
                    fontSize: 12,
                    color: isPresent ? Colors.red : Colors.green,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: isPresent ? Colors.red : Colors.green),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Bouton Modifier
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.blue),
                onPressed: () => _showEditPlayerDialog(player),
                iconSize: 20,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 4),
              // Bouton Supprimer
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                onPressed: () => _deletePlayer(player['id'], player['nom']),
                iconSize: 20,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // TAB 5: PROFILE
  // ============================================================
  Widget _buildProfileTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: card,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [orange, Color(0xFFFF8A65)],
                    ),
                  ),
                  child: Center(
                    child: Text(
                      coachProfile['name'].isNotEmpty ? coachProfile['name'][0].toUpperCase() : 'C',
                      style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  coachProfile['name'].isNotEmpty ? coachProfile['name'] : 'Coach',
                  style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: textColor),
                ),
                const SizedBox(height: 4),
                Text(
                  coachProfile['specialization'],
                  style: TextStyle(color: orange, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 4),
                Text(
                  coachProfile['team'],
                  style: TextStyle(color: textMuted),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: coachProfile['certifications'].map<Widget>((cert) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: orange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(cert, style: TextStyle(fontSize: 10, color: orange)),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: card,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                _profileMenuItem(Icons.email_outlined, coachProfile['email']),
                const Divider(height: 1),
                _profileMenuItem(Icons.phone_outlined, coachProfile['phone']),
                const Divider(height: 1),
                _profileMenuItem(Icons.work_outline, '${coachProfile['experience']} d\'expérience'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _handleLogout,
              icon: const Icon(Icons.logout),
              label: const Text('Déconnexion'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _profileMenuItem(IconData icon, String text) {
    return ListTile(
      leading: Icon(icon, color: textMuted, size: 20),
      title: Text(text, style: TextStyle(color: textColor)),
      contentPadding: EdgeInsets.zero,
    );
  }

  // ============================================================
  // ACTIVE SESSION OVERLAY
  // ============================================================
  Widget _buildActiveSessionLayout() {
    final currentAthlete = _activePlayerIndex < joueurs.length
        ? joueurs[_activePlayerIndex]
        : null;

    if (currentAthlete == null) {
      return const Scaffold(
        body: Center(child: Text('Aucun joueur disponible')),
      );
    }

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: card,
        elevation: 0,
        title: Text(
          'Session: ${_activeTestSession!['nom']}',
          style: const TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close, color: textColor),
          onPressed: () => setState(() => _activeTestSession = null),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: card,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currentAthlete['nom'],
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: textColor),
                        ),
                        Text(currentAthlete['role'], style: TextStyle(color: orange)),
                      ],
                    ),
                    const Icon(Icons.sports_basketball, color: orange, size: 40),
                  ],
                ),
              ),
              const Center(
                child: Text(
                  '⏱️ 00:00',
                  style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: textColor),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ElevatedButton.icon(
                    onPressed: _activePlayerIndex > 0
                        ? () => setState(() => _activePlayerIndex--)
                        : null,
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Précédent'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[200],
                      foregroundColor: textColor,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: _activePlayerIndex < joueurs.length - 1
                        ? () => setState(() => _activePlayerIndex++)
                        : null,
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text('Suivant'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[200],
                      foregroundColor: textColor,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ],
              ),
              TextField(
                controller: _scoreController,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: textColor),
                decoration: InputDecoration(
                  hintText: 'Saisir le score',
                  hintStyle: TextStyle(color: textMuted),
                  filled: true,
                  fillColor: card,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: orange, width: 2),
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.red),
                        foregroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () => setState(() => _activeTestSession = null),
                      child: const Text('Annuler', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () => _terminerTest(_activeTestSession!['id']),
                      child: const Text('Valider', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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

  @override
  void dispose() {
    _scoreController.dispose();
    super.dispose();
  }
}