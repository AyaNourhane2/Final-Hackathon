# coach_manage/apps.py
from django.apps import AppConfig

class CoachManageConfig(AppConfig):
    default_auto_field = 'django.db.models.BigAutoField'
    name = 'coach_manage'
    verbose_name = "Gestion Coach"