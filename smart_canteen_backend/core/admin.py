from django.contrib import admin
from .models import Product, CustomUser, Order


admin.site.register(Product)
admin.site.register(CustomUser)
admin.site.register(Order)