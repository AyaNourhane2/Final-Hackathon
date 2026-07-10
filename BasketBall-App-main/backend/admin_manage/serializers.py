# admin_manage/serializers.py
from rest_framework import serializers
from .models import Club, Team, Coach

class ClubSerializer(serializers.ModelSerializer):
    class Meta:
        model = Club
        fields = ['id', 'name', 'logo', 'city', 'is_active', 'created_at']

class TeamSerializer(serializers.ModelSerializer):
    club_name = serializers.CharField(source='club.name', read_only=True)
    
    class Meta:
        model = Team
        fields = ['id', 'name', 'club', 'club_name', 'category', 'number_of_players', 'is_active', 'created_at']

class CoachSerializer(serializers.ModelSerializer):
    team_name = serializers.CharField(source='team.name', read_only=True)
    
    class Meta:
        model = Coach
        fields = ['id', 'name', 'email', 'phone', 'experience', 'team', 'team_name', 'is_active', 'created_at']