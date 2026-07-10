# coach_manage/urls.py
from django.urls import path, include
from rest_framework.routers import DefaultRouter
from .views import (
    PlayerViewSet, ExerciseViewSet, TestViewSet, 
    AttendanceViewSet, DashboardViewSet
)

router = DefaultRouter()
router.register(r'players', PlayerViewSet, basename='players')
router.register(r'exercises', ExerciseViewSet, basename='exercises')
router.register(r'tests', TestViewSet, basename='tests')
router.register(r'attendance', AttendanceViewSet, basename='attendance')
router.register(r'dashboard', DashboardViewSet, basename='dashboard')

urlpatterns = [
    path('', include(router.urls)),
]