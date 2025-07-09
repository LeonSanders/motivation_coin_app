import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Goal {
  String name;
  int durationMinutes;
  int points;

  Goal({
    required this.name,
    required this.durationMinutes,
    required this.points,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'durationMinutes': durationMinutes,
      'points': points,
    };
  }

  factory Goal.fromJson(Map<String, dynamic> json) {
    return Goal(
      name: json['name'] ?? '',
      durationMinutes: json['durationMinutes'] ?? 0,
      points: json['points'] ?? 0,
    );
  }
}

class Reward {
  final String name;
  final int pointsRequired;

  Reward({
    required this.name,
    required this.pointsRequired,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'pointsRequired': pointsRequired,
    };
  }

  factory Reward.fromJson(Map<String, dynamic> json) {
    return Reward(
      name: json['name'] ?? '',
      pointsRequired: json['pointsRequired'] ?? 0,
    );
  }
}

class AppState extends ChangeNotifier {
  static const String _keyTotalScore = 'total_score';
  static const String _keyGoals = 'goals';
  static const String _keyRewards = 'rewards';
  // **NEW**: Key for onboarding
  static const String keyHasSeenOnboarding = 'has_seen_onboarding';

  int _totalScore = 0;
  int get totalScore => _totalScore;

  int _pointsFromLastAttempt = 0;
  int get pointsFromLastAttempt => _pointsFromLastAttempt;

  String? _lastFlipResult;
  String? get lastFlipResult => _lastFlipResult;

  List<Goal> goals = [];
  List<Reward> rewards = [];

  bool _coinIsFlipping = false;
  bool get coinIsFlipping => _coinIsFlipping;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  AppState() {
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _totalScore = prefs.getInt(_keyTotalScore) ?? 0;
      final goalsJson = prefs.getString(_keyGoals);
      if (goalsJson != null) {
        final List<dynamic> goalsList = json.decode(goalsJson);
        goals = goalsList.map((json) => Goal.fromJson(json)).toList();
      } else {
        goals = [
          Goal(name: 'Do Sports for 10min', durationMinutes: 10, points: 4),
          Goal(name: 'Read a Book for 15min', durationMinutes: 15, points: 5),
          Goal(name: 'Tidy Up for 5min', durationMinutes: 5, points: 2),
        ];
        await _saveGoals();
      }
      final rewardsJson = prefs.getString(_keyRewards);
      if (rewardsJson != null) {
        final List<dynamic> rewardsList = json.decode(rewardsJson);
        rewards = rewardsList.map((json) => Reward.fromJson(json)).toList();
      } else {
        rewards = [
          Reward(name: 'Watch one episode of a series', pointsRequired: 20),
          Reward(name: 'Eat a piece of chocolate', pointsRequired: 10),
        ];
        await _saveRewards();
      }
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      print('Error loading data: $e');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _saveScore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_keyTotalScore, _totalScore);
    } catch (e) {
      print('Error saving score: $e');
    }
  }

  Future<void> _saveGoals() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final goalsJson =
          json.encode(goals.map((goal) => goal.toJson()).toList());
      await prefs.setString(_keyGoals, goalsJson);
    } catch (e) {
      print('Error saving goals: $e');
    }
  }

  Future<void> _saveRewards() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rewardsJson =
          json.encode(rewards.map((reward) => reward.toJson()).toList());
      await prefs.setString(_keyRewards, rewardsJson);
    } catch (e) {
      print('Error saving rewards: $e');
    }
  }

  void achieveGoal(Goal goal) {
    if (_coinIsFlipping) return;
    _pointsFromLastAttempt = goal.points;
    _coinIsFlipping = true;
    _lastFlipResult = null;
    notifyListeners();
    Timer(const Duration(milliseconds: 1200), () {
      if (Random().nextBool()) {
        _totalScore += goal.points;
        _lastFlipResult = "You won! +${goal.points} points!";
        _saveScore();
      } else {
        _lastFlipResult = "No luck! Try again next time.";
      }
      _coinIsFlipping = false;
      notifyListeners();
    });
  }

  void addGoal({
    required String name,
    required int durationMinutes,
    required int points,
  }) {
    final newGoal = Goal(
      name: name,
      durationMinutes: durationMinutes,
      points: points,
    );
    goals.add(newGoal);
    _saveGoals();
    notifyListeners();
  }

  void editGoal({
    required int index,
    required String name,
    required int durationMinutes,
    required int points,
  }) {
    if (index < 0 || index >= goals.length) return;
    goals[index] = Goal(
      name: name,
      durationMinutes: durationMinutes,
      points: points,
    );
    _saveGoals();
    notifyListeners();
  }

  void deleteGoal(int index) {
    if (index < 0 || index >= goals.length) return;
    goals.removeAt(index);
    _saveGoals();
    notifyListeners();
  }

  void addReward({required String name, required int pointsRequired}) {
    final newReward = Reward(name: name, pointsRequired: pointsRequired);
    rewards.add(newReward);
    rewards.sort((a, b) => a.pointsRequired.compareTo(b.pointsRequired));
    _saveRewards();
    notifyListeners();
  }

  void editReward({
    required int index,
    required String name,
    required int pointsRequired,
  }) {
    if (index < 0 || index >= rewards.length) return;
    rewards[index] = Reward(name: name, pointsRequired: pointsRequired);
    rewards.sort((a, b) => a.pointsRequired.compareTo(b.pointsRequired));
    _saveRewards();
    notifyListeners();
  }

  void deleteReward(int index) {
    if (index < 0 || index >= rewards.length) return;
    rewards.removeAt(index);
    _saveRewards();
    notifyListeners();
  }

  // **NEW**: Logic for claiming a reward
  Future<void> claimReward(Reward reward) async {
    if (_totalScore >= reward.pointsRequired) {
      _totalScore -= reward.pointsRequired;
      rewards.remove(reward);

      await _saveScore();
      await _saveRewards();
      notifyListeners();
    }
  }

  Future<void> clearAllData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      _totalScore = 0;
      goals.clear();
      rewards.clear();
      notifyListeners();
    } catch (e) {
      print('Error clearing data: $e');
    }
  }

  String exportData() {
    return json.encode({
      'totalScore': _totalScore,
      'goals': goals.map((goal) => goal.toJson()).toList(),
      'rewards': rewards.map((reward) => reward.toJson()).toList(),
      'exportDate': DateTime.now().toIso8601String(),
    });
  }

  Future<void> importData(String jsonString) async {
    try {
      final data = json.decode(jsonString);
      _totalScore = data['totalScore'] ?? 0;
      if (data['goals'] != null) {
        goals =
            (data['goals'] as List).map((json) => Goal.fromJson(json)).toList();
      }
      if (data['rewards'] != null) {
        rewards = (data['rewards'] as List)
            .map((json) => Reward.fromJson(json))
            .toList();
      }
      await _saveScore();
      await _saveGoals();
      await _saveRewards();
      notifyListeners();
    } catch (e) {
      print('Error importing data: $e');
      throw Exception('Failed to import data. Please check the format.');
    }
  }
}
