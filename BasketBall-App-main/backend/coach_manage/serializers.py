# coach_manage/serializers.py
from rest_framework import serializers
from .models import Player, Exercise, Test, Attendance

class PlayerSerializer(serializers.ModelSerializer):
    class Meta:
        model = Player
        fields = ['id', 'name', 'email', 'weight', 'height', 'role', 'is_present', 'is_active', 'created_at']

class ExerciseSerializer(serializers.ModelSerializer):
    class Meta:
        model = Exercise
        fields = ['id', 'name', 'category', 'description', 'duration', 'difficulty', 'icon_name', 'color', 'is_active', 'created_at']

class TestSerializer(serializers.ModelSerializer):
    player_name = serializers.CharField(source='player.name', read_only=True)
    
    class Meta:
        model = Test
        fields = ['id', 'name', 'description', 'test_type', 'duration', 'player', 'player_name', 'status', 'deadline', 'result', 'is_active', 'created_at']

class AttendanceSerializer(serializers.ModelSerializer):
    player_name = serializers.CharField(source='player.name', read_only=True)
    exercise_name = serializers.CharField(source='exercise.name', read_only=True)
    
    class Meta:
        model = Attendance
        fields = ['id', 'player', 'player_name', 'exercise', 'exercise_name', 'is_present', 'date']