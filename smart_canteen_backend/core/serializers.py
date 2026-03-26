from rest_framework import serializers
from .models import Product, CustomUser, Order


class ProductSerializer(serializers.ModelSerializer):
    class Meta:
        model = Product
        fields = '__all__'


class UserSerializer(serializers.ModelSerializer):
    class Meta:
        model = CustomUser
        fields = '__all__'


class OrderSerializer(serializers.ModelSerializer):

    user_name = serializers.CharField(
        source='user.name',
        read_only=True
    )

    class Meta:
        model = Order
        fields = '__all__'