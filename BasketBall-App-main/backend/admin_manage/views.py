# admin_manage/views.py
from rest_framework import viewsets, status
from rest_framework.decorators import action
from rest_framework.response import Response
from rest_framework.permissions import AllowAny  # ✅ Changé à AllowAny
from .models import Club, Team, Coach
from .serializers import ClubSerializer, TeamSerializer, CoachSerializer

class ClubViewSet(viewsets.ModelViewSet):
    queryset = Club.objects.filter(is_active=True)
    serializer_class = ClubSerializer
    permission_classes = [AllowAny]  # ✅ Pas d'authentification

    @action(detail=True, methods=['delete'])
    def soft_delete(self, request, pk=None):
        club = self.get_object()
        club.is_active = False
        club.save()
        return Response({'message': 'Club désactivé avec succès'})

class TeamViewSet(viewsets.ModelViewSet):
    queryset = Team.objects.filter(is_active=True).select_related('club')
    serializer_class = TeamSerializer
    permission_classes = [AllowAny]  # ✅ Pas d'authentification

    @action(detail=True, methods=['delete'])
    def soft_delete(self, request, pk=None):
        team = self.get_object()
        team.is_active = False
        team.save()
        return Response({'message': 'Équipe désactivée avec succès'})

class CoachViewSet(viewsets.ModelViewSet):
    queryset = Coach.objects.filter(is_active=True).select_related('team')
    serializer_class = CoachSerializer
    permission_classes = [AllowAny]  # ✅ Pas d'authentification

    @action(detail=True, methods=['delete'])
    def soft_delete(self, request, pk=None):
        coach = self.get_object()
        coach.is_active = False
        coach.save()
        return Response({'message': 'Coach désactivé avec succès'})

class DashboardViewSet(viewsets.ViewSet):
    permission_classes = [AllowAny]  # ✅ Pas d'authentification

    @action(detail=False, methods=['get'])
    def stats(self, request):
        stats = {
            'total_clubs': Club.objects.filter(is_active=True).count(),
            'total_coaches': Coach.objects.filter(is_active=True).count(),
            'total_teams': Team.objects.filter(is_active=True).count(),
        }
        return Response(stats)