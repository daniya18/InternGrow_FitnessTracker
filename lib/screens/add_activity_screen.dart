import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/activity.dart';
import '../utils/constants.dart';

class AddActivityScreen extends StatefulWidget {
  const AddActivityScreen({super.key});

  @override
  State<AddActivityScreen> createState() => _AddActivityScreenState();
}

class _AddActivityScreenState extends State<AddActivityScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController titleController = TextEditingController();
  final TextEditingController durationController = TextEditingController();
  final TextEditingController caloriesController = TextEditingController();

  String selectedType = AppConstants.workoutTypes.first;

  bool isSaving = false;

  Future<void> saveActivity() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      isSaving = true;
    });

    final activity = Activity(
      title: titleController.text.trim(),
      type: selectedType,
      duration: int.parse(durationController.text),
      calories: int.parse(caloriesController.text),
      date: DateTime.now(),
    );

    await DatabaseHelper.instance.insertActivity(activity);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Workout Saved Successfully"),
      ),
    );

    Navigator.pop(context);
  }

  @override
  void dispose() {
    titleController.dispose();
    durationController.dispose();
    caloriesController.dispose();
    super.dispose();
  }

  InputDecoration decoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Workout"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: titleController,
                decoration: decoration(
                  "Workout Name",
                  Icons.fitness_center,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Enter workout name";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              DropdownButtonFormField<String>(
                value: selectedType,
                decoration: decoration(
                  "Workout Type",
                  Icons.category,
                ),
                items: AppConstants.workoutTypes
                    .map(
                      (type) => DropdownMenuItem(
                        value: type,
                        child: Text(type),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    selectedType = value!;
                  });
                },
              ),

              const SizedBox(height: 20),

              TextFormField(
                controller: durationController,
                keyboardType: TextInputType.number,
                decoration: decoration(
                  "Duration (minutes)",
                  Icons.timer,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Enter duration";
                  }

                  if (int.tryParse(value) == null) {
                    return "Enter valid number";
                  }

                  return null;
                },
              ),

              const SizedBox(height: 20),

              TextFormField(
                controller: caloriesController,
                keyboardType: TextInputType.number,
                decoration: decoration(
                  "Calories Burned",
                  Icons.local_fire_department,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Enter calories";
                  }

                  if (int.tryParse(value) == null) {
                    return "Enter valid number";
                  }

                  return null;
                },
              ),

              const SizedBox(height: 35),

              SizedBox(
                height: 55,
                child: ElevatedButton(
                  onPressed: isSaving ? null : saveActivity,
                  child: isSaving
                      ? const CircularProgressIndicator()
                      : const Text("Save Workout"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}