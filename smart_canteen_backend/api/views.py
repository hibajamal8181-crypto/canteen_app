from rest_framework.decorators import api_view
from rest_framework.response import Response
from rest_framework import status

from .models import Product, CustomUser, Order
from .serializers import ProductSerializer, UserSerializer, OrderSerializer


# ---------------- GET PRODUCTS ----------------

@api_view(['GET'])
def get_products(request):

    products = Product.objects.all()
    serializer = ProductSerializer(products, many=True)

    return Response(serializer.data)


# ---------------- ADD PRODUCT ----------------

@api_view(['POST'])
def add_product(request):

    serializer = ProductSerializer(data=request.data)

    if serializer.is_valid():
        serializer.save()
        return Response(
            {"message": "Product added"},
            status=201
        )

    return Response(serializer.errors)


# ---------------- UPDATE + DELETE PRODUCT ----------------

@api_view(['PUT', 'PATCH', 'DELETE'])
def update_product(request, pk):

    try:
        product = Product.objects.get(id=pk)
    except Product.DoesNotExist:
        return Response(status=404)

    # DELETE
    if request.method == 'DELETE':
        product.delete()
        return Response(
            {"message": "Deleted"}
        )

    # UPDATE
    serializer = ProductSerializer(
        product,
        data=request.data,
        partial=True
    )

    if serializer.is_valid():
        serializer.save()
        return Response(serializer.data)

    return Response(serializer.errors)


# ---------------- REGISTER USER ----------------

@api_view(['POST'])
def register_user(request):

    data = request.data.copy()
    data['role'] = "User"

    serializer = UserSerializer(data=data)

    if serializer.is_valid():
        serializer.save()
        return Response({"message": "User Registered"})

    return Response(serializer.errors)


# ---------------- LOGIN ----------------

@api_view(['POST'])
def login_user(request):

    register_id = request.data.get("register_id")
    password = request.data.get("password")
    role = request.data.get("role")

    try:

        user = CustomUser.objects.get(
            register_id=register_id,
            password=password,
            role=role
        )

        return Response({

            "id": user.id,
            "name": user.name,
            "role": user.role

        })

    except CustomUser.DoesNotExist:

        return Response({
            "error": "Invalid credentials"
        })


# ---------------- ADD STAFF ----------------

@api_view(['POST'])
def add_staff(request):

    data = request.data.copy()
    data['role'] = "Staff"

    serializer = UserSerializer(data=data)

    if serializer.is_valid():
        serializer.save()
        return Response({"message": "Staff Added"})

    return Response(serializer.errors)


# ---------------- ADD ADMIN ----------------

@api_view(['POST'])
def add_admin(request):

    data = request.data.copy()
    data['role'] = "Admin"

    serializer = UserSerializer(data=data)

    if serializer.is_valid():
        serializer.save()
        return Response({"message": "Admin Added"})

    return Response(serializer.errors)


# ---------------- GET USERS ----------------

@api_view(['GET'])
def get_users(request):

    users = CustomUser.objects.filter(role="User")
    serializer = UserSerializer(users, many=True)

    return Response(serializer.data)


# ---------------- GET STAFF ----------------

@api_view(['GET'])
def get_staff(request):

    staff = CustomUser.objects.filter(role="Staff")
    serializer = UserSerializer(staff, many=True)

    return Response(serializer.data)


# ---------------- DELETE USER ----------------

@api_view(['DELETE'])
def delete_user(request, id):

    user = CustomUser.objects.get(id=id)
    user.delete()

    return Response({"message": "Deleted"})


# ---------------- DELETE STAFF ----------------

@api_view(['DELETE'])
def delete_staff(request, id):

    staff = CustomUser.objects.get(id=id)
    staff.delete()

    return Response({"message": "Deleted"})


# ---------------- ADD ORDER ----------------

@api_view(['POST'])
def add_order(request):

    serializer = OrderSerializer(data=request.data)

    if serializer.is_valid():
        serializer.save()
        return Response({"message": "Order placed"})

    return Response(serializer.errors)


# ---------------- GET ORDERS ----------------

@api_view(['GET'])
def get_orders(request):

    orders = Order.objects.all().order_by('-id')

    serializer = OrderSerializer(
        orders,
        many=True
    )

    return Response(serializer.data)


# ---------------- UPDATE ORDER STATUS ----------------

@api_view(['PATCH'])
def update_order_status(request, pk):

    order = Order.objects.get(id=pk)

    order.status = request.data.get("status")

    order.save()

    return Response({
        "message": "Updated"
    })