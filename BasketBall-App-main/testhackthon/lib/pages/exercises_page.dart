import 'package:flutter/material.dart';
import 'home_page.dart';
import 'tests_screen.dart';
import 'progress_screen.dart';
import 'profile_screen.dart';

void main() {
  runApp(const HoopFlowApp());
}

class HoopFlowApp extends StatelessWidget {
  const HoopFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.light().copyWith(
        scaffoldBackgroundColor: const Color(0xFFF8F9FA), // خلفية بيضاء ناصعة ومريحة
        colorScheme: const ColorScheme.light(
          primary: Color(0xFFFF5722),                  // البرتقالي الرياضي الأساسي
          surface: Colors.white,                       // لون الأسطح والكروت ناصع البياض
        ),
      ),
      home: const MainNavigationController(),
    );
  }
}

class MainNavigationController extends StatefulWidget {
  const MainNavigationController({super.key});

  @override
  State<MainNavigationController> createState() => _MainNavigationControllerState();
}

class _MainNavigationControllerState extends State<MainNavigationController> {
  int _selectedNavIndex = 1; // مخلية على 1 لأننا في شاشة التمارين حالياً

  final List<Widget> _screens = [
    const HomePage(),
    const ExerciseLibraryScreen(),
    const TestsScreen(),
    const ProgressScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    const Color bg = Color(0xFFF8F9FA);

    return Scaffold(
      backgroundColor: bg,
      body: _screens[_selectedNavIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: const Color(0xFFFF5722),
          unselectedItemColor: Colors.black38,
          currentIndex: _selectedNavIndex,
          elevation: 0,
          onTap: (index) {
            setState(() {
              _selectedNavIndex = index;
            });
          },
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.fitness_center), label: 'Exercises'),
            BottomNavigationBarItem(icon: Icon(Icons.quiz_outlined), label: 'Tests'),
            BottomNavigationBarItem(icon: Icon(Icons.analytics_outlined), label: 'Progress'),
            BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
          ],
        ),
      ),
    );
  }
}

class TrainingExercise {
  final String name;
  final String localTranslation;
  final String description;
  final String objective;
  final String muscleGroup;
  final String durationOrReps;
  final String difficulty;
  final String category;
  final String coachTips;
  final String commonMistakes;
  final String trackingInfo;
  final IconData icon;

  TrainingExercise({
    required this.name,
    required this.localTranslation,
    required this.description,
    required this.objective,
    required this.muscleGroup,
    required this.durationOrReps,
    required this.difficulty,
    required this.category,
    required this.coachTips,
    required this.commonMistakes,
    required this.trackingInfo,
    required this.icon,
  });
}

class ExerciseLibraryScreen extends StatefulWidget {
  const ExerciseLibraryScreen({super.key});

  @override
  State<ExerciseLibraryScreen> createState() => _ExerciseLibraryScreenState();
}

class _ExerciseLibraryScreenState extends State<ExerciseLibraryScreen> {
  final List<String> categories = [
    'ALL', 'DRIBBLING', 'SHOOTING', 'LAYUPS', 'DEFENSE'
  ];

