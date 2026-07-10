import 'package:flutter/material.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  // الألوان الثابتة المتناسقة تماماً مع الـ Light Mode الفخم
  static const Color bg = Color(0xFFF8F9FA);       // خلفية بيضاء ناصعة ومريحة
  static const Color card = Colors.white;          // لون الكروت ناصع البياض
  static const Color orange = Color(0xFFFF5722);   // البرتقالي الرياضي
  static const Color gold = Color(0xFFC5923C);     // ذهبي أغمق قليلاً ليناسب الخلفية البيضاء
  static const Color textColor = Color(0xFF1A1A1A); // رمادي داكن فخم بدلاً من الأسود الحاد

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'HOOPFLOW PROGRESS',
          style: TextStyle(color: orange, fontWeight: FontWeight.bold, letterSpacing: 1.5),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Overall Score Card (Ring + AI Insight) ---
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: card,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  )
                ],
                border: Border.all(color: orange.withValues(alpha: 0.1)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 96,
                        height: 96,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            const SizedBox(
                              width: 96,
                              height: 96,
                              child: CircularProgressIndicator(
                                value: 0.78,
                                strokeWidth: 7,
                                backgroundColor: Color(0xFFF0F0F0),
                                valueColor: AlwaysStoppedAnimation<Color>(gold),
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text(
                                  '78',
                                  style: TextStyle(color: gold, fontSize: 30, fontWeight: FontWeight.w900, height: 1.0),
                                ),
                                Text(
                                  '/ 100',
                                  style: TextStyle(color: textColor.withValues(alpha: 0.4), fontSize: 10, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'OVERALL SCORE',
                        style: TextStyle(color: textColor.withValues(alpha: 0.5), fontSize: 10, letterSpacing: 1.2, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.teal.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.trending_up, color: Colors.teal.shade700, size: 11),
                            const SizedBox(width: 2),
                            Text('+6 THIS MONTH', style: TextStyle(color: Colors.teal.shade700, fontSize: 9, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Divider(color: Colors.black.withValues(alpha: 0.05), height: 1),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.teal.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(Icons.auto_awesome, color: Colors.teal.shade700, size: 14),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'AI INSIGHT',
                              style: TextStyle(color: Colors.teal.shade700, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 0.6),
                            ),
                            const SizedBox(height: 3),
                            const Text(
                              'Focus on free throws; your performance decreased by 4% under fatigue.',
                              style: TextStyle(color: Colors.black87, fontSize: 12, height: 1.35),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),

            // --- Last 6 Weeks Chart ---
            _buildSectionHeader(Icons.show_chart, 'LAST 6 WEEKS'),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.fromLTRB(14, 18, 14, 10),
              decoration: BoxDecoration(
                color: card,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 12,
                    offset: const Offset(0, 3),
                  )
                ],
              ),
              child: Column(
                children: [
                  SizedBox(
                    height: 110,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        _buildBar(0.35, isDim: true, value: '52'),
                        _buildBar(0.48, isDim: true, value: '61'),
                        _buildBar(0.55, isDim: false, value: '66'),
                        _buildBar(0.60, isDim: true, value: '69'),
                        _buildBar(0.72, isDim: false, value: '74'),
                        _buildBar(0.88, isDim: false, value: '78'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Expanded(child: Center(child: Text('W1', style: TextStyle(color: textColor.withValues(alpha: 0.4), fontSize: 10, fontWeight: FontWeight.w600)))),
                      Expanded(child: Center(child: Text('W2', style: TextStyle(color: textColor.withValues(alpha: 0.4), fontSize: 10, fontWeight: FontWeight.w600)))),
                      Expanded(child: Center(child: Text('W3', style: TextStyle(color: textColor.withValues(alpha: 0.4), fontSize: 10, fontWeight: FontWeight.w600)))),
                      Expanded(child: Center(child: Text('W4', style: TextStyle(color: textColor.withValues(alpha: 0.4), fontSize: 10, fontWeight: FontWeight.w600)))),
                      Expanded(child: Center(child: Text('W5', style: TextStyle(color: textColor.withValues(alpha: 0.4), fontSize: 10, fontWeight: FontWeight.w600)))),
                      Expanded(child: Center(child: Text('W6', style: TextStyle(color: textColor.withValues(alpha: 0.4), fontSize: 10, fontWeight: FontWeight.w600)))),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // --- Club Leaderboard ---
            _buildSectionHeader(Icons.emoji_events_outlined, 'CLUB LEADERBOARD'),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: card,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 12,
                    offset: const Offset(0, 3),
                  )
                ],
              ),
              child: Column(
                children: [
                  _buildLeaderboardRow('1', 'Yacine Brahimi', '88 PTS', isMe: false, crown: '👑', rankColor: gold),
                  Divider(color: Colors.black.withValues(alpha: 0.05), height: 1, indent: 16, endIndent: 16),
                  _buildLeaderboardRow('2', 'Sami Boudiaf (You)', '78 PTS', isMe: true, crown: '⭐', rankColor: orange),
                  Divider(color: Colors.black.withValues(alpha: 0.05), height: 1, indent: 16, endIndent: 16),
                  _buildLeaderboardRow('3', 'Anis Mahious', '75 PTS', isMe: false, crown: '', rankColor: Colors.black38),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // --- Unlocked Badges ---
            _buildSectionHeader(Icons.military_tech_outlined, 'UNLOCKED BADGES'),
            const SizedBox(height: 14),
            Row(
              children: [
                _buildBadge(Icons.local_fire_department, 'Streak', isLocked: false),
                const SizedBox(width: 12),
                _buildBadge(Icons.track_changes, 'Sharp Aim', isLocked: false),
                const SizedBox(width: 12),
                _buildBadge(Icons.bolt, 'Explosive', isLocked: false),
                const SizedBox(width: 12),
                _buildBadge(Icons.lock_outline, 'Locked', isLocked: true),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: textColor.withValues(alpha: 0.4), size: 14),
        const SizedBox(width: 6),
        Text(
          title,
          style: TextStyle(color: textColor.withValues(alpha: 0.5), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.0),
        ),
      ],
    );
  }

  Widget _buildBar(double heightFactor, {required bool isDim, required String value}) {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            value,
            style: TextStyle(
              color: isDim ? textColor.withValues(alpha: 0.3) : orange,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: FractionallySizedBox(
              heightFactor: heightFactor,
              alignment: Alignment.bottomCenter,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(
                  gradient: isDim
                      ? null
                      : const LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [orange, gold],
                  ),
                  color: isDim ? Colors.black.withValues(alpha: 0.05) : null,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(IconData icon, String label, {required bool isLocked}) {
    return Expanded(
      child: Opacity(
        opacity: isLocked ? 0.4 : 1.0,
        child: Column(
          children: [
            Container(
              width: double.infinity,
              height: 52,
              decoration: BoxDecoration(
                color: isLocked ? const Color(0xFFEFEFEF) : const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: isLocked ? Colors.black12 : const Color(0xFFC8E6C9)),
              ),
              child: Center(
                child: Icon(icon, color: isLocked ? Colors.black38 : const Color(0xFF2E7D32), size: 22),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(color: textColor.withValues(alpha: 0.6), fontSize: 9, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeaderboardRow(String rank, String name, String score, {required bool isMe, required String crown, required Color rankColor}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isMe ? orange.withValues(alpha: 0.06) : Colors.transparent,
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: rankColor.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Text(rank, style: TextStyle(color: rankColor, fontWeight: FontWeight.w800, fontSize: 12)),
          ),
          const SizedBox(width: 12),
          CircleAvatar(
            radius: 15,
            backgroundColor: isMe ? orange.withValues(alpha: 0.15) : Colors.black.withValues(alpha: 0.05),
            child: Text(
              name.substring(0, 1),
              style: TextStyle(color: isMe ? orange : textColor.withValues(alpha: 0.6), fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              name,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isMe ? orange : textColor,
                fontWeight: isMe ? FontWeight.bold : FontWeight.normal,
                fontSize: 13,
              ),
            ),
          ),
          if (crown.isNotEmpty) ...[
            Text(crown, style: const TextStyle(fontSize: 13)),
            const SizedBox(width: 6),
          ],
          Text(score, style: const TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 13)),
        ],
      ),
    );
  }
}