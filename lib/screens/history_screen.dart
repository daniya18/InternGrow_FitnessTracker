import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../database/database_helper.dart';
import '../models/activity.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late Future<List<Activity>> activitiesFuture;

  @override
  void initState() {
    super.initState();
    _loadActivities();
  }

  void _loadActivities() {
    activitiesFuture = DatabaseHelper.instance.getActivities();
  }

  Future<void> _refresh() async {
    setState(() {
      _loadActivities();
    });
  }

  Future<void> _deleteActivity(int id) async {
    await DatabaseHelper.instance.deleteActivity(id);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Workout deleted"),
      ),
    );

    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Activity>>(
      future: activitiesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              children: const [
                SizedBox(height: 180),
                Icon(
                  Icons.fitness_center,
                  size: 80,
                  color: Colors.grey,
                ),
                SizedBox(height: 20),
                Center(
                  child: Text(
                    "No workouts yet",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(height: 10),
                Center(
                  child: Text(
                    "Tap + to add your first workout",
                  ),
                ),
              ],
            ),
          );
        }

        final activities = snapshot.data!;

        return RefreshIndicator(
          onRefresh: _refresh,
          child: ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: activities.length,
            itemBuilder: (context, index) {
              final activity = activities[index];

              return Dismissible(
                key: ValueKey(activity.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  color: Colors.red,
                  child: const Icon(
                    Icons.delete,
                    color: Colors.white,
                  ),
                ),
                onDismissed: (_) {
                  if (activity.id != null) {
                    _deleteActivity(activity.id!);
                  }
                },
                child: Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.fitness_center),
                    ),
                    title: Text(
                      activity.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text("Type: ${activity.type}"),
                        Text("Duration: ${activity.duration} min"),
                        Text("Calories: ${activity.calories} kcal"),
                        Text(
                          DateFormat(
                            "dd MMM yyyy • hh:mm a",
                          ).format(activity.date),
                        ),
                      ],
                    ),
                    isThreeLine: true,
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}