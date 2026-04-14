import 'package:flutter/material.dart';
import 'package:dear_me/services/diary_service.dart';
import 'package:dear_me/models/diary_model.dart';
import 'package:fl_chart/fl_chart.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  static const pink = Color(0xFFC0445A);

  @override
  Widget build(BuildContext context) {
    final diaryService = DiaryService();

    return Scaffold(
      backgroundColor: const Color(0xFFFDE8ED),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: const Text(
          'Mood Analytics',
          style: TextStyle(color: pink, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: StreamBuilder<List<DiaryEntry>>(
        stream: diaryService.getEntries(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: pink));
          }

          final entries = snapshot.data ?? [];

          if (entries.isEmpty) {
            return const Center(
              child: Text(
                'No entries yet!\nStart journaling to see your mood analytics.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 15),
              ),
            );
          }

          // Count moods
          int positive = entries.where((e) => e.mood == 'Positive').length;
          int neutral = entries.where((e) => e.mood == 'Neutral').length;
          int negative = entries.where((e) => e.mood == 'Negative').length;
          int total = entries.length;

          // Find most frequent mood
          String mostFrequent = 'Positive';
          if (neutral >= positive && neutral >= negative) {
            mostFrequent = 'Neutral';
          }
          if (negative >= positive && negative >= neutral) {
            mostFrequent = 'Negative';
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Summary stats row
                Row(
                  children: [
                    _StatCard(
                      label: 'Total entries',
                      value: '$total',
                      color: pink,
                    ),
                    const SizedBox(width: 10),
                    _StatCard(
                      label: 'Most frequent',
                      value: mostFrequent,
                      color: const Color(0xFF5CBA8A),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Mood breakdown card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Mood breakdown',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          color: pink,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _MoodBar(
                        label: 'Positive',
                        count: positive,
                        total: total,
                        color: const Color(0xFF5CBA8A),
                      ),
                      const SizedBox(height: 10),
                      _MoodBar(
                        label: 'Neutral',
                        count: neutral,
                        total: total,
                        color: const Color(0xFFF5A623),
                      ),
                      const SizedBox(height: 10),
                      _MoodBar(
                        label: 'Negative',
                        count: negative,
                        total: total,
                        color: const Color(0xFFE05555),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Pie Chart
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Mood Distribution',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          color: pink,
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 250,
                        child: PieChart(
                          PieChartData(
                            sections: [
                              PieChartSectionData(
                                color: const Color(0xFF5CBA8A),
                                value: positive.toDouble(),
                                title: positive > 0
                                    ? '$positive\nPositive'
                                    : '',
                                radius: 50,
                                titleStyle: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              PieChartSectionData(
                                color: const Color(0xFFF5A623),
                                value: neutral.toDouble(),
                                title: neutral > 0 ? '$neutral\nNeutral' : '',
                                radius: 50,
                                titleStyle: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              PieChartSectionData(
                                color: const Color(0xFFE05555),
                                value: negative.toDouble(),
                                title: negative > 0
                                    ? '$negative\nNegative'
                                    : '',
                                radius: 50,
                                titleStyle: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildLegend(),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Entry Summary
                _EntrySummaryCard(
                  total: total,
                  positive: positive,
                  neutral: neutral,
                  negative: negative,
                  mostFrequent: mostFrequent,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildLegendItem('Positive', const Color(0xFF5CBA8A)),
        _buildLegendItem('Neutral', const Color(0xFFF5A623)),
        _buildLegendItem('Negative', const Color(0xFFE05555)),
      ],
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EntrySummaryCard extends StatelessWidget {
  final int total, positive, neutral, negative;
  final String mostFrequent;

  const _EntrySummaryCard({
    required this.total,
    required this.positive,
    required this.neutral,
    required this.negative,
    required this.mostFrequent,
  });

  static const pink = Color(0xFFC0445A);

  String get _insightText {
    if (total == 0) return 'Start journaling to see insights!';
    final pct = (positive / total * 100).round();
    if (mostFrequent == 'Positive') {
      return 'Great going! $pct% of your entries are positive 🌟';
    } else if (mostFrequent == 'Negative') {
      final npct = (negative / total * 100).round();
      return 'Rough patch? $npct% of entries feel negative. You\'ve got this 💪';
    } else {
      return 'You\'ve been mostly balanced lately. Keep reflecting! 🌿';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          const Text(
            'Entry Summary',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 15,
              color: pink,
            ),
          ),
          const SizedBox(height: 16),

          // 3 mood tiles in a row
          Row(
            children: [
              _MoodTile(
                emoji: '😊',
                label: 'Positive',
                count: positive,
                total: total,
                color: const Color(0xFF5CBA8A),
                bg: const Color(0xFFEEF8F3),
              ),
              const SizedBox(width: 10),
              _MoodTile(
                emoji: '😐',
                label: 'Neutral',
                count: neutral,
                total: total,
                color: const Color(0xFFF5A623),
                bg: const Color(0xFFFFF8ED),
              ),
              const SizedBox(width: 10),
              _MoodTile(
                emoji: '😔',
                label: 'Negative',
                count: negative,
                total: total,
                color: const Color(0xFFE05555),
                bg: const Color(0xFFFEF0F0),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Insight banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFFDE8ED),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Text('💡', style: TextStyle(fontSize: 18)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _insightText,
                    style: const TextStyle(
                      fontSize: 13,
                      color: pink,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MoodTile extends StatelessWidget {
  final String emoji, label;
  final int count, total;
  final Color color, bg;

  const _MoodTile({
    required this.emoji,
    required this.label,
    required this.count,
    required this.total,
    required this.color,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    final pct = total == 0 ? 0 : (count / total * 100).round();
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.25), width: 1),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 26)),
            const SizedBox(height: 6),
            Text(
              '$count',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '$pct%',
              style: TextStyle(
                fontSize: 11,
                color: color.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MoodBar extends StatelessWidget {
  final String label;
  final int count;
  final int total;
  final Color color;
  const _MoodBar({
    required this.label,
    required this.count,
    required this.total,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final percent = total == 0 ? 0.0 : count / total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
            Text(
              '$count entries',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: percent,
            minHeight: 10,
            backgroundColor: Colors.grey.shade100,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
