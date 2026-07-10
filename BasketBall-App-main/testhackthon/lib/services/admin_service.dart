// lib/services/admin_service.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AdminService {
  static const String baseUrl = 'http://10.0.2.2:8000/api/admin';

  // ============================================================
  // 1. GESTION DES CLUBS (SANS TOKEN)
  // ============================================================

  // GET - Lister tous les clubs
  Future<List<Map<String, dynamic>>> getClubs() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/clubs/'),
        headers: {'Content-Type': 'application/json'},
      );

      debugPrint('📡 Get clubs status: ${response.statusCode}');
      debugPrint('📡 Get clubs response: ${response.body}');

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((e) => e as Map<String, dynamic>).toList();
      }
      throw Exception('Erreur chargement clubs: ${response.statusCode}');
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  // POST - AJOUTER un club
  Future<Map<String, dynamic>> createClub(Map<String, dynamic> clubData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/clubs/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(clubData),
      );

      debugPrint('📡 Create club status: ${response.statusCode}');
      debugPrint('📡 Create club response: ${response.body}');

      if (response.statusCode == 201) {
        return json.decode(response.body);
      }
      throw Exception('Erreur création club: ${response.statusCode}');
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  // PUT - MODIFIER un club
  Future<void> updateClub(int id, Map<String, dynamic> clubData) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/clubs/$id/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(clubData),
      );

      if (response.statusCode != 200) {
        throw Exception('Erreur modification club: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  // DELETE - SUPPRIMER un club (soft delete)
  Future<void> deleteClub(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/clubs/$id/soft_delete/'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode != 200) {
        throw Exception('Erreur suppression club: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  // ============================================================
  // 2. GESTION DES ÉQUIPES (SANS TOKEN)
  // ============================================================

  // GET - Lister toutes les équipes
  Future<List<Map<String, dynamic>>> getTeams() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/teams/'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((e) => e as Map<String, dynamic>).toList();
      }
      throw Exception('Erreur chargement équipes: ${response.statusCode}');
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  // POST - AJOUTER une équipe
  Future<Map<String, dynamic>> createTeam(Map<String, dynamic> teamData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/teams/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(teamData),
      );

      if (response.statusCode == 201) {
        return json.decode(response.body);
      }
      throw Exception('Erreur création équipe: ${response.statusCode}');
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  // PUT - MODIFIER une équipe
  Future<void> updateTeam(int id, Map<String, dynamic> teamData) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/teams/$id/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(teamData),
      );

      if (response.statusCode != 200) {
        throw Exception('Erreur modification équipe: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  // DELETE - SUPPRIMER une équipe (soft delete)
  Future<void> deleteTeam(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/teams/$id/soft_delete/'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode != 200) {
        throw Exception('Erreur suppression équipe: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  // ============================================================
  // 3. GESTION DES COACHS (SANS TOKEN)
  // ============================================================

  // GET - Lister tous les coachs
  Future<List<Map<String, dynamic>>> getCoaches() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/coaches/'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((e) => e as Map<String, dynamic>).toList();
      }
      throw Exception('Erreur chargement coachs: ${response.statusCode}');
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  // POST - AJOUTER un coach
  Future<Map<String, dynamic>> createCoach(Map<String, dynamic> coachData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/coaches/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(coachData),
      );

      if (response.statusCode == 201) {
        return json.decode(response.body);
      }
      throw Exception('Erreur création coach: ${response.statusCode}');
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  // PUT - MODIFIER un coach
  Future<void> updateCoach(int id, Map<String, dynamic> coachData) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/coaches/$id/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(coachData),
      );

      if (response.statusCode != 200) {
        throw Exception('Erreur modification coach: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  // DELETE - SUPPRIMER un coach (soft delete)
  Future<void> deleteCoach(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/coaches/$id/soft_delete/'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode != 200) {
        throw Exception('Erreur suppression coach: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  // ============================================================
  // 4. DASHBOARD STATS (SANS TOKEN)
  // ============================================================

  Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/dashboard/stats/'),
        headers: {'Content-Type': 'application/json'},
      );

      debugPrint('📡 Dashboard stats status: ${response.statusCode}');
      debugPrint('📡 Dashboard stats response: ${response.body}');

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      throw Exception('Erreur chargement statistiques: ${response.statusCode}');
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }
}