import 'package:flutter/material.dart';
import '/services/auth_service.dart'; // Ajout pour la déconnexion
import 'login_page.dart'; // Ajout pour la redirection

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthService _authService = AuthService(); // Ajout du service d'auth

  // تم تغيير الوضع إلى Light Mode بناءً على طلب الحكام
  final bool _isDarkMode = false;

  // الألوان الثابتة المتناسقة مع الـ Light Mode الفخم
  static const Color kPrimaryColor = Color(0xFFFF5722); // البرتقالي الرياضي
  static const Color kAccentColor = Color(0xFFC5923C);  // ذهبي أغمق قليلاً ليناسب الخلفية البيضاء
  static const Color kBgLight = Color(0xFFF8F9FA);       // خلفية بيضاء ناصعة ومريحة للعين
  static const Color kCardLight = Colors.white;          // لون الكروت ناصع البياض

  void _showMenuDetails(BuildContext context, String title) {
    showModalBottomSheet(
      context: context,
      backgroundColor: kCardLight,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => _ProfileModalBottomSheet(
        title: title,
        isDarkMode: _isDarkMode,
        primaryColor: kPrimaryColor,
      ),
    );
  }

  // ============================================================
  // FONCTION DE DÉCONNEXION
  // ============================================================
  Future<void> _logout() async {
    try {
      // Appeler la méthode de déconnexion du service d'authentification
      await _authService.logout();

      // Rediriger vers la page de connexion
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
      );
    } catch (e) {
      print('Logout Error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error during logout: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // ============================================================
  // DIALOGUE DE DÉCONNEXION
  // ============================================================
  void _showSignOutDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) => AlertDialog(
        backgroundColor: kCardLight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          'Sign Out',
          style: TextStyle(
            color: Color(0xFF1A1A1A),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        content: const Text(
          'Are you sure you want to sign out from your account?',
          style: TextStyle(
            color: Colors.black54,
            fontSize: 14,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Fermer le dialogue
              _logout(); // Exécuter la déconnexion
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            child: const Text(
              'Sign Out',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
        actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textColor = const Color(0xFF1A1A1A); // رمادي داكن فخم بدلاً من الأسود الحاد
    final subTextColor = Colors.black45;

    return Scaffold(
      backgroundColor: kBgLight,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 40),

              // --- Hero Avatar Section ---
              _buildHeroAvatar(cardColor: kCardLight),
              const SizedBox(height: 16),
              Text(
                'Sami Boudiaf',
                style: TextStyle(
                  color: textColor,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'POINT GUARD · ELITE TEAM',
                style: TextStyle(
                  color: kAccentColor,
                  fontSize: 11,
                  letterSpacing: 2.0,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 32),

              // --- Gamification Progress Bar ---
              _buildGamificationProgress(textColor: textColor),
              const SizedBox(height: 32),

              // --- Performance Quick Stats ---
              _buildStatsCard(textColor: textColor, subTextColor: subTextColor),
              const SizedBox(height: 32),

              // --- Options Menu ---
              _buildActionMenu(context, textColor: textColor, subTextColor: subTextColor),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroAvatar({required Color cardColor}) {
    return Center(
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [kPrimaryColor, kAccentColor],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: CircleAvatar(
              radius: 46,
              backgroundColor: cardColor,
              child: const Text(
                'SB',
                style: TextStyle(
                  color: kPrimaryColor,
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1,
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(5),
            decoration: const BoxDecoration(
              color: Colors.teal,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check,
              size: 14,
              color: Colors.white,
            ),
          )
        ],
      ),
    );
  }

  Widget _buildGamificationProgress({required Color textColor}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kCardLight,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'LEVEL 12 PRO',
                style: TextStyle(
                  color: textColor.withOpacity(0.8),
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Text(
                '780 / 1000 XP',
                style: TextStyle(
                  color: kAccentColor,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: 0.78,
              backgroundColor: Colors.black.withOpacity(0.05),
              valueColor: const AlwaysStoppedAnimation<Color>(kPrimaryColor),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCard({required Color textColor, required Color subTextColor}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: kCardLight,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildStatItem('78', 'GLOBAL', Icons.analytics_outlined, textColor, subTextColor),
          Container(width: 1, height: 40, color: Colors.black.withOpacity(0.06)),
          _buildStatItem('86%', 'ATTENDANCE', Icons.calendar_today_outlined, textColor, subTextColor),
          Container(width: 1, height: 40, color: Colors.black.withOpacity(0.06)),
          _buildStatItem('3', 'BADGES', Icons.emoji_events_outlined, textColor, subTextColor),
        ],
      ),
    );
  }

  Widget _buildStatItem(
      String value,
      String label,
      IconData icon,
      Color textColor,
      Color subTextColor,
      ) {
    return Column(
      children: [
        Icon(icon, color: kAccentColor, size: 20),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            color: textColor,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: subTextColor,
            fontSize: 9,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  Widget _buildActionMenu(
      BuildContext context, {
        required Color textColor,
        required Color subTextColor,
      }) {
    return Column(
      children: [
        _MenuTile(
          icon: Icons.person_outline,
          title: 'Personal Information',
          textColor: textColor,
          subTextColor: subTextColor,
          iconColor: kPrimaryColor,
          onTap: () => _showMenuDetails(context, 'Personal Information'),
        ),
        const SizedBox(height: 12),
        _MenuTile(
          icon: Icons.history_toggle_off,
          title: 'Test History Log',
          textColor: textColor,
          subTextColor: subTextColor,
          iconColor: kPrimaryColor,
          onTap: () => _showMenuDetails(context, 'Test History Log'),
        ),
        const SizedBox(height: 12),
        _MenuTile(
          icon: Icons.logout_rounded,
          title: 'Sign Out',
          textColor: textColor,
          subTextColor: subTextColor,
          iconColor: Colors.redAccent,
          isCritical: true,
          onTap: () => _showSignOutDialog(context),
        ),
      ],
    );
  }
}

// --- الكود المنفصل الخاص بـ الـ Bottom Sheet ---
class _ProfileModalBottomSheet extends StatelessWidget {
  final String title;
  final bool isDarkMode;
  final Color primaryColor;

  const _ProfileModalBottomSheet({
    required this.title,
    required this.isDarkMode,
    required this.primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 24.0,
        right: 24.0,
        top: 24.0,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24.0,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.black12,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF1A1A1A),
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.close,
                  color: Colors.black38,
                  size: 20,
                ),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const Divider(color: Colors.black12),
          const SizedBox(height: 8),
          _buildModalContent(),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildModalContent() {
    if (title == 'Personal Information') {
      return Column(
        children: [
          _buildInfoRow('Full Name', 'Sami Boudiaf'),
          _buildInfoRow('Position', 'Meneur (Point Guard)'),
          _buildInfoRow('Jersey Number', '#7'),
          _buildInfoRow('Date of Birth', '14/03/2004'),
        ],
      );
    } else if (title == 'Test History Log') {
      return Column(
        children: [
          _buildInfoRow('Free Throw Test', '22/25 (DONE)', isStatus: true),
          _buildInfoRow('20m Sprint Speed', '3.21s (DONE)', isStatus: true),
          _buildInfoRow('Vertical Jump', '65 cm (DONE)', isStatus: true),
        ],
      );
    }
    return const SizedBox();
  }

  Widget _buildInfoRow(
      String label,
      String value, {
        bool isStatus = false,
      }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.black45,
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: isStatus && value.contains('DONE')
                  ? Colors.teal.shade700
                  : const Color(0xFF1A1A1A),
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// --- الـ Custom Tile المخصصة للقائمة لمنع التكرار وجعلها Premium ---
class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color textColor;
  final Color subTextColor;
  final Color iconColor;
  final VoidCallback onTap;
  final bool isCritical;

  const _MenuTile({
    required this.icon,
    required this.title,
    required this.textColor,
    required this.subTextColor,
    required this.iconColor,
    required this.onTap,
    this.isCritical = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 12,
            offset: const Offset(0, 3),
          )
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.08),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: iconColor,
            size: 20,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isCritical ? Colors.redAccent : textColor.withOpacity(0.9),
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          size: 12,
          color: subTextColor,
        ),
        onTap: onTap,
      ),
    );
  }
}