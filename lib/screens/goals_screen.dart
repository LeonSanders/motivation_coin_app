import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});

  // Dialog for Adding a goal (remains the same)
  void _showAddGoalDialog(BuildContext context) {
    final appState = Provider.of<AppState>(context, listen: false);
    final nameController = TextEditingController();
    final durationController = TextEditingController();
    final pointsController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Add a New Goal'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Goal Name'),
                  validator: (value) => (value == null || value.isEmpty)
                      ? 'Please enter a name'
                      : null,
                ),
                TextFormField(
                  controller: durationController,
                  decoration:
                      const InputDecoration(labelText: 'Duration (minutes)'),
                  keyboardType: TextInputType.number,
                  validator: (value) =>
                      (value == null || int.tryParse(value) == null)
                          ? 'Enter a valid number'
                          : null,
                ),
                TextFormField(
                  controller: pointsController,
                  decoration: const InputDecoration(labelText: 'Points Value'),
                  keyboardType: TextInputType.number,
                  validator: (value) =>
                      (value == null || int.tryParse(value) == null)
                          ? 'Enter a valid number'
                          : null,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              child: const Text('Add'),
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  appState.addGoal(
                    name: nameController.text,
                    durationMinutes: int.parse(durationController.text),
                    points: int.parse(pointsController.text),
                  );
                  Navigator.of(context).pop();
                }
              },
            ),
          ],
        );
      },
    );
  }

  // NEW: Dialog for Editing a goal
  void _showEditGoalDialog(BuildContext context, Goal goal, int index) {
    final appState = Provider.of<AppState>(context, listen: false);
    final nameController = TextEditingController(text: goal.name);
    final durationController =
        TextEditingController(text: goal.durationMinutes.toString());
    final pointsController =
        TextEditingController(text: goal.points.toString());
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Edit Goal'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Goal Name'),
                  validator: (value) => (value == null || value.isEmpty)
                      ? 'Please enter a name'
                      : null,
                ),
                TextFormField(
                  controller: durationController,
                  decoration:
                      const InputDecoration(labelText: 'Duration (minutes)'),
                  keyboardType: TextInputType.number,
                  validator: (value) =>
                      (value == null || int.tryParse(value) == null)
                          ? 'Enter a valid number'
                          : null,
                ),
                TextFormField(
                  controller: pointsController,
                  decoration: const InputDecoration(labelText: 'Points Value'),
                  keyboardType: TextInputType.number,
                  validator: (value) =>
                      (value == null || int.tryParse(value) == null)
                          ? 'Enter a valid number'
                          : null,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              child: const Text('Save'),
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  appState.editGoal(
                    index: index,
                    name: nameController.text,
                    durationMinutes: int.parse(durationController.text),
                    points: int.parse(pointsController.text),
                  );
                  Navigator.of(context).pop();
                }
              },
            ),
          ],
        );
      },
    );
  }

  // NEW: Dialog to confirm deletion
  void _showDeleteConfirmDialog(BuildContext context, int index) {
    final appState = Provider.of<AppState>(context, listen: false);
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Goal'),
          content: const Text('Are you sure you want to delete this goal?'),
          actions: [
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Delete'),
              onPressed: () {
                appState.deleteGoal(index);
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Goals'),
      ),
      body: Consumer<AppState>(
        builder: (context, appState, child) {
          return ListView.builder(
            itemCount: appState.goals.length,
            itemBuilder: (context, index) {
              final goal = appState.goals[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                child: ListTile(
                  leading: const Icon(Icons.star_border, color: Colors.amber),
                  title: Text(goal.name),
                  subtitle: Text('Chance for ${goal.points} points'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.white70),
                        onPressed: () =>
                            _showEditGoalDialog(context, goal, index),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.redAccent),
                        onPressed: () =>
                            _showDeleteConfirmDialog(context, index),
                      ),
                      ElevatedButton(
                        child: const Text('Achieved!'),
                        onPressed: () {
                          appState.achieveGoal(goal);
                          Navigator.pop(context);
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddGoalDialog(context),
        tooltip: 'Add Goal',
        child: const Icon(Icons.add),
      ),
    );
  }
}
