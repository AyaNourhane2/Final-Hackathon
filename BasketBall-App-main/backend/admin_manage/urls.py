# admin_manage/urls.py
from django.urls import path, include
from rest_framework.routers import DefaultRouter
from .views import ClubViewSet, TeamViewSet, CoachViewSet, DashboardViewSet

router = DefaultRouter()
router.register(r'clubs', ClubViewSet, basename='clubs')
router.register(r'teams', TeamViewSet, basename='teams')
router.register(r'coaches', CoachViewSet, basename='coaches')
router.register(r'dashboard', DashboardViewSet, basename='dashboard')

urlpatterns = [
    path('', include(router.urls)),
]