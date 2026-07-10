// lib/pages/admin_page.dart
import 'package:flutter/material.dart';
import 'package:testhackthon/services/auth_service.dart';
import 'package:testhackthon/services/admin_service.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final AuthService _authService = AuthService();
  final AdminService _adminService = AdminService();

  // ============================================================
  // COULEURS
  // ============================================================
  static const Color _bgLight = Color(0xFFF8F9FA);
  static const Color _cardBg = Color(0xFFFFFFFF);
  static const Color _primaryOrange = Color(0xFFFF6B00);
  static const Color _textDark = Color(0xFF1A1A1A);
  static const Color _textMuted = Color(0xFF6C757D);
  static const Color _borderLight = Color(0xFFE9ECEF);

  // ============================================================
  // DONNÉES
  // ============================================================
  int totalClubs = 0;
  int totalCoachs = 0;
  int totalEquipes = 0;
  bool isLoading = true;

  List<Map<String, dynamic>> clubs = [];
  List<Map<String, dynamic>> coachs = [];
  List<Map<String, dynamic>> equipes = [];

  // ============================================================
  // INIT
  // ============================================================

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => isLoading = true);
    try {
      final stats = await _adminService.getDashboardStats();
      final clubsData = await _adminService.getClubs();
      final coachesData = await _adminService.getCoaches();
      final teamsData = await _adminService.getTeams();

      setState(() {
        totalClubs = stats['total_clubs'] ?? 0;
        totalCoachs = stats['total_coaches'] ?? 0;
        totalEquipes = stats['total_teams'] ?? 0;
        clubs = clubsData;
        coachs = coachesData;
        equipes = teamsData;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      _showSnackBar('❌ Erreur: ${e.toString()}');
    }
  }

  // ============================================================
  // STYLE INPUT - AVEC TEXTE NOIR
  // ============================================================
  InputDecoration _inputStyle(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: _textMuted, fontSize: 14),
      prefixIcon: Icon(icon, color: _primaryOrange, size: 20),
      filled: true,
      fillColor: const Color(0xFFF8F9FA),
      floatingLabelStyle: const TextStyle(color: _primaryOrange, fontWeight: FontWeight.bold),
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      hintStyle: const TextStyle(color: _textDark),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _borderLight, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _primaryOrange, width: 1.5),
      ),
    );
  }

  // ============================================================
  // CLUBS
  // ============================================================
  void _ajouterClub() {
    TextEditingController nomController = TextEditingController();
    TextEditingController villeController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        backgroundColor: _cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('🏀 Ajouter un Club', style: TextStyle(color: _textDark, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nomController,
              decoration: _inputStyle('Nom du club', Icons.business),
              style: const TextStyle(color: _textDark), // ✅ TEXTE NOIR
            ),
            const SizedBox(height: 14),
            TextField(
              controller: villeController,
              decoration: _inputStyle('Ville', Icons.location_on),
              style: const TextStyle(color: _textDark), // ✅ TEXTE NOIR
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler', style: TextStyle(color: _textMuted))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: _primaryOrange, foregroundColor: Colors.white),
            onPressed: () async {
              if (nomController.text.isNotEmpty) {
                try {
                  final newClub = await _adminService.createClub({
                    'name': nomController.text,
                    'logo': '🏀',
                    'city': villeController.text.isNotEmpty ? villeController.text : 'Inconnue',
                    'is_active': true,
                  });
                  setState(() {
                    clubs.add(newClub);
                    totalClubs++;
                  });
                  Navigator.pop(context);
                  _showSnackBar('✅ Club ajouté');
                } catch (e) {
                  _showSnackBar('❌ ${e.toString()}');
                }
              }
            },
            child: const Text('Ajouter', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _modifierClub(Map<String, dynamic> club) {
    TextEditingController nomController = TextEditingController(text: club['name']);
    TextEditingController villeController = TextEditingController(text: club['city']);

    showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        backgroundColor: _cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('✏️ Modifier ${club['name']}', style: const TextStyle(color: _textDark, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nomController,
              decoration: _inputStyle('Nom du club', Icons.business),
              style: const TextStyle(color: _textDark), // ✅ TEXTE NOIR
            ),
            const SizedBox(height: 14),
            TextField(
              controller: villeController,
              decoration: _inputStyle('Ville', Icons.location_on),
              style: const TextStyle(color: _textDark), // ✅ TEXTE NOIR
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler', style: TextStyle(color: _textMuted))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: _primaryOrange, foregroundColor: Colors.white),
            onPressed: () async {
              if (nomController.text.isNotEmpty) {
                try {
                  await _adminService.updateClub(club['id'], {
                    'name': nomController.text,
                    'logo': club['logo'],
                    'city': villeController.text,
                    'is_active': true,
                  });
                  setState(() {
                    final index = clubs.indexWhere((c) => c['id'] == club['id']);
                    if (index != -1) {
                      clubs[index]['name'] = nomController.text;
                      clubs[index]['city'] = villeController.text;
                    }
                  });
                  Navigator.pop(context);
                  _showSnackBar('✅ Club modifié');
                } catch (e) {
                  _showSnackBar('❌ ${e.toString()}');
                }
              }
            },
            child: const Text('Modifier', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _supprimerClub(int id, String nom) {
    showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        backgroundColor: _cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('🗑️ Suppression', style: TextStyle(color: _textDark, fontWeight: FontWeight.bold)),
        content: Text('Supprimer le club "$nom" ?', style: const TextStyle(color: _textDark)), // ✅ TEXTE NOIR
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler', style: TextStyle(color: _textMuted))),
          TextButton(
            onPressed: () async {
              try {
                await _adminService.deleteClub(id);
                setState(() {
                  clubs.removeWhere((c) => c['id'] == id);
                  totalClubs--;
                });
                Navigator.pop(context);
                _showSnackBar('✅ Club supprimé');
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
  // ÉQUIPES
  // ============================================================
  void _ajouterEquipe() {
    TextEditingController nomController = TextEditingController();
    TextEditingController joueursController = TextEditingController();
    int? selectedClubId = clubs.isNotEmpty ? clubs[0]['id'] : null;
    String selectedClubName = clubs.isNotEmpty ? clubs[0]['name'] : 'Aucun';
    String selectedCategorie = 'U19';

    showDialog(
      context: context,
      builder: (BuildContext context) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          backgroundColor: _cardBg,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('🛡️ Ajouter une Équipe', style: TextStyle(color: _textDark, fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nomController,
                decoration: _inputStyle("Nom de l'équipe", Icons.shield),
                style: const TextStyle(color: _textDark), // ✅ TEXTE NOIR
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: selectedClubName,
                dropdownColor: _cardBg,
                items: clubs.map<DropdownMenuItem<String>>((e) {
                  return DropdownMenuItem<String>(
                      value: e['name'].toString(),
                      child: Text(e['name'].toString(), style: const TextStyle(color: _textDark))
                  );
                }).toList(),
                onChanged: (value) {
                  setStateDialog(() {
                    selectedClubName = value!;
                    final club = clubs.firstWhere((c) => c['name'] == value);
                    selectedClubId = club['id'];
                  });
                },
                decoration: _inputStyle('Club parent', Icons.business),
                style: const TextStyle(color: _textDark), // ✅ TEXTE NOIR
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: selectedCategorie,
                dropdownColor: _cardBg,
                items: ['U15', 'U17', 'U19', 'Senior']
                    .map<DropdownMenuItem<String>>((e) => DropdownMenuItem(
                    value: e,
                    child: Text(e, style: const TextStyle(color: _textDark))
                ))
                    .toList(),
                onChanged: (value) => setStateDialog(() => selectedCategorie = value!),
                decoration: _inputStyle('Catégorie', Icons.fact_check),
                style: const TextStyle(color: _textDark), // ✅ TEXTE NOIR
              ),
              const SizedBox(height: 12),
              TextField(
                controller: joueursController,
                decoration: _inputStyle('Nombre de joueurs', Icons.groups),
                keyboardType: TextInputType.number,
                style: const TextStyle(color: _textDark), // ✅ TEXTE NOIR
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler', style: TextStyle(color: _textMuted))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: _primaryOrange, foregroundColor: Colors.white),
              onPressed: () async {
                if (nomController.text.isNotEmpty && selectedClubId != null) {
                  try {
                    final newTeam = await _adminService.createTeam({
                      'name': nomController.text,
                      'club': selectedClubId,
                      'category': selectedCategorie,
                      'number_of_players': joueursController.text.isNotEmpty ? int.parse(joueursController.text) : 0,
                      'is_active': true,
                    });
                    setState(() {
                      equipes.add(newTeam);
                      totalEquipes++;
                    });
                    Navigator.pop(context);
                    _showSnackBar('✅ Équipe ajoutée');
                  } catch (e) {
                    _showSnackBar('❌ ${e.toString()}');
                  }
                }
              },
              child: const Text('Ajouter', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  void _modifierEquipe(Map<String, dynamic> equipe) {
    TextEditingController nomController = TextEditingController(text: equipe['name']);
    TextEditingController joueursController = TextEditingController(text: equipe['number_of_players'].toString());
    int? selectedClubId = equipe['club'];
    String selectedClubName = equipe['club_name'] ?? 'Aucun';
    String selectedCategorie = equipe['category'] ?? 'U19';

    showDialog(
      context: context,
      builder: (BuildContext context) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          backgroundColor: _cardBg,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('✏️ Modifier ${equipe['name']}', style: const TextStyle(color: _textDark, fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nomController,
                decoration: _inputStyle("Nom de l'équipe", Icons.shield),
                style: const TextStyle(color: _textDark), // ✅ TEXTE NOIR
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: selectedClubName,
                dropdownColor: _cardBg,
                items: clubs.map<DropdownMenuItem<String>>((e) {
                  return DropdownMenuItem<String>(
                      value: e['name'].toString(),
                      child: Text(e['name'].toString(), style: const TextStyle(color: _textDark))
                  );
                }).toList(),
                onChanged: (value) {
                  setStateDialog(() {
                    selectedClubName = value!;
                    final club = clubs.firstWhere((c) => c['name'] == value);
                    selectedClubId = club['id'];
                  });
                },
                decoration: _inputStyle('Club parent', Icons.business),
                style: const TextStyle(color: _textDark), // ✅ TEXTE NOIR
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: selectedCategorie,
                dropdownColor: _cardBg,
                items: ['U15', 'U17', 'U19', 'Senior']
                    .map<DropdownMenuItem<String>>((e) => DropdownMenuItem(
                    value: e,
                    child: Text(e, style: const TextStyle(color: _textDark))
                ))
                    .toList(),
                onChanged: (value) => setStateDialog(() => selectedCategorie = value!),
                decoration: _inputStyle('Catégorie', Icons.fact_check),
                style: const TextStyle(color: _textDark), // ✅ TEXTE NOIR
              ),
              const SizedBox(height: 12),
              TextField(
                controller: joueursController,
                decoration: _inputStyle('Nombre de joueurs', Icons.groups),
                keyboardType: TextInputType.number,
                style: const TextStyle(color: _textDark), // ✅ TEXTE NOIR
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler', style: TextStyle(color: _textMuted))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: _primaryOrange, foregroundColor: Colors.white),
              onPressed: () async {
                if (nomController.text.isNotEmpty && selectedClubId != null) {
                  try {
                    await _adminService.updateTeam(equipe['id'], {
                      'name': nomController.text,
                      'club': selectedClubId,
                      'category': selectedCategorie,
                      'number_of_players': joueursController.text.isNotEmpty ? int.parse(joueursController.text) : 0,
                      'is_active': true,
                    });
                    setState(() {
                      final index = equipes.indexWhere((e) => e['id'] == equipe['id']);
                      if (index != -1) {
                        equipes[index]['name'] = nomController.text;
                        equipes[index]['club'] = selectedClubId;
                        equipes[index]['club_name'] = selectedClubName;
                        equipes[index]['category'] = selectedCategorie;
                        equipes[index]['number_of_players'] = joueursController.text.isNotEmpty ? int.parse(joueursController.text) : 0;
                      }
                    });
                    Navigator.pop(context);
                    _showSnackBar('✅ Équipe modifiée');
                  } catch (e) {
                    _showSnackBar('❌ ${e.toString()}');
                  }
                }
              },
              child: const Text('Modifier', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  void _supprimerEquipe(int id, String nom) {
    showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        backgroundColor: _cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('🗑️ Suppression', style: TextStyle(color: _textDark, fontWeight: FontWeight.bold)),
        content: Text('Supprimer l\'équipe "$nom" ?', style: const TextStyle(color: _textDark)), // ✅ TEXTE NOIR
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler', style: TextStyle(color: _textMuted))),
          TextButton(
            onPressed: () async {
              try {
                await _adminService.deleteTeam(id);
                setState(() {
                  equipes.removeWhere((e) => e['id'] == id);
                  totalEquipes--;
                });
                Navigator.pop(context);
                _showSnackBar('✅ Équipe supprimée');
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
  // COACHS
  // ============================================================
  void _ajouterCoach() {
    TextEditingController nomController = TextEditingController();
    TextEditingController emailController = TextEditingController();
    TextEditingController phoneController = TextEditingController();
    TextEditingController expController = TextEditingController();
    int? selectedTeamId = equipes.isNotEmpty ? equipes[0]['id'] : null;
    String selectedTeamName = equipes.isNotEmpty ? equipes[0]['name'] : 'Aucune';

    showDialog(
      context: context,
      builder: (BuildContext context) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          backgroundColor: _cardBg,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('👨‍🏫 Ajouter un Coach', style: TextStyle(color: _textDark, fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nomController,
                  decoration: _inputStyle('Nom complet', Icons.person),
                  style: const TextStyle(color: _textDark), // ✅ TEXTE NOIR
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: emailController,
                  decoration: _inputStyle('Email', Icons.email),
                  style: const TextStyle(color: _textDark), // ✅ TEXTE NOIR
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: phoneController,
                  decoration: _inputStyle('Téléphone', Icons.phone),
                  style: const TextStyle(color: _textDark), // ✅ TEXTE NOIR
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: expController,
                  decoration: _inputStyle('Expérience', Icons.star),
                  style: const TextStyle(color: _textDark), // ✅ TEXTE NOIR
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedTeamName,
                  dropdownColor: _cardBg,
                  items: equipes.map<DropdownMenuItem<String>>((e) {
                    return DropdownMenuItem<String>(
                      value: e['name'].toString(),
                      child: Text(e['name'].toString(), style: const TextStyle(color: _textDark)),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setStateDialog(() {
                      selectedTeamName = value!;
                      final team = equipes.firstWhere((t) => t['name'] == value);
                      selectedTeamId = team['id'];
                    });
                  },
                  decoration: _inputStyle('Équipe assignée', Icons.sports_basketball),
                  style: const TextStyle(color: _textDark), // ✅ TEXTE NOIR
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler', style: TextStyle(color: _textMuted))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: _primaryOrange, foregroundColor: Colors.white),
              onPressed: () async {
                if (nomController.text.isNotEmpty) {
                  try {
                    final newCoach = await _adminService.createCoach({
                      'name': nomController.text,
                      'email': emailController.text,
                      'phone': phoneController.text,
                      'experience': expController.text,
                      'team': selectedTeamId,
                      'is_active': true,
                    });
                    setState(() {
                      coachs.add(newCoach);
                      totalCoachs++;
                    });
                    Navigator.pop(context);
                    _showSnackBar('✅ Coach ajouté');
                  } catch (e) {
                    _showSnackBar('❌ ${e.toString()}');
                  }
                }
              },
              child: const Text('Ajouter', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  void _modifierCoach(Map<String, dynamic> coach) {
    TextEditingController nomController = TextEditingController(text: coach['name']);
    TextEditingController emailController = TextEditingController(text: coach['email']);
    TextEditingController phoneController = TextEditingController(text: coach['phone']);
    TextEditingController expController = TextEditingController(text: coach['experience']);
    int? selectedTeamId = coach['team'];
    String selectedTeamName = coach['team_name'] ?? 'Aucune';

    showDialog(
      context: context,
      builder: (BuildContext context) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          backgroundColor: _cardBg,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('✏️ Modifier ${coach['name']}', style: const TextStyle(color: _textDark, fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nomController,
                  decoration: _inputStyle('Nom complet', Icons.person),
                  style: const TextStyle(color: _textDark), // ✅ TEXTE NOIR
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: emailController,
                  decoration: _inputStyle('Email', Icons.email),
                  style: const TextStyle(color: _textDark), // ✅ TEXTE NOIR
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: phoneController,
                  decoration: _inputStyle('Téléphone', Icons.phone),
                  style: const TextStyle(color: _textDark), // ✅ TEXTE NOIR
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: expController,
                  decoration: _inputStyle('Expérience', Icons.star),
                  style: const TextStyle(color: _textDark), // ✅ TEXTE NOIR
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedTeamName,
                  dropdownColor: _cardBg,
                  items: [
                    const DropdownMenuItem<String>(
                      value: 'Aucune',
                      child: Text('Aucune équipe'),
                    ),
                    ...equipes.map<DropdownMenuItem<String>>((e) {
                      return DropdownMenuItem<String>(
                        value: e['name'].toString(),
                        child: Text(e['name'].toString(), style: const TextStyle(color: _textDark)),
                      );
                    }),
                  ],
                  onChanged: (value) {
                    setStateDialog(() {
                      selectedTeamName = value!;
                      if (value != 'Aucune') {
                        final team = equipes.firstWhere((t) => t['name'] == value);
                        selectedTeamId = team['id'];
                      } else {
                        selectedTeamId = null;
                      }
                    });
                  },
                  decoration: _inputStyle('Équipe assignée', Icons.sports_basketball),
                  style: const TextStyle(color: _textDark), // ✅ TEXTE NOIR
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler', style: TextStyle(color: _textMuted))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: _primaryOrange, foregroundColor: Colors.white),
              onPressed: () async {
                if (nomController.text.isNotEmpty) {
                  try {
                    await _adminService.updateCoach(coach['id'], {
                      'name': nomController.text,
                      'email': emailController.text,
                      'phone': phoneController.text,
                      'experience': expController.text,
                      'team': selectedTeamId,
                      'is_active': true,
                    });
                    setState(() {
                      final index = coachs.indexWhere((c) => c['id'] == coach['id']);
                      if (index != -1) {
                        coachs[index]['name'] = nomController.text;
                        coachs[index]['email'] = emailController.text;
                        coachs[index]['phone'] = phoneController.text;
                        coachs[index]['experience'] = expController.text;
                        coachs[index]['team'] = selectedTeamId;
                        coachs[index]['team_name'] = selectedTeamName;
                      }
                    });
                    Navigator.pop(context);
                    _showSnackBar('✅ Coach modifié');
                  } catch (e) {
                    _showSnackBar('❌ ${e.toString()}');
                  }
                }
              },
              child: const Text('Modifier', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  void _supprimerCoach(int id, String nom) {
    showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        backgroundColor: _cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('🗑️ Suppression', style: TextStyle(color: _textDark, fontWeight: FontWeight.bold)),
        content: Text('Supprimer le coach "$nom" ?', style: const TextStyle(color: _textDark)), // ✅ TEXTE NOIR
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler', style: TextStyle(color: _textMuted))),
          TextButton(
            onPressed: () async {
              try {
                await _adminService.deleteCoach(id);
                setState(() {
                  coachs.removeWhere((c) => c['id'] == id);
                  totalCoachs--;
                });
                Navigator.pop(context);
                _showSnackBar('✅ Coach supprimé');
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
  // UTILS
  // ============================================================

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: _textDark)),
        backgroundColor: Colors.white,
        elevation: 4,
        margin: const EdgeInsets.all(16),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _logout() async {
    await _authService.logout();
    Navigator.pushReplacementNamed(context, '/login');
    _showSnackBar('👋 Déconnexion');
  }

  Widget _kpiCard(String value, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        decoration: BoxDecoration(
          color: _cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _borderLight, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 13, color: _textMuted)),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // INTERFACE
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: _bgLight,
        appBar: AppBar(
          title: const Text('Basket Management', style: TextStyle(color: _textDark, fontWeight: FontWeight.bold)),
          backgroundColor: _cardBg,
          elevation: 0,
          shape: const Border(bottom: BorderSide(color: _borderLight, width: 1)),
          actions: [
            IconButton(
              icon: const Icon(Icons.power_settings_new, color: Colors.redAccent),
              onPressed: _logout,
            ),
          ],
        ),
        body: isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
          children: [
            Container(
              color: _cardBg,
              child: const TabBar(
                labelColor: _primaryOrange,
                unselectedLabelColor: _textMuted,
                indicatorColor: _primaryOrange,
                indicatorWeight: 3,
                tabs: [
                  Tab(icon: Icon(Icons.analytics_outlined), text: 'Stats'),
                  Tab(icon: Icon(Icons.domain_outlined), text: 'Clubs'),
                  Tab(icon: Icon(Icons.badge_outlined), text: 'Coachs'),
                  Tab(icon: Icon(Icons.groups_outlined), text: 'Équipes'),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _buildDashboardTab(),
                  _buildClubsTab(),
                  _buildCoachsTab(),
                  _buildEquipesTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // ONGLETS
  // ============================================================
  Widget _buildDashboardTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Vue d\'ensemble', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: _textDark)),
          const Text('Statistiques globales', style: TextStyle(fontSize: 13, color: _textMuted)),
          const SizedBox(height: 20),
          Row(
            children: [
              _kpiCard('$totalClubs', '🏛️ Clubs', _primaryOrange),
              const SizedBox(width: 14),
              _kpiCard('$totalCoachs', '👨‍🏫 Coachs', Colors.blueAccent),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _kpiCard('$totalEquipes', '🛡️ Équipes', Colors.teal),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildClubsTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Clubs', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: _textDark)),
              ElevatedButton.icon(
                onPressed: _ajouterClub,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Ajouter'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryOrange,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: clubs.length,
            itemBuilder: (context, index) {
              final club = clubs[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: _cardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _borderLight, width: 1),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFFF8F9FA),
                    child: Text(club['logo'] ?? '🏀', style: const TextStyle(fontSize: 22)),
                  ),
                  title: Text(club['name'], style: const TextStyle(fontWeight: FontWeight.bold, color: _textDark)),
                  subtitle: Text(club['city'] ?? 'Ville inconnue', style: const TextStyle(color: _textMuted)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _modifierClub(club),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                        onPressed: () => _supprimerClub(club['id'], club['name']),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCoachsTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Coachs', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: _textDark)),
              ElevatedButton.icon(
                onPressed: _ajouterCoach,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Ajouter'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: coachs.length,
            itemBuilder: (context, index) {
              final coach = coachs[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: _cardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _borderLight, width: 1),
                ),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFEDF2FF),
                    child: Icon(Icons.person, color: Colors.blueAccent),
                  ),
                  title: Text(coach['name'], style: const TextStyle(fontWeight: FontWeight.bold, color: _textDark)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('⚡ ${coach['experience']}  •  🏀 ${coach['team_name'] ?? 'Aucune équipe'}',
                          style: const TextStyle(color: _textMuted, fontSize: 12)),
                      Text('📞 ${coach['phone']}  •  ✉️ ${coach['email']}',
                          style: const TextStyle(color: _textMuted, fontSize: 12)),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _modifierCoach(coach),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                        onPressed: () => _supprimerCoach(coach['id'], coach['name']),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEquipesTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Équipes', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: _textDark)),
              ElevatedButton.icon(
                onPressed: _ajouterEquipe,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Ajouter'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: equipes.length,
            itemBuilder: (context, index) {
              final equipe = equipes[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: _cardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _borderLight, width: 1),
                ),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFE6F4EA),
                    child: Icon(Icons.shield_outlined, color: Colors.teal),
                  ),
                  title: Text(equipe['name'], style: const TextStyle(fontWeight: FontWeight.bold, color: _textDark)),
                  subtitle: Text('🏛️ ${equipe['club_name']}  •  👥 ${equipe['number_of_players']} Joueurs  •  🏷️ ${equipe['category']}',
                      style: const TextStyle(color: _textMuted, fontSize: 12)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _modifierEquipe(equipe),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                        onPressed: () => _supprimerEquipe(equipe['id'], equipe['name']),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}