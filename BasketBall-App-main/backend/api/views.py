# api/views.py
from rest_framework import viewsets, status, generics
from rest_framework.decorators import action
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated, AllowAny
from django.contrib.auth import get_user_model
from django.db.models import Avg, Q
from .models import (
    CustomUser, PlayerProfile, CoachProfile, TrainingTest,
    Exercise, WorkoutSession, WorkoutExercise, Achievement
)
from .serializers import (
    CustomUserDetailsSerializer, RegisterSerializer, UserProfileUpdateSerializer,
    PlayerProfileSerializer, CoachProfileSerializer, TrainingTestSerializer,
    ExerciseSerializer, WorkoutSessionSerializer, WorkoutExerciseSerializer,
    AchievementSerializer
)
from .permissions import IsPlayer, IsCoach

User = get_user_model()


# ============================================================
# AUTHENTICATION VIEWS
# ============================================================
class RegisterView(generics.CreateAPIView):
    queryset = User.objects.all()
    permission_classes = (AllowAny,)
    serializer_class = RegisterSerializer
    
    def create(self, request, *args, **kwargs):
        serializer = self.get_serializer(data=request.data)
        if serializer.is_valid():
            user = serializer.save()
            user_data = {
                'id': user.id,
                'email': user.email,
                'username': user.username,
                'first_name': user.first_name,
                'last_name': user.last_name,
                'role': user.role,
                'phone': user.phone or '',
            }
            return Response({
                'success': True,
                'message': 'User created successfully',
                'user': user_data,
            }, status=status.HTTP_201_CREATED)
        return Response({
            'success': False,
            'errors': serializer.errors
        }, status=status.HTTP_400_BAD_REQUEST)


# ============================================================
# USER PROFILE VIEWS
# ============================================================
class UserProfileView(generics.RetrieveUpdateAPIView):
    serializer_class = CustomUserDetailsSerializer
    permission_classes = (IsAuthenticated,)
    
    def get_object(self):
        return self.request.user


class UserProfileUpdateView(generics.UpdateAPIView):
    serializer_class = UserProfileUpdateSerializer
    permission_classes = (IsAuthenticated,)
    
    def get_object(self):
        return self.request.user


class PlayerProfileView(generics.RetrieveUpdateAPIView):
    serializer_class = PlayerProfileSerializer
    permission_classes = (IsAuthenticated, IsPlayer)
    
    def get_object(self):
        return self.request.user.player_profile


class CoachProfileView(generics.RetrieveUpdateAPIView):
    serializer_class = CoachProfileSerializer
    permission_classes = (IsAuthenticated, IsCoach)
    
    def get_object(self):
        return self.request.user.coach_profile


# ============================================================
# CURRENT USER VIEW (NOUVEAU)
# ============================================================
class CurrentUserView(generics.RetrieveAPIView):
    """Récupère les données de l'utilisateur connecté"""
    permission_classes = (IsAuthenticated,)
    serializer_class = CustomUserDetailsSerializer
    
    def get_object(self):
        return self.request.user


# ============================================================
# TRAINING TEST VIEWS
# ============================================================
class TrainingTestViewSet(viewsets.ModelViewSet):
    serializer_class = TrainingTestSerializer
    permission_classes = (IsAuthenticated,)
    
    def get_queryset(self):
        user = self.request.user
        if user.is_coach:
            return TrainingTest.objects.filter(coach=user)
        return TrainingTest.objects.filter(player=user)
    
    def perform_create(self, serializer):
        serializer.save(
            player=self.request.user,
            coach=self.request.user if self.request.user.is_coach else None
        )
    
    @action(detail=True, methods=['post'])
    def submit_result(self, request, pk=None):
        test = self.get_object()
        result = request.data.get('result')
        if not result:
            return Response(
                {'error': 'Result is required'},
                status=status.HTTP_400_BAD_REQUEST
            )
        test.result = result
        test.status = 'done'
        test.save()
        return Response(TrainingTestSerializer(test).data)


