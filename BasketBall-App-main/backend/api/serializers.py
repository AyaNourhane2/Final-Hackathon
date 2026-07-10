# api/serializers.py
from rest_framework import serializers
from django.contrib.auth import get_user_model
from django.contrib.auth.password_validation import validate_password
from .models import (
    CustomUser, PlayerProfile, CoachProfile, TrainingTest,
    Exercise, WorkoutSession, WorkoutExercise, Achievement
)

User = get_user_model()


class RegisterSerializer(serializers.ModelSerializer):
    password = serializers.CharField(write_only=True, required=True, validators=[validate_password])
    password2 = serializers.CharField(write_only=True, required=True)
    role = serializers.ChoiceField(choices=['player', 'coach'], required=True)
    phone = serializers.CharField(required=False, allow_blank=True, allow_null=True)
    
    class Meta:
        model = User
        fields = ('username', 'email', 'first_name', 'last_name', 'password', 'password2', 'role', 'phone')
        extra_kwargs = {
            'first_name': {'required': True},
            'last_name': {'required': True},
            'email': {'required': True},
        }
    
    def validate(self, attrs):
        if attrs['password'] != attrs['password2']:
            raise serializers.ValidationError({"password": "Password fields didn't match."})
        
        if User.objects.filter(email=attrs['email']).exists():
            raise serializers.ValidationError({"email": "This email is already registered."})
        
        if User.objects.filter(username=attrs['username']).exists():
            raise serializers.ValidationError({"username": "This username is already taken."})
        
        return attrs
    
    def create(self, validated_data):
        validated_data.pop('password2')
        role = validated_data.pop('role')
        phone = validated_data.pop('phone', '')
        user = User.objects.create_user(**validated_data)
        user.role = role
        user.phone = phone
        user.save()
        return user


class CustomUserDetailsSerializer(serializers.ModelSerializer):
    full_name = serializers.SerializerMethodField()
    is_player = serializers.SerializerMethodField()
    is_coach = serializers.SerializerMethodField()
    
    class Meta:
        model = User
        fields = (
            'id', 'username', 'email', 'first_name', 'last_name', 'full_name',
            'role', 'gender', 'weight', 'height', 'experience_level',
            'position', 'jersey_number', 'overall_score', 'streak_days',
            'attendance_rate', 'profile_picture', 'date_joined', 'is_player',
            'is_coach', 'is_active', 'phone'
        )
        read_only_fields = ('date_joined', 'overall_score', 'streak_days', 'attendance_rate')
    
    def get_full_name(self, obj):
        return obj.full_name
    
    def get_is_player(self, obj):
        return obj.is_player
    
    def get_is_coach(self, obj):
        return obj.is_coach


class UserProfileUpdateSerializer(serializers.ModelSerializer):
    class Meta:
        model = User
        fields = (
            'first_name', 'last_name', 'gender', 'weight', 'height',
            'experience_level', 'position', 'jersey_number', 'profile_picture', 'phone'
        )


class PlayerProfileSerializer(serializers.ModelSerializer):
    user = CustomUserDetailsSerializer(read_only=True)
    
    class Meta:
        model = PlayerProfile
        fields = '__all__'


class CoachProfileSerializer(serializers.ModelSerializer):
    user = CustomUserDetailsSerializer(read_only=True)
    
    class Meta:
        model = CoachProfile
        fields = '__all__'


class TrainingTestSerializer(serializers.ModelSerializer):
    player_name = serializers.SerializerMethodField()
    coach_name = serializers.SerializerMethodField()
    status_display = serializers.SerializerMethodField()
    status_color = serializers.SerializerMethodField()
    
    class Meta:
        model = TrainingTest
        fields = '__all__'
        read_only_fields = ('created_at', 'updated_at')
    
    def get_player_name(self, obj):
        return obj.player.full_name
    
    def get_coach_name(self, obj):
        return obj.coach.full_name if obj.coach else None
    
    def get_status_display(self, obj):
        return obj.get_status_display()
    
    def get_status_color(self, obj):
        if obj.status == 'done':
            return '#00BCD4'
        elif obj.status == 'failed':
            return '#FF5252'
        return '#FF5722'


class ExerciseSerializer(serializers.ModelSerializer):
    category_display = serializers.SerializerMethodField()
    difficulty_display = serializers.SerializerMethodField()
    
    class Meta:
        model = Exercise
        fields = '__all__'
    
    def get_category_display(self, obj):
        return obj.get_category_display()
    
    def get_difficulty_display(self, obj):
        return obj.get_difficulty_display()


class WorkoutExerciseSerializer(serializers.ModelSerializer):
    exercise_name = serializers.SerializerMethodField()
    exercise_icon = serializers.SerializerMethodField()
    exercise_category = serializers.SerializerMethodField()
    
    class Meta:
        model = WorkoutExercise
        fields = '__all__'
        read_only_fields = ('completed',)
    
    def get_exercise_name(self, obj):
        return obj.exercise.name
    
    def get_exercise_icon(self, obj):
        return obj.exercise.icon_name
    
    def get_exercise_category(self, obj):
        return obj.exercise.get_category_display()


class WorkoutSessionSerializer(serializers.ModelSerializer):
    exercises = WorkoutExerciseSerializer(many=True, read_only=True)
    player_name = serializers.SerializerMethodField()
    intensity_display = serializers.SerializerMethodField()
    total_exercises = serializers.SerializerMethodField()
    completed_exercises = serializers.SerializerMethodField()
    
    class Meta:
        model = WorkoutSession
        fields = '__all__'
        read_only_fields = ('date', 'player')
    
    def get_player_name(self, obj):
        return obj.player.full_name
    
    def get_intensity_display(self, obj):
        return obj.get_intensity_display()
    
    def get_total_exercises(self, obj):
        return obj.workoutexercise_set.count()
    
    def get_completed_exercises(self, obj):
        return obj.workoutexercise_set.filter(completed=True).count()


class AchievementSerializer(serializers.ModelSerializer):
    class Meta:
        model = Achievement
        fields = '__all__'
        read_only_fields = ('earned_at',)