from django.urls import path
from . import views

urlpatterns = [

# Products
path('products/', views.get_products),
path('products/add/', views.add_product),
path('products/<int:pk>/', views.update_product),

# Authentication
path('register/', views.register_user),
path('login/', views.login_user),

# Staff
path('staff/', views.get_staff),
path('add_staff/', views.add_staff),
path('staff/delete/<int:id>/', views.delete_staff),

# Users
path('users/', views.get_users),
path('users/delete/<int:id>/', views.delete_user),

# Orders
path('orders/', views.get_orders),
path('orders/place/', views.place_order),
path('orders/user/<int:user_id>/', views.user_orders),
path('orders/update/<int:pk>/', views.update_order_status),
path('orders/delete/<int:pk>/', views.delete_order),
path('orders/create-razorpay-order/', views.create_razorpay_order),  
path('orders/verify-payment/', views.verify_payment),

# Staff Summary
path('orders/today/', views.today_summary),

# Admin
path('admin/orders/', views.admin_order_history),
path('admin/summary/', views.admin_summary),

]