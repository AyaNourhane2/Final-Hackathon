// lib/services/coach_service.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class CoachService {
  static const String baseUrl = 'http://10.0.2.2:8000/api/coach';

  // ============================================================
  // PLAYERS (CRUD COMPLET)
  // ============================================================

  Future<List<Map<String, dynamic>>> getPlayers() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/players/'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((e) => e as Map<String, dynamic>).toList();
      }
      throw Exception('Erreur chargement joueurs: ${response.statusCode}');
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  Future<Map<String, dynamic>> createPlayer(Map<String, dynamic> playerData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/players/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(playerData),
      );

      if (response.statusCode == 201) {
        return json.decode(response.body);
      }
      throw Exception('Erreur création joueur: ${response.statusCode}');
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  Future<void> updatePlayer(int id, Map<String, dynamic> playerData) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/players/$id/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(playerData),
      );

      if (response.statusCode != 200) {
        throw Exception('Erreur modification joueur: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  Future<void> deletePlayer(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/players/$id/soft_delete/'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode != 200) {
        throw Exception('Erreur suppression joueur: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  // ============================================================
  // TESTS (CRUD COMPLET)
  // ============================================================

  Future<List<Map<String, dynamic>>> getTests() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/tests/'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((e) => e as Map<String, dynamic>).toList();
      }
      throw Exception('Erreur chargement tests: ${response.statusCode}');
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  Future<Map<String, dynamic>> createTest(Map<String, dynamic> testData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/tests/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(testData),
      );

      if (response.statusCode == 201) {
        return json.decode(response.body);
      }
      throw Exception('Erreur création test: ${response.statusCode}');
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  Future<void> updateTestStatus(int id, String status, {String? result}) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/tests/$id/update_status/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'status': status,
          'result': result,
        }),
      );

      if (response.statusCode != 200) {
        throw Exception('Erreur mise à jour test: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  Future<void> deleteTest(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/tests/$id/soft_delete/'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode != 200) {
        throw Exception('Erreur suppression test: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  // ============================================================
  // EXERCISES (CRUD COMPLET)
  // ============================================================

  Future<List<Map<String, dynamic>>> getExercises() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/exercises/'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((e) => e as Map<String, dynamic>).toList();
      }
      throw Exception('Erreur chargement exercices: ${response.statusCode}');
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  Future<Map<String, dynamic>> createExercise(Map<String, dynamic> exerciseData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/exercises/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(exerciseData),
      );

      if (response.statusCode == 201) {
        return json.decode(response.body);
      }
      throw Exception('Erreur création exercice: ${response.statusCode}');
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  Future<void> updateExercise(int id, Map<String, dynamic> exerciseData) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/exercises/$id/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(exerciseData),
      );

      if (response.statusCode != 200) {
        throw Exception('Erreur modification exercice: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  Future<void> deleteExercise(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/exercises/$id/soft_delete/'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode != 200) {
        throw Exception('Erreur suppression exercice: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  // ============================================================
  // ATTENDANCE
  // ============================================================

  Future<Map<String, dynamic>> bulkUpdateAttendance(int exerciseId, List<Map<String, dynamic>> attendance) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/attendance/bulk_update/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'exercise_id': exerciseId,
          'attendance': attendance,
        }),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      throw Exception('Erreur mise à jour présence: ${response.statusCode}');
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  // ============================================================
  // DASHBOARD
  // ============================================================

  Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/dashboard/stats/'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      throw Exception('Erreur chargement statistiques: ${response.statusCode}');
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }
}