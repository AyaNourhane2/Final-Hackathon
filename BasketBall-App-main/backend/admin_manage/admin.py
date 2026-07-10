# admin_manage/admin.py
from django.contrib import admin
from .models import Club, Team, Coach

@admin.register(Club)
class ClubAdmin(admin.ModelAdmin):
    list_display = ('name', 'city', 'is_active', 'created_at')
    list_filter = ('is_active', 'created_at')
    search_fields = ('name', 'city')
    ordering = ('name',)

@admin.register(Team)
class TeamAdmin(admin.ModelAdmin):
    list_display = ('name', 'club', 'category', 'number_of_players', 'is_active')
    list_filter = ('category', 'is_active', 'club')
    search_fields = ('name', 'club__name')

@admin.register(Coach)
class CoachAdmin(admin.ModelAdmin):
    list_display = ('name', 'email', 'phone', 'team', 'is_active')
    list_filter = ('is_active', 'team')
    search_fields = ('name', 'email', 'phone')