# api/models.py
from django.contrib.auth.models import AbstractUser
from django.db import models

class CustomUser(AbstractUser):
    ROLE_CHOICES = (
        ('player', 'Player'),
        ('coach', 'Coach'),
        ('admin', 'Admin'),
    )
    
    GENDER_CHOICES = (
        ('male', 'Male'),
        ('female', 'Female'),
    )
    
    EXPERIENCE_CHOICES = (
        ('beginner', 'Beginner'),
        ('intermediate', 'Intermediate'),
        ('advanced', 'Advanced'),
    )
    
    # Champs de base
    first_name = models.CharField(max_length=50)
    last_name = models.CharField(max_length=50)
    email = models.EmailField(unique=True)
    username = models.CharField(max_length=50, unique=True)
    
    # Champs de rôle
    role = models.CharField(max_length=20, choices=ROLE_CHOICES, default='player')
    is_admin = models.BooleanField(default=False)
    
    # Champs de profil
    gender = models.CharField(max_length=10, choices=GENDER_CHOICES, null=True, blank=True)
    weight = models.FloatField(null=True, blank=True)
    height = models.FloatField(null=True, blank=True)
    experience_level = models.CharField(max_length=20, choices=EXPERIENCE_CHOICES, null=True, blank=True)
    
    # Champs joueur
    position = models.CharField(max_length=50, null=True, blank=True)
    jersey_number = models.IntegerField(null=True, blank=True)
    overall_score = models.IntegerField(default=0)
    streak_days = models.IntegerField(default=0)
    attendance_rate = models.FloatField(default=0.0)
    
    # Champs coach
    phone = models.CharField(max_length=15, blank=True, null=True)
    
    # Champs communs
    profile_picture = models.ImageField(upload_to='profiles/', null=True, blank=True)
    date_joined = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    is_active = models.BooleanField(default=True)
    
    groups = models.ManyToManyField(
        'auth.Group',
        verbose_name='groups',
        blank=True,
        help_text='The groups this user belongs to.',
        related_name='custom_user_groups',
        related_query_name='custom_user',
    )
    user_permissions = models.ManyToManyField(
        'auth.Permission',
        verbose_name='user permissions',
        blank=True,
        help_text='Specific permissions for this user.',
        related_name='custom_user_permissions',
        related_query_name='custom_user',
    )
    
    USERNAME_FIELD = 'email'
    REQUIRED_FIELDS = ['username', 'first_name', 'last_name']
    
    def __str__(self):
        return f"{self.first_name} {self.last_name} ({self.role})"

    @property
    def full_name(self):
        return f"{self.first_name} {self.last_name}"

    @property
    def is_player(self):
        return self.role == 'player'
    
    @property
    def is_coach(self):
        return self.role == 'coach'
    
    def save(self, *args, **kwargs):
        if self.role == 'admin':
            self.is_admin = True
            self.is_staff = True
            self.is_superuser = True
        super().save(*args, **kwargs)


class PlayerProfile(models.Model):
    user = models.OneToOneField(CustomUser, on_delete=models.CASCADE, related_name='player_profile')
    vertical_jump = models.FloatField(null=True, blank=True)
    sprint_speed = models.FloatField(null=True, blank=True)
    free_throw_accuracy = models.FloatField(null=True, blank=True)
    three_point_accuracy = models.FloatField(null=True, blank=True)
    badges = models.JSONField(default=list, blank=True)
    total_training_hours = models.FloatField(default=0.0)
    weekly_training_hours = models.FloatField(default=0.0)
    
    def __str__(self):
        return f"Player: {self.user.full_name}"


class CoachProfile(models.Model):
    user = models.OneToOneField(CustomUser, on_delete=models.CASCADE, related_name='coach_profile')
    years_experience = models.IntegerField(default=0)
    certifications = models.JSONField(default=list, blank=True)
    specialization = models.CharField(max_length=100, null=True, blank=True)
    team_name = models.CharField(max_length=100, null=True, blank=True)
    team_size = models.IntegerField(default=0)
    total_players_trained = models.IntegerField(default=0)
    win_loss_ratio = models.FloatField(null=True, blank=True)
    
    def __str__(self):
        return f"Coach: {self.user.full_name}"


