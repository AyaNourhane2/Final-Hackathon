# api/signals.py
from django.db.models.signals import post_save
from django.dispatch import receiver
from django.contrib.auth import get_user_model
from .models import PlayerProfile, CoachProfile

User = get_user_model()

@receiver(post_save, sender=User)
def create_user_profile(sender, instance, created, **kwargs):
    if created:
        if instance.role == 'player':
            if not hasattr(instance, 'player_profile'):
                PlayerProfile.objects.create(user=instance)
        elif instance.role == 'coach':
            if not hasattr(instance, 'coach_profile'):
                CoachProfile.objects.create(user=instance)

@receiver(post_save, sender=User)
def save_user_profile(sender, instance, **kwargs):
    if instance.role == 'player' and hasattr(instance, 'player_profile'):
        instance.player_profile.save()
    elif instance.role == 'coach' and hasattr(instance, 'coach_profile'):
        instance.coach_profile.save()