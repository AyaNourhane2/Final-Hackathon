# api/urls.py
from django.urls import path, include
from rest_framework.routers import DefaultRouter
from .views import (
    RegisterView, UserProfileView, UserProfileUpdateView,
    PlayerProfileView, CoachProfileView, TrainingTestViewSet,
    ExerciseViewSet, WorkoutSessionViewSet, DashboardView,
    LeaderboardView, BadgeView, CoachDashboardView, CurrentUserView
)

router = DefaultRouter()
router.register(r'tests', TrainingTestViewSet, basename='test')
router.register(r'exercises', ExerciseViewSet, basename='exercise')
router.register(r'workouts', WorkoutSessionViewSet, basename='workout')

urlpatterns = [
    # Authentication
    path('auth/register/', RegisterView.as_view(), name='register'),
    path('auth/', include('dj_rest_auth.urls')),
    
    # User Profile
    path('user/profile/', UserProfileView.as_view(), name='user-profile'),
    path('user/profile/update/', UserProfileUpdateView.as_view(), name='user-profile-update'),
    path('user/player/profile/', PlayerProfileView.as_view(), name='player-profile'),
    path('user/coach/profile/', CoachProfileView.as_view(), name='coach-profile'),
    path('user/current/', CurrentUserView.as_view(), name='current-user'),  # ✅ NOUVEAU
    
    # API endpoints
    path('', include(router.urls)),
    path('dashboard/', DashboardView.as_view(), name='dashboard'),
    path('leaderboard/', LeaderboardView.as_view(), name='leaderboard'),
    path('badges/', BadgeView.as_view(), name='badges'),
    path('coach/dashboard/', CoachDashboardView.as_view(), name='coach-dashboard'),
]