class TrainingTest(models.Model):
    STATUS_CHOICES = (
        ('todo', 'TO DO'),
        ('done', 'DONE'),
        ('failed', 'FAILED'),
    )
    
    player = models.ForeignKey(CustomUser, on_delete=models.CASCADE, related_name='tests')
    coach = models.ForeignKey(CustomUser, on_delete=models.SET_NULL, null=True, blank=True, related_name='created_tests')
    title = models.CharField(max_length=200)
    description = models.TextField(blank=True, null=True)
    deadline = models.DateTimeField()
    result = models.CharField(max_length=100, blank=True, null=True)
    status = models.CharField(max_length=20, choices=STATUS_CHOICES, default='todo')
    is_personal = models.BooleanField(default=False)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    
    def __str__(self):
        return f"{self.title} - {self.player.full_name}"


class Exercise(models.Model):
    CATEGORY_CHOICES = (
        ('dribbling', 'DRIBBLING'),
        ('shooting', 'SHOOTING'),
        ('layups', 'LAYUPS'),
        ('defense', 'DEFENSE'),
    )
    
    DIFFICULTY_CHOICES = (
        ('beginner', 'Beginner'),
        ('intermediate', 'Intermediate'),
        ('advanced', 'Advanced'),
    )
    
    name = models.CharField(max_length=100)
    local_translation = models.CharField(max_length=100)
    description = models.TextField()
    objective = models.TextField()
    muscle_group = models.CharField(max_length=200)
    duration_or_reps = models.CharField(max_length=100)
    difficulty = models.CharField(max_length=20, choices=DIFFICULTY_CHOICES)
    category = models.CharField(max_length=20, choices=CATEGORY_CHOICES)
    coach_tips = models.TextField()
    common_mistakes = models.TextField()
    tracking_info = models.CharField(max_length=200)
    icon_name = models.CharField(max_length=50, default='sports_basketball')
    video_url = models.URLField(null=True, blank=True)
    thumbnail_url = models.URLField(null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    
    def __str__(self):
        return self.name


class WorkoutSession(models.Model):
    player = models.ForeignKey(CustomUser, on_delete=models.CASCADE, related_name='workouts')
    exercises = models.ManyToManyField(Exercise, through='WorkoutExercise')
    date = models.DateTimeField(auto_now_add=True)
    duration_minutes = models.IntegerField()
    intensity = models.CharField(max_length=20, choices=(
        ('low', 'Low'),
        ('medium', 'Medium'),
        ('high', 'High'),
    ), default='medium')
    notes = models.TextField(blank=True, null=True)
    
    def __str__(self):
        return f"Workout - {self.player.full_name} - {self.date.date()}"


class WorkoutExercise(models.Model):
    workout = models.ForeignKey(WorkoutSession, on_delete=models.CASCADE)
    exercise = models.ForeignKey(Exercise, on_delete=models.CASCADE)
    sets = models.IntegerField(default=1)
    reps = models.IntegerField(null=True, blank=True)
    duration_seconds = models.IntegerField(null=True, blank=True)
    weight = models.FloatField(null=True, blank=True)
    notes = models.TextField(blank=True, null=True)
    completed = models.BooleanField(default=False)
    
    def __str__(self):
        return f"{self.exercise.name} - {self.workout.player.full_name}"


class Achievement(models.Model):
    player = models.ForeignKey(CustomUser, on_delete=models.CASCADE, related_name='achievements')
    name = models.CharField(max_length=100)
    description = models.TextField()
    icon = models.CharField(max_length=50, default='🏆')
    earned_at = models.DateTimeField(auto_now_add=True)
    
    def __str__(self):
        return f"{self.name} - {self.player.full_name}"