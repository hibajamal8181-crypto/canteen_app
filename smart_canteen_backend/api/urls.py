from django.urls import path
from . import views

urlpatterns = [

    # Products
    path('products/', views.get_products),
    path('products/add/', views.add_product),
    path('products/<int:pk>/', views.update_product),

    # Auth
    path('register/', views.register_user),
    path('login/', views.login_user),

    # Staff/Admin
    path('add_staff/', views.add_staff),
    path('add_admin/', views.add_admin),

    # Users
    path('users/', views.get_users),
    path('staff/', views.get_staff),

    path('users/<int:id>/', views.delete_user),
    path('staff/<int:id>/', views.delete_staff),

    # Orders
    path('orders/', views.get_orders),
    path('orders/add/', views.add_order),
    path('orders/<int:pk>/', views.update_order_status),

]