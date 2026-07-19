import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HydrationScreen extends StatefulWidget {
  const HydrationScreen({super.key});

  @override
  State<HydrationScreen> createState() => _HydrationScreenState();
}

class _HydrationScreenState extends State<HydrationScreen> {
  static const int dailyGoal = 8;

  int glasses = 0;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadWater();
  }

  Future<void> loadWater() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      glasses = prefs.getInt("water") ?? 0;
      loading = false;
    });
  }

  Future<void> saveWater() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt("water", glasses);
  }

  void addGlass() {
    if (glasses >= dailyGoal) return;

    setState(() {
      glasses++;
    });

    saveWater();
  }

  void removeGlass() {
    if (glasses == 0) return;

    setState(() {
      glasses--;
    });

    saveWater();
  }

  void resetWater() {
    setState(() {
      glasses = 0;
    });

    saveWater();
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    final progress = glasses / dailyGoal;

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),

            const Icon(
              Icons.water_drop,
              color: Colors.blue,
              size: 90,
            ),

            const SizedBox(height: 15),

            const Text(
              "Daily Hydration",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 30),

            CircularProgressIndicator(
              value: progress,
              strokeWidth: 12,
            ),

            const SizedBox(height: 20),

            Text(
              "$glasses / $dailyGoal Glasses",
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 40),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: removeGlass,
                  icon: const Icon(Icons.remove),
                  label: const Text("Remove"),
                ),
                ElevatedButton.icon(
                  onPressed: addGlass,
                  icon: const Icon(Icons.add),
                  label: const Text("Add"),
                ),
              ],
            ),

            const SizedBox(height: 25),

            ElevatedButton(
              onPressed: resetWater,
              child: const Text("Reset Today"),
            ),
          ],
        ),
      ),
    );
  }
}