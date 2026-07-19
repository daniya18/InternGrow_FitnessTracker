import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../database/database_helper.dart';
import '../widgets/dashboard_card.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  int workouts = 0;
  int calories = 0;
  int minutes = 0;
  int water = 0;

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadStats();
  }

  Future<void> loadStats() async {
    final db = DatabaseHelper.instance;
    final prefs = await SharedPreferences.getInstance();

    workouts = await db.getWorkoutCount();
    calories = await db.getTotalCalories();
    minutes = await db.getTotalDuration();
    water = prefs.getInt("water") ?? 0;

    if (!mounted) return;

    setState(() {
      loading = false;
    });
  }

  List<PieChartSectionData> get sections => [
        PieChartSectionData(
          value: workouts == 0 ? 1 : workouts.toDouble(),
          title: "",
          radius: 65,
          color: Colors.green,
        ),
        PieChartSectionData(
          value: calories == 0 ? 1 : calories.toDouble(),
          title: "",
          radius: 65,
          color: Colors.orange,
        ),
        PieChartSectionData(
          value: minutes == 0 ? 1 : minutes.toDouble(),
          title: "",
          radius: 65,
          color: Colors.blue,
        ),
        PieChartSectionData(
          value: water == 0 ? 1 : water.toDouble(),
          title: "",
          radius: 65,
          color: Colors.cyan,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return RefreshIndicator(
      onRefresh: loadStats,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            "Statistics",
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 25),

          SizedBox(
            height: 260,
            child: PieChart(
              PieChartData(
                sections: sections,
                centerSpaceRadius: 55,
                sectionsSpace: 4,
              ),
            ),
          ),

          const SizedBox(height: 20),

          const Wrap(
            spacing: 20,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: [
              _Legend(
                color: Colors.green,
                text: "Workout",
              ),
              _Legend(
                color: Colors.orange,
                text: "Calories",
              ),
              _Legend(
                color: Colors.blue,
                text: "Minutes",
              ),
              _Legend(
                color: Colors.cyan,
                text: "Water",
              ),
            ],
          ),

          const SizedBox(height: 25),

          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.95,
            children: [
              DashboardCard(
                icon: Icons.fitness_center,
                title: "Workouts",
                value: "$workouts",
                color: Colors.green,
              ),
              DashboardCard(
                icon: Icons.local_fire_department,
                title: "Calories",
                value: "$calories",
                color: Colors.orange,
              ),
              DashboardCard(
                icon: Icons.timer,
                title: "Minutes",
                value: "$minutes",
                color: Colors.blue,
              ),
              DashboardCard(
                icon: Icons.water_drop,
                title: "Water",
                value: "$water / 8",
                color: Colors.cyan,
              ),
            ],
          ),

          const SizedBox(height: 25),

          Card(
            child: ListTile(
              leading: const Icon(Icons.emoji_events),
              title: const Text("Daily Goal"),
              subtitle: Text(
                workouts >= 1
                    ? "Great! You completed today's workout."
                    : "Complete at least one workout today.",
              ),
            ),
          ),
        ],
      ),
    );
  }
}
class _Legend extends StatelessWidget {
  final Color color;
  final String text;

  const _Legend({
    required this.color,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}