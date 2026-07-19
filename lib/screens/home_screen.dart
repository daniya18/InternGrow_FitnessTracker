import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../database/database_helper.dart';
import 'add_activity_screen.dart';
import 'history_screen.dart';
import 'hydration_screen.dart';
import 'statistics_screen.dart';
import '../widgets/dashboard_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int currentIndex = 0;

  Future<void> _openAddWorkout() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AddActivityScreen(),
      ),
    );

    if (result == true && mounted) {
      setState(() {});
    }
  }

  Widget _page() {
    switch (currentIndex) {
      case 0:
        return const DashboardPage();

      case 1:
        return const HistoryScreen();

      case 2:
        return const HydrationScreen();

      case 3:
        return const StatisticsScreen();

      default:
        return const DashboardPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: const Text("Fitness Tracker"),
      ),

      body: _page(),

      floatingActionButtonLocation:
          FloatingActionButtonLocation.endFloat,

      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddWorkout,
        icon: const Icon(Icons.add),
        label: const Text("Workout"),
      ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (i) {
          setState(() {
            currentIndex = i;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home),
            label: "Home",
          ),
          NavigationDestination(
            icon: Icon(Icons.history),
            label: "History",
          ),
          NavigationDestination(
            icon: Icon(Icons.water_drop),
            label: "Water",
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart),
            label: "Stats",
          ),
        ],
      ),
    );
  }
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {

  int workouts = 0;
  int calories = 0;
  int minutes = 0;
  int water = 0;

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {

    final db = DatabaseHelper.instance;

    final prefs =
        await SharedPreferences.getInstance();

    workouts = await db.getWorkoutCount();

    calories = await db.getTotalCalories();

    minutes = await db.getTotalDuration();

    water = prefs.getInt("water") ?? 0;

    if (!mounted) return;

    setState(() {
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {

    if (loading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return RefreshIndicator(
      onRefresh: loadData,

      child: ListView(

        padding: const EdgeInsets.fromLTRB(
          20,
          20,
          20,
          120,
        ),

        children: [
                    /// Welcome Banner
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xff22c55e),
                  Color(0xff16a34a),
                ],
              ),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.fitness_center,
                  color: Colors.white,
                  size: 60,
                ),
                SizedBox(height: 16),
                Text(
                  "Stay Healthy",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 30,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  "Track workouts • Burn calories • Stay hydrated",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),

          const Text(
            "Today's Summary",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 18),

          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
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

          const SizedBox(height: 30),

          const Text(
            "Quick Tips",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 16),

          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.orange.shade100,
                child: const Icon(
                  Icons.tips_and_updates,
                  color: Colors.orange,
                ),
              ),
              title: const Text("Hydrate Regularly"),
              subtitle: const Text(
                "Drink at least 8 glasses of water every day.",
              ),
            ),
          ),

          const SizedBox(height: 12),

          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.green.shade100,
                child: const Icon(
                  Icons.directions_run,
                  color: Colors.green,
                ),
              ),
              title: const Text("Stay Active"),
              subtitle: const Text(
                "30 minutes of exercise every day keeps you fit.",
              ),
            ),
          ),

          const SizedBox(height: 12),

          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.red.shade100,
                child: const Icon(
                  Icons.favorite,
                  color: Colors.red,
                ),
              ),
              title: const Text("Consistency Wins"),
              subtitle: const Text(
                "Small improvements every day lead to amazing results.",
              ),
            ),
          ),

          const SizedBox(height: 20),
                  ],
      ),
    );
  }
}