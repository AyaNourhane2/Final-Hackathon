# coach_manage/models.py
from django.db import models
from django.conf import settings

class Player(models.Model):
    ROLE_CHOICES = [
        ('Meneur', 'Meneur'),
        ('Attaquant', 'Attaquant'),
        ('Défenseur', 'Défenseur'),
        ('Gardien', 'Gardien'),
        ('Milieu', 'Milieu'),
    ]
    
    name = models.CharField(max_length=100)
    email = models.EmailField()
    weight = models.IntegerField(default=70)
    height = models.IntegerField(default=180)
    role = models.CharField(max_length=20, choices=ROLE_CHOICES, default='Meneur')
    is_present = models.BooleanField(default=True)
    is_active = models.BooleanField(default=True)
    created_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return self.name

class Exercise(models.Model):
    CATEGORY_CHOICES = [
        ('DRIBBLING', 'Dribbling'),
        ('SHOOTING', 'Shooting'),
        ('LAYUPS', 'Layups'),
        ('DEFENSE', 'Defense'),
        ('CONDITIONING', 'Conditioning'),
        ('STRENGTH', 'Strength'),
    ]
    
    DIFFICULTY_CHOICES = [
        ('Beginner', 'Débutant'),
        ('Intermediate', 'Intermédiaire'),
        ('Advanced', 'Avancé'),
    ]
    
    name = models.CharField(max_length=100)
    category = models.CharField(max_length=20, choices=CATEGORY_CHOICES)
    description = models.TextField()
    duration = models.CharField(max_length=50)
    difficulty = models.CharField(max_length=20, choices=DIFFICULTY_CHOICES, default='Beginner')
    icon_name = models.CharField(max_length=50, default='sports_basketball')
    color = models.CharField(max_length=20, default='blue')
    is_active = models.BooleanField(default=True)
    created_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return self.name

class Test(models.Model):
    STATUS_CHOICES = [
        ('todo', 'Disponible'),
        ('in_progress', 'En cours'),
        ('completed', 'Terminé'),
    ]
    
    name = models.CharField(max_length=100)
    description = models.TextField(blank=True, null=True)
    test_type = models.CharField(max_length=50, default='Technique')
    duration = models.CharField(max_length=50, default='10 min')
    player = models.ForeignKey(Player, on_delete=models.CASCADE, related_name='tests')
    status = models.CharField(max_length=20, choices=STATUS_CHOICES, default='todo')
    deadline = models.DateField()
    result = models.CharField(max_length=50, blank=True, null=True)
    is_active = models.BooleanField(default=True)
    created_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"{self.name} - {self.player.name}"

class Attendance(models.Model):
    player = models.ForeignKey(Player, on_delete=models.CASCADE, related_name='attendances')
    exercise = models.ForeignKey(Exercise, on_delete=models.CASCADE, related_name='attendances')
    is_present = models.BooleanField(default=True)
    date = models.DateField(auto_now_add=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        unique_together = ['player', 'exercise', 'date']

    def __str__(self):
        return f"{self.player.name} - {self.exercise.name}"