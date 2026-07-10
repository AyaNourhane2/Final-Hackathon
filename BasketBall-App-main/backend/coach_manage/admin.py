# coach_manage/admin.py
from django.contrib import admin
from .models import Player, Exercise, Test, Attendance

@admin.register(Player)
class PlayerAdmin(admin.ModelAdmin):
    list_display = ('name', 'email', 'role', 'is_present', 'is_active')
    list_filter = ('role', 'is_present', 'is_active')
    search_fields = ('name', 'email')

@admin.register(Exercise)
class ExerciseAdmin(admin.ModelAdmin):
    list_display = ('name', 'category', 'difficulty', 'duration', 'is_active')
    list_filter = ('category', 'difficulty', 'is_active')

@admin.register(Test)
class TestAdmin(admin.ModelAdmin):
    list_display = ('name', 'player', 'status', 'deadline', 'result')
    list_filter = ('status', 'deadline')

@admin.register(Attendance)
class AttendanceAdmin(admin.ModelAdmin):
    list_display = ('player', 'exercise', 'is_present', 'date')
    list_filter = ('is_present', 'date')