  String selectedCategory = 'ALL';
  String searchQuery = '';
  bool isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  final List<TrainingExercise> allExercises = [
    TrainingExercise(
      name: 'Stationary Pound Dribbles',
      localTranslation: 'Ball Control Core',
      description: 'Stay low in your athletic stance. Dribble the basketball as hard and fast as possible.',
      objective: 'Improve overall ball control, hand speed, and forearm endurance.',
      muscleGroup: 'Forearms, Shoulders, Core',
      durationOrReps: '30 sec Right / 30 sec Left',
      difficulty: 'Beginner',
      category: 'DRIBBLING',
      coachTips: 'Keep your eyes up and do not look at the ball. Engage your core.',
      commonMistakes: 'Pounding with your palm instead of using finger pads.',
      trackingInfo: 'Completed: Yes | Intensity: High',
      icon: Icons.sports_basketball,
    ),
    TrainingExercise(
      name: 'Crossover Cones',
      localTranslation: 'Direction Change',
      description: 'Set up 5 cones in a straight line. Perform a sharp crossover at every single cone as you push forward.',
      objective: 'Develop quick, reactive change of direction skills to blow past defenders.',
      muscleGroup: 'Quads, Calves, Core',
      durationOrReps: '5 Rounds (Down & Back)',
      difficulty: 'Intermediate',
      category: 'DRIBBLING',
      coachTips: 'Drop your hips and lower your center of gravity right before the crossover.',
      commonMistakes: 'Crossing the ball too high or too wide, leaving it vulnerable.',
      trackingInfo: 'Accuracy: 90% | Time: 2 Mins',
      icon: Icons.waves,
    ),
    TrainingExercise(
      name: 'Form Shooting',
      localTranslation: 'Mechanics & Release',
      description: 'Stand close to the basket. Focus exclusively on proper shooting form and technique using one or two hands.',
      objective: 'Lock in muscle memory and ensure a clean, consistent release point and follow-through.',
      muscleGroup: 'Triceps, Shoulders, Wrist',
      durationOrReps: '20-30 Shots',
      difficulty: 'Beginner',
      category: 'SHOOTING',
      coachTips: 'Keep your eyes locked on the rim and leave your shooting hand up until the ball drops.',
      commonMistakes: 'Using your guide hand to actively push the ball instead of just stabilizing it.',
      trackingInfo: 'Accuracy: 18/25 Made',
      icon: Icons.track_changes,
    ),
    TrainingExercise(
      name: 'Free Throws',
      localTranslation: 'Pressure Shooting',
      description: 'Shoot free throws in a row. Document your final accuracy percentage.',
      objective: 'Build mental focus and routine stability when shooting under physical fatigue.',
      muscleGroup: 'Mental Stamina, Routine Sync',
      durationOrReps: '30 Free Throws',
      difficulty: 'Beginner',
      category: 'SHOOTING',
      coachTips: 'Stick to the exact same pre-shot routine every single time to settle your heart rate.',
      commonMistakes: 'Rushing the shot without taking a deep, calming breath first.',
      trackingInfo: 'Accuracy: 22/30 (73%)',
      icon: Icons.sports_score,
    ),
    TrainingExercise(
      name: 'Mikan Drill',
      localTranslation: 'Rhythm & Touch',
      description: 'Stand directly under the rim. Continuous alternating layups using the backboard for 1 full minute.',
      objective: 'Enhance soft-touch finishing, rhythmic coordination, and rapid tip-backs.',
      muscleGroup: 'Shoulders, Calves, Coordination',
      durationOrReps: 'Continuous for 1 Minute',
      difficulty: 'Intermediate',
      category: 'LAYUPS',
      coachTips: 'Keep the ball high above your chest at all times; do not drop it down to your waist.',
      commonMistakes: 'Bringing the ball down low where it can easily be stripped by defenders.',
      trackingInfo: 'Reps Made: 28 in 1 Min',
      icon: Icons.cached,
    ),
    TrainingExercise(
      name: 'Defensive Slides',
      localTranslation: 'Lateral Quickness',
      description: 'Drop into a low stance and slide rapidly side-to-side without letting your feet cross.',
      objective: 'Build explosive lateral speed to effectively cut off offensive drives.',
      muscleGroup: 'Glutes, Quads, Hip Flexors',
      durationOrReps: '3 Sets x 45 Seconds',
      difficulty: 'Intermediate',
      category: 'DEFENSE',
      coachTips: 'Keep your chest up, wide arm wingspan, and push off your back foot.',
      commonMistakes: 'Crossing your ankles or standing up straight, which ruins recovery time.',
      trackingInfo: 'Total Time: 2:15 Mins',
      icon: Icons.shield,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    const Color bg = Color(0xFFF8F9FA);
    const Color card = Colors.white;
    const Color orange = Color(0xFFFF5722);
    const Color textColor = Color(0xFF1A1A1A);

    List<TrainingExercise> filteredExercises = allExercises.where((e) {
      bool matchesCategory = selectedCategory == 'ALL' || e.category == selectedCategory;
      bool matchesSearch = e.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
          e.localTranslation.toLowerCase().contains(searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: !isSearching
            ? const Row(
          children: [
            Icon(Icons.sports_basketball, color: orange),
            SizedBox(width: 8),
            Text(
              'HOOPFLOW',
              style: TextStyle(
                color: orange,
                fontWeight: FontWeight.bold,
                fontSize: 22,
                letterSpacing: 1.5,
              ),
            ),
          ],
        )
            : TextField(
          controller: _searchController,
          autofocus: true,
          style: const TextStyle(color: textColor),
          decoration: const InputDecoration(
            hintText: 'Search drills...',
            hintStyle: TextStyle(color: Colors.black38),
            border: InputBorder.none,
          ),
          onChanged: (value) {
            setState(() {
              searchQuery = value;
            });
          },
        ),
        actions: [
          IconButton(
            icon: Icon(isSearching ? Icons.close : Icons.search, color: Colors.black54),
            onPressed: () {
              setState(() {
                if (isSearching) {
                  isSearching = false;
                  searchQuery = '';
                  _searchController.clear();
                } else {
                  isSearching = true;
                }
              });
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            const Text(
              'ELITE TRAINING',
              style: TextStyle(color: Colors.black45, fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text(
              "Exercise Library",
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: textColor),
            ),
            const SizedBox(height: 16),

            SizedBox(
              height: 42,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final cat = categories[index];
                  bool isSelected = selectedCategory == cat;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedCategory = cat;
                      });
                    },
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: isSelected ? orange : Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: isSelected ? Colors.transparent : Colors.black12),
                        boxShadow: isSelected ? null : [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.02),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          )
                        ],
                      ),
                      child: Center(
                        child: Text(
                          cat,
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 25),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$selectedCategory DRILLS',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 1.1, color: Colors.black54),
                ),
                Text(
                  '${filteredExercises.length} FOUND',
                  style: const TextStyle(color: orange, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 15),

            filteredExercises.isEmpty
                ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 60.0),
              child: Center(child: Text('No drills match your selection.', style: TextStyle(color: Colors.black38))),
            )
                : ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filteredExercises.length,
              itemBuilder: (context, index) {
                final exercise = filteredExercises[index];
                final bool isBeginner = exercise.difficulty == 'Beginner';

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: card,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: orange.withValues(alpha: 0.05)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      )
                    ],
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => _showExerciseDetailsSheet(context, exercise),
                    child: Padding(
                      padding: const EdgeInsets.all(14.0),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: orange.withValues(alpha: 0.1),
                            radius: 24,
                            child: Icon(exercise.icon, color: orange, size: 22),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  exercise.name,
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  exercise.localTranslation,
                                  style: const TextStyle(fontSize: 12, color: Colors.black45),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: isBeginner ? Colors.teal.withValues(alpha: 0.08) : Colors.orange.withValues(alpha: 0.08),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        exercise.difficulty.toUpperCase(),
                                        style: TextStyle(
                                          fontSize: 9,
                                          fontWeight: FontWeight.bold,
                                          color: isBeginner ? Colors.teal.shade700 : Colors.orange.shade800,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    const Icon(Icons.bolt, size: 14, color: Colors.black38),
                                    const SizedBox(width: 2),
                                    Text(exercise.durationOrReps, style: const TextStyle(color: Colors.black45, fontSize: 11, fontWeight: FontWeight.w500)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.arrow_forward_ios, size: 12, color: Colors.black26),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  void _showExerciseDetailsSheet(BuildContext context, TrainingExercise exercise) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        bool isPlayingVideo = false;
        return StatefulBuilder(
            builder: (BuildContext context, StateSetter setModalState) {
              return DraggableScrollableSheet(
                initialChildSize: 0.85,
                maxChildSize: 0.95,
                minChildSize: 0.6,
                expand: false,
                builder: (context, scrollController) {
                  return SingleChildScrollView(
                    controller: scrollController,
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            width: 40,
                            height: 5,
                            decoration: BoxDecoration(color: Colors.black12, borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                        const SizedBox(height: 20),

                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(exercise.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A))),
                            const SizedBox(height: 4),
                            Text(exercise.category, style: const TextStyle(fontSize: 11, color: Color(0xFFFF5722), fontWeight: FontWeight.bold, letterSpacing: 1.1)),
                          ],
                        ),
                        const Divider(color: Colors.black12, height: 24),

                        GestureDetector(
                          onTap: () {
                            setModalState(() {
                              isPlayingVideo = !isPlayingVideo;
                            });
                          },
                          child: Container(
                            width: double.infinity,
                            height: 180,
                            decoration: BoxDecoration(
                                color: const Color(0xFFF8F9FA),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Colors.black12)
                            ),
                            child: Center(
                              child: !isPlayingVideo
                                  ? const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.play_circle_filled, size: 58, color: Color(0xFFFF5722)),
                                  SizedBox(height: 8),
                                  Text('Tap to stream demonstration', style: TextStyle(color: Colors.black54, fontSize: 12, fontWeight: FontWeight.w500)),
                                ],
                              )
                                  : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFF5722))),
                                  const SizedBox(height: 14),
                                  Text('Streaming Interactive Drill Guide...', style: TextStyle(color: Colors.teal.shade700, fontSize: 13, fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 4),
                                  const Text('Tap again to pause', style: TextStyle(color: Colors.black38, fontSize: 11)),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        _buildDetailSection('📝 Description', exercise.description),
                        _buildDetailSection('🎯 Objective', exercise.objective),

                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _buildStatBox(Icons.fitness_center, 'TARGET MUSCLES', exercise.muscleGroup)),
                            const SizedBox(width: 12),
                            Expanded(child: _buildStatBox(Icons.timer_outlined, 'LOAD / VOLUME', exercise.durationOrReps)),
                          ],
                        ),
                        const SizedBox(height: 18),

                        _buildDetailSection('⚠️ Common Pitfalls', exercise.commonMistakes),
                        _buildDetailSection('💡 Coach Takeaways', exercise.coachTips),
                      ],
                    ),
                  );
                },
              );
            }
        );
      },
    );
  }

  Widget _buildStatBox(IconData icon, String label, String value) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFFFF5722), size: 16),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black45, fontSize: 9, letterSpacing: 1.0)),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(color: Color(0xFF1A1A1A), fontSize: 13, fontWeight: FontWeight.w600, height: 1.3)),
        ],
      ),
    );
  }

  Widget _buildDetailSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black45, fontSize: 10, letterSpacing: 1.0)),
          const SizedBox(height: 6),
          Text(content, style: const TextStyle(color: Color(0xFF1A1A1A), fontSize: 14, height: 1.3)),
        ],
      ),
    );
  }
}