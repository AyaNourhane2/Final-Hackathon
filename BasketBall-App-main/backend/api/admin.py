# api/admin.py
from django.contrib import admin
from django.contrib.auth.admin import UserAdmin
from .models import (
    CustomUser, PlayerProfile, CoachProfile, TrainingTest,
    Exercise, WorkoutSession, WorkoutExercise, Achievement
)

class CustomUserAdmin(UserAdmin):
    list_display = ('email', 'first_name', 'last_name', 'role', 'is_active')
    list_filter = ('role', 'is_active', 'experience_level')
    search_fields = ('email', 'first_name', 'last_name', 'username')
    fieldsets = UserAdmin.fieldsets + (
        ('Profile Info', {
            'fields': ('role', 'gender', 'weight', 'height', 'experience_level',
                       'position', 'jersey_number', 'overall_score', 
                       'streak_days', 'attendance_rate', 'profile_picture', 'phone')
        }),
    )
    add_fieldsets = UserAdmin.add_fieldsets + (
        ('Profile Info', {
            'fields': ('role', 'gender', 'weight', 'height', 'experience_level')
        }),
    )

admin.site.register(CustomUser, CustomUserAdmin)
admin.site.register(PlayerProfile)
admin.site.register(CoachProfile)
admin.site.register(TrainingTest)
admin.site.register(Exercise)
admin.site.register(WorkoutSession)
admin.site.register(WorkoutExercise)
admin.site.register(Achievement)