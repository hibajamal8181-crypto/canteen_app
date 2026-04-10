from django.db import models
from django.utils import timezone


# ---------------- USER MODEL ----------------

class CustomUser(models.Model):

    name = models.CharField(max_length=100)

    register_id = models.CharField(
        max_length=50,
        unique=True
    )

    password = models.CharField(max_length=100)

    role = models.CharField(
        max_length=20
    )

    def __str__(self):
        return self.name


# ---------------- PRODUCT MODEL ----------------

class Product(models.Model):

    name = models.CharField(max_length=100)

    price = models.IntegerField()

    quantity = models.IntegerField()

    def __str__(self):
        return self.name


# ---------------- ORDER MODEL ----------------

class Order(models.Model):

    user = models.ForeignKey(
        'CustomUser',
        on_delete=models.CASCADE
    )

    items = models.TextField()

    total_amount = models.IntegerField()

    status = models.CharField(
        max_length=20,
        default="Not Taken"
    )

    date = models.DateTimeField(
        default=timezone.now
    )

    def __str__(self):
        return f"{self.user.name} - {self.total_amount}"

    # ---------------- ORDER MODEL ----------------

class Order(models.Model):

    user = models.ForeignKey(
        'CustomUser',
        on_delete=models.CASCADE
    )

    items = models.TextField()

    total_amount = models.IntegerField()

    status = models.CharField(
        max_length=20,
        default="Not Taken"
    )

    date = models.DateTimeField(
        default=timezone.now
    )

    # ── Razorpay Payment Fields ──
    payment_status = models.CharField(
        max_length=20,
        default="pending"
    )

    razorpay_payment_id = models.CharField(
        max_length=100,
        blank=True,
        null=True
    )

    def __str__(self):
        return f"{self.user.name} - {self.total_amount}"