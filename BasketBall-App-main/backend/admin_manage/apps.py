# admin_manage/apps.py
from django.apps import AppConfig

class AdminManageConfig(AppConfig):
    default_auto_field = 'django.db.models.BigAutoField'
    name = 'admin_manage'
    verbose_name = "Gestion Administrative"