# admin_manage/models.py
from django.db import models

class Club(models.Model):
    """Modèle Club de basketball"""
    name = models.CharField(max_length=100, verbose_name="Nom du club")
    logo = models.CharField(max_length=10, default='🏀', verbose_name="Logo")
    city = models.CharField(max_length=100, verbose_name="Ville")
    is_active = models.BooleanField(default=True, verbose_name="Actif")
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        ordering = ['name']
        verbose_name = "Club"
        verbose_name_plural = "Clubs"

    def __str__(self):
        return self.name

class Team(models.Model):
    """Modèle Équipe de basketball"""
    CATEGORY_CHOICES = [
        ('U15', 'U15'),
        ('U17', 'U17'),
        ('U19', 'U19'),
        ('Senior', 'Senior'),
    ]

    name = models.CharField(max_length=100, verbose_name="Nom de l'équipe")
    club = models.ForeignKey(
        Club, 
        on_delete=models.CASCADE, 
        related_name='teams', 
        verbose_name="Club parent"
    )
    category = models.CharField(
        max_length=10, 
        choices=CATEGORY_CHOICES, 
        verbose_name="Catégorie"
    )
    number_of_players = models.PositiveIntegerField(
        default=0, 
        verbose_name="Nombre de joueurs"
    )
    is_active = models.BooleanField(default=True, verbose_name="Actif")
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        ordering = ['name']
        verbose_name = "Équipe"
        verbose_name_plural = "Équipes"

    def __str__(self):
        return f"{self.name} ({self.club.name})"

class Coach(models.Model):
    """Modèle Coach de basketball"""
    name = models.CharField(max_length=100, verbose_name="Nom complet")
    email = models.EmailField(verbose_name="Email")
    phone = models.CharField(max_length=15, verbose_name="Téléphone")
    experience = models.CharField(max_length=50, verbose_name="Expérience")
    team = models.ForeignKey(
        Team, 
        on_delete=models.SET_NULL, 
        null=True, 
        blank=True, 
        related_name='coaches', 
        verbose_name="Équipe assignée"
    )
    is_active = models.BooleanField(default=True, verbose_name="Actif")
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        ordering = ['name']
        verbose_name = "Coach"
        verbose_name_plural = "Coachs"

    def __str__(self):
        return self.name