# ============================================================
# EXERCISE VIEWS
# ============================================================
class ExerciseViewSet(viewsets.ReadOnlyModelViewSet):
    queryset = Exercise.objects.all()
    serializer_class = ExerciseSerializer
    permission_classes = (AllowAny,)
    
    def get_queryset(self):
        queryset = super().get_queryset()
        category = self.request.query_params.get('category')
        difficulty = self.request.query_params.get('difficulty')
        search = self.request.query_params.get('search')
        
        if category and category != 'ALL':
            queryset = queryset.filter(category=category.lower())
        if difficulty:
            queryset = queryset.filter(difficulty=difficulty.lower())
        if search:
            queryset = queryset.filter(
                Q(name__icontains=search) |
                Q(local_translation__icontains=search)
            )
        return queryset


# ============================================================
# WORKOUT VIEWS
# ============================================================
class WorkoutSessionViewSet(viewsets.ModelViewSet):
    serializer_class = WorkoutSessionSerializer
    permission_classes = (IsAuthenticated, IsPlayer)
    
    def get_queryset(self):
        return WorkoutSession.objects.filter(player=self.request.user)
    
    def perform_create(self, serializer):
        serializer.save(player=self.request.user)


# ============================================================
# DASHBOARD VIEWS
# ============================================================
class DashboardView(generics.GenericAPIView):
    permission_classes = (IsAuthenticated,)
    
    def get(self, request):
        user = request.user
        total_workouts = WorkoutSession.objects.filter(player=user).count()
        total_exercises = WorkoutExercise.objects.filter(
            workout__player=user, completed=True
        ).count()
        
        next_test = TrainingTest.objects.filter(
            player=user, status='todo'
        ).order_by('deadline').first()
        
        recent_achievements = Achievement.objects.filter(
            player=user
        ).order_by('-earned_at')[:5]
        
        if user.is_player:
            avg_rating = WorkoutSession.objects.filter(
                player=user
            ).aggregate(avg=Avg('duration_minutes'))['avg'] or 0.0
            overall_score = user.overall_score
            streak_days = user.streak_days
            attendance_rate = user.attendance_rate
        else:
            avg_rating = 0.0
            overall_score = 0
            streak_days = 0
            attendance_rate = 0.0
        
        data = {
            'overall_score': overall_score,
            'streak_days': streak_days,
            'attendance_rate': attendance_rate,
            'average_rating': round(avg_rating, 1),
            'total_workouts': total_workouts,
            'total_exercises': total_exercises,
            'next_test': TrainingTestSerializer(next_test).data if next_test else None,
            'recent_achievements': AchievementSerializer(recent_achievements, many=True).data
        }
        return Response(data)


class LeaderboardView(generics.ListAPIView):
    permission_classes = (IsAuthenticated,)
    serializer_class = CustomUserDetailsSerializer
    
    def get_queryset(self):
        return User.objects.filter(
            role='player', is_active=True
        ).order_by('-overall_score')[:10]


class BadgeView(generics.ListCreateAPIView):
    serializer_class = AchievementSerializer
    permission_classes = (IsAuthenticated,)
    
    def get_queryset(self):
        return Achievement.objects.filter(player=self.request.user)
    
    def perform_create(self, serializer):
        serializer.save(player=self.request.user)


class CoachDashboardView(generics.GenericAPIView):
    permission_classes = (IsAuthenticated, IsCoach)
    
    def get(self, request):
        user = request.user
        players = User.objects.filter(
            role='player', tests__coach=user
        ).distinct()
        
        total_players = players.count()
        avg_attendance = players.aggregate(
            avg=Avg('attendance_rate')
        )['avg'] or 0.0
        
        recent_tests = TrainingTest.objects.filter(
            coach=user
        ).order_by('-updated_at')[:10]
        
        data = {
            'total_players': total_players,
            'avg_attendance': round(avg_attendance, 1),
            'recent_tests': TrainingTestSerializer(recent_tests, many=True).data,
            'players': CustomUserDetailsSerializer(players[:10], many=True).data
        }
        return Response(data)