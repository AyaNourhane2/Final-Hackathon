import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'exercises_page.dart';
import 'CoachHomePage.dart';

class RegistrationFlowPage extends StatefulWidget {
  final String firstName;
  final String lastName;
  final String email;
  final String password;
  final String role;

  const RegistrationFlowPage({
    super.key,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.password,
    required this.role,
  });

  @override
  State<RegistrationFlowPage> createState() => _RegistrationFlowPageState();
}

class _RegistrationFlowPageState extends State<RegistrationFlowPage> {
  final PageController _pageController = PageController();
  int _currentStep = 0;

  // Le rôle est déjà défini par widget.role - on ne le demande plus
  String _selectedGender = 'Male';
  double _weight = 70.0;
  double _height = 175.0;
  String _selectedExperience = 'Intermediate';

  // 4 étapes au lieu de 5 (suppression du choix du rôle)
  final int _totalSteps = 4;

  // Constantes de couleurs
  static const Color themeColor = Color(0xFFF25C22);
  static const Color lightBackground = Color(0xFFF5F5F5);
  static const Color textColor = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF757575);

  @override
  void initState() {
    super.initState();
    print('Role from registration: ${widget.role}');
  }

  void _handleNext() {
    if (_currentStep < _totalSteps - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Registration complete!', style: GoogleFonts.poppins()),
          backgroundColor: Colors.green.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );

      // Redirection basée sur le rôle déjà défini
      if (widget.role == 'coach') {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const CoachHomePage()),
              (route) => false,
        );
      } else {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const MainNavigationController()),
              (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: textColor, size: 20),
          onPressed: () {
            if (_currentStep > 0) {
              _pageController.previousPage(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              );
            } else {
              Navigator.pop(context);
            }
          },
        ),
        title: ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: (_currentStep + 1) / _totalSteps,
            backgroundColor: Colors.grey.shade300,
            valueColor: const AlwaysStoppedAnimation<Color>(themeColor),
            minHeight: 6,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (index) {
                  setState(() => _currentStep = index);
                },
                children: [
                  // Étape 1: Genre
                  _buildGenderStep(),
                  // Étape 2: Poids
                  _buildWeightStep(),
                  // Étape 3: Taille
                  _buildHeightStep(),
                  // Étape 4: Expérience
                  _buildExperienceStep(),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(32.0),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _handleNext,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: themeColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                    elevation: 0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _currentStep == _totalSteps - 1 ? 'Done' : 'Continue',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        _currentStep == _totalSteps - 1
                            ? Icons.check
                            : Icons.arrow_forward_rounded,
                        size: 18,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // ÉTAPE 1: GENRE
  // ============================================================
  Widget _buildGenderStep() {
    return _buildStepWrapper(
      title: 'What is your gender?',
      subtitle: 'To help tailor your profile metrics.',
      child: Row(
        children: [
          Expanded(
            child: _buildSelectableGridCard(
              title: 'Male',
              icon: Icons.male,
              isSelected: _selectedGender == 'Male',
              onTap: () => setState(() => _selectedGender = 'Male'),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _buildSelectableGridCard(
              title: 'Female',
              icon: Icons.female,
              isSelected: _selectedGender == 'Female',
              onTap: () => setState(() => _selectedGender = 'Female'),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ÉTAPE 2: POIDS
  // ============================================================
  Widget _buildWeightStep() {
    return _buildStepWrapper(
      title: 'How much do you weigh?',
      subtitle: 'This helps estimate active calorie burn accurately.',
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                _weight.toStringAsFixed(1),
                style: GoogleFonts.poppins(
                  fontSize: 64,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'kg',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  color: themeColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Slider(
            value: _weight,
            min: 40.0,
            max: 150.0,
            divisions: 1100,
            activeColor: themeColor,
            inactiveColor: Colors.grey.shade300,
            onChanged: (val) => setState(() => _weight = val),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ÉTAPE 3: TAILLE
  // ============================================================
  Widget _buildHeightStep() {
    return _buildStepWrapper(
      title: 'What is your height?',
      subtitle: 'Used to benchmark physical jumping and tracking parameters.',
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                _height.round().toString(),
                style: GoogleFonts.poppins(
                  fontSize: 64,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'cm',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  color: themeColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Slider(
            value: _height,
            min: 120.0,
            max: 220.0,
            divisions: 100,
            activeColor: themeColor,
            inactiveColor: Colors.grey.shade300,
            onChanged: (val) => setState(() => _height = val),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ÉTAPE 4: EXPÉRIENCE
  // ============================================================
  Widget _buildExperienceStep() {
    return _buildStepWrapper(
      title: 'How much training experience\ndo you have?',
      subtitle: 'Let us customize difficulty milestones.',
      child: Column(
        children: [
          _buildSelectableCard(
            title: 'Beginner',
            subtitle: '0 - 1 year of consistent practice',
            icon: Icons.star_border,
            isSelected: _selectedExperience == 'Beginner',
            onTap: () => setState(() => _selectedExperience = 'Beginner'),
          ),
          const SizedBox(height: 12),
          _buildSelectableCard(
            title: 'Intermediate',
            subtitle: '1 - 3 years of competitive play',
            icon: Icons.star_half,
            isSelected: _selectedExperience == 'Intermediate',
            onTap: () => setState(() => _selectedExperience = 'Intermediate'),
          ),
          const SizedBox(height: 12),
          _buildSelectableCard(
            title: 'Advanced',
            subtitle: '3+ years of elite varsity experience',
            icon: Icons.star,
            isSelected: _selectedExperience == 'Advanced',
            onTap: () => setState(() => _selectedExperience = 'Advanced'),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // WIDGETS REUTILISABLES
  // ============================================================
  Widget _buildSelectableCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    const selectedColor = Color(0xFFF25C22);
    const cardBg = Color(0xFFF0F2F5);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? selectedColor.withOpacity(0.1) : cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? selectedColor : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? selectedColor : textColor,
              size: 28,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: isSelected ? selectedColor : Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectableGridCard({
    required String title,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    const selectedColor = Color(0xFFF25C22);
    const cardBg = Color(0xFFF0F2F5);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 36),
        decoration: BoxDecoration(
          color: isSelected ? selectedColor.withOpacity(0.1) : cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? selectedColor : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? selectedColor : textColor,
              size: 48,
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepWrapper({
    required String title,
    required String subtitle,
    required Widget child,
  }) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: textColor,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: textSecondary,
            ),
          ),
          const SizedBox(height: 48),
          child,
        ],
      ),
    );
  }
}