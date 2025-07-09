import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';

class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key});

  // Dialog for Adding a reward (remains the same)
  void _showAddRewardDialog(BuildContext context) {
    final appState = Provider.of<AppState>(context, listen: false);
    final nameController = TextEditingController();
    final pointsController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Add a New Reward'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Reward Name'),
                  validator: (value) => (value == null || value.isEmpty)
                      ? 'Please enter a name'
                      : null,
                ),
                TextFormField(
                  controller: pointsController,
                  decoration:
                      const InputDecoration(labelText: 'Points Required'),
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
                  appState.addReward(
                    name: nameController.text,
                    pointsRequired: int.parse(pointsController.text),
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

  // NEW: Dialog for Editing a reward
  void _showEditRewardDialog(BuildContext context, Reward reward, int index) {
    final appState = Provider.of<AppState>(context, listen: false);
    final nameController = TextEditingController(text: reward.name);
    final pointsController =
        TextEditingController(text: reward.pointsRequired.toString());
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Edit Reward'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Reward Name'),
                  validator: (value) => (value == null || value.isEmpty)
                      ? 'Please enter a name'
                      : null,
                ),
                TextFormField(
                  controller: pointsController,
                  decoration:
                      const InputDecoration(labelText: 'Points Required'),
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
                  appState.editReward(
                    index: index,
                    name: nameController.text,
                    pointsRequired: int.parse(pointsController.text),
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
          title: const Text('Delete Reward'),
          content: const Text('Are you sure you want to delete this reward?'),
          actions: [
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Delete'),
              onPressed: () {
                appState.deleteReward(index);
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
        title: const Text('Manage Rewards'),
      ),
      body: Consumer<AppState>(
        builder: (context, appState, child) {
          if (appState.rewards.isEmpty) {
            return const Center(
              child: Text(
                'No rewards yet. Add one!',
                style: TextStyle(fontSize: 18, color: Colors.white70),
              ),
            );
          }
          return ListView.builder(
            itemCount: appState.rewards.length,
            itemBuilder: (context, index) {
              final Reward reward = appState.rewards[index];
              final bool isUnlocked =
                  appState.totalScore >= reward.pointsRequired;

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                color: isUnlocked
                    ? Colors.teal.withOpacity(0.5)
                    : Colors.grey.withOpacity(0.3),
                child: ListTile(
                  leading: Icon(
                    isUnlocked
                        ? Icons.lock_open_rounded
                        : Icons.lock_outline_rounded,
                    color: isUnlocked ? Colors.amber : Colors.white54,
                  ),
                  title: Text(reward.name),
                  subtitle: Text(
                    'Requires ${reward.pointsRequired} points',
                    style: TextStyle(
                      color: isUnlocked ? Colors.white : Colors.white70,
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.white70),
                        onPressed: () =>
                            _showEditRewardDialog(context, reward, index),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.redAccent),
                        onPressed: () =>
                            _showDeleteConfirmDialog(context, index),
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
        onPressed: () => _showAddRewardDialog(context),
        tooltip: 'Add Reward',
        child: const Icon(Icons.add),
      ),
    );
  }
}
