# coach_manage/views.py
from rest_framework import viewsets, status
from rest_framework.decorators import action
from rest_framework.response import Response
from rest_framework.permissions import AllowAny
from datetime import datetime
from .models import Player, Exercise, Test, Attendance
from .serializers import (
    PlayerSerializer, ExerciseSerializer, TestSerializer, 
    AttendanceSerializer
)

class PlayerViewSet(viewsets.ModelViewSet):
    queryset = Player.objects.filter(is_active=True)
    serializer_class = PlayerSerializer
    permission_classes = [AllowAny]

    @action(detail=True, methods=['delete'])
    def soft_delete(self, request, pk=None):
        player = self.get_object()
        player.is_active = False
        player.save()
        return Response({'message': 'Joueur supprimé avec succès'})

class ExerciseViewSet(viewsets.ModelViewSet):
    queryset = Exercise.objects.filter(is_active=True)
    serializer_class = ExerciseSerializer
    permission_classes = [AllowAny]

    @action(detail=True, methods=['delete'])
    def soft_delete(self, request, pk=None):
        exercise = self.get_object()
        exercise.is_active = False
        exercise.save()
        return Response({'message': 'Exercice supprimé avec succès'})

class TestViewSet(viewsets.ModelViewSet):
    queryset = Test.objects.filter(is_active=True).select_related('player')
    serializer_class = TestSerializer
    permission_classes = [AllowAny]

    @action(detail=True, methods=['patch'])
    def update_status(self, request, pk=None):
        test = self.get_object()
        status_value = request.data.get('status')
        if status_value in ['todo', 'in_progress', 'completed']:
            test.status = status_value
            if status_value == 'completed':
                test.result = request.data.get('result', 'Validé')
            test.save()
            return Response({'message': f'Statut mis à jour: {status_value}'})
        return Response({'error': 'Statut invalide'}, status=status.HTTP_400_BAD_REQUEST)

    @action(detail=True, methods=['delete'])
    def soft_delete(self, request, pk=None):
        test = self.get_object()
        test.is_active = False
        test.save()
        return Response({'message': 'Test supprimé avec succès'})

class AttendanceViewSet(viewsets.ModelViewSet):
    queryset = Attendance.objects.all()
    serializer_class = AttendanceSerializer
    permission_classes = [AllowAny]

    @action(detail=False, methods=['post'])
    def bulk_update(self, request):
        data = request.data
        exercise_id = data.get('exercise_id')
        attendance_data = data.get('attendance', [])
        
        if not exercise_id:
            return Response({'error': 'exercise_id requis'}, status=status.HTTP_400_BAD_REQUEST)
        
        try:
            exercise = Exercise.objects.get(id=exercise_id)
        except Exercise.DoesNotExist:
            return Response({'error': 'Exercice non trouvé'}, status=status.HTTP_404_NOT_FOUND)
        
        results = []
        for item in attendance_data:
            player_id = item.get('player_id')
            is_present = item.get('is_present', True)
            
            try:
                player = Player.objects.get(id=player_id)
                attendance, created = Attendance.objects.update_or_create(
                    player=player,
                    exercise=exercise,
                    date=datetime.now().date(),
                    defaults={'is_present': is_present}
                )
                player.is_present = is_present
                player.save()
                results.append({
                    'player_id': player.id,
                    'player_name': player.name,
                    'is_present': attendance.is_present
                })
            except Player.DoesNotExist:
                results.append({'player_id': player_id, 'error': 'Joueur non trouvé'})
        
        return Response({'message': 'Présences mises à jour', 'results': results})

class DashboardViewSet(viewsets.ViewSet):
    permission_classes = [AllowAny]

    @action(detail=False, methods=['get'])
    def stats(self, request):
        total_players = Player.objects.filter(is_active=True).count()
        total_tests = Test.objects.filter(is_active=True).count()
        tests_available = Test.objects.filter(is_active=True, status='todo').count()
        tests_in_progress = Test.objects.filter(is_active=True, status='in_progress').count()
        tests_completed = Test.objects.filter(is_active=True, status='completed').count()
        
        present_players = Player.objects.filter(is_active=True, is_present=True).count()
        attendance_rate = (present_players / total_players * 100) if total_players > 0 else 0
        
        return Response({
            'total_players': total_players,
            'total_tests': total_tests,
            'tests_available': tests_available,
            'tests_in_progress': tests_in_progress,
            'tests_completed': tests_completed,
            'attendance_rate': round(attendance_rate, 1),
        })
        # coach_manage/views.py - Ajouter dans PlayerViewSet

class PlayerViewSet(viewsets.ModelViewSet):
    queryset = Player.objects.filter(is_active=True)
    serializer_class = PlayerSerializer
    permission_classes = [AllowAny]

    # ✅ AJOUTER cette méthode si elle n'existe pas
    def create(self, request, *args, **kwargs):
        serializer = self.get_serializer(data=request.data)
        if serializer.is_valid():
            self.perform_create(serializer)
            return Response(serializer.data, status=status.HTTP_201_CREATED)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

    # ✅ AJOUTER cette méthode si elle n'existe pas
    def update(self, request, *args, **kwargs):
        partial = kwargs.pop('partial', False)
        instance = self.get_object()
        serializer = self.get_serializer(instance, data=request.data, partial=partial)
        if serializer.is_valid():
            self.perform_update(serializer)
            return Response(serializer.data)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

    @action(detail=True, methods=['delete'])
    def soft_delete(self, request, pk=None):
        player = self.get_object()
        player.is_active = False
        player.save()
        return Response({'message': 'Joueur supprimé avec succès'})