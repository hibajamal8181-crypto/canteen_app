from rest_framework.decorators import api_view
from rest_framework.response import Response
from rest_framework import status

from django.utils.timezone import now
from django.db.models import Sum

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
        return Response({"message": "Product added"})

    return Response(serializer.errors)


# ---------------- UPDATE + DELETE PRODUCT ----------------

@api_view(['PUT', 'PATCH', 'DELETE'])
def update_product(request, pk):

    try:
        product = Product.objects.get(id=pk)
    except Product.DoesNotExist:
        return Response(status=404)

    if request.method == 'DELETE':
        product.delete()
        return Response({"message": "Deleted"})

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

    name = request.data.get("name")
    register_id = request.data.get("register_id")
    password = request.data.get("password")

    # Check empty fields
    if not name or not register_id or not password:
        return Response({
            "success": False,
            "message": "All fields are required"
        })

    # Check existing register id
    if CustomUser.objects.filter(register_id=register_id).exists():
        return Response({
            "success": False,
            "message": "Register ID already exists"
        })

    # Create user
    user = CustomUser.objects.create(
        name=name,
        register_id=register_id,
        password=password,
        role="User"
    )

    return Response({
        "success": True,
        "message": "Registration Successful"
    })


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
            "success": True,
            "id": user.id,
            "name": user.name,
            "role": user.role
        })

    except CustomUser.DoesNotExist:

        return Response({
            "success": False,
            "message": "Invalid credentials"
        })


# ---------------- ADD STAFF ----------------

@api_view(['POST'])
def add_staff(request):

    try:

        name = request.data.get("name")
        register_id = request.data.get("register_id")
        password = request.data.get("password")

        if not name or not register_id or not password:
            return Response({
                "success": False,
                "message": "All fields required"
            })


        if CustomUser.objects.filter(register_id=register_id).exists():
            return Response({
                "success": False,
                "message": "Register ID already exists"
            })


        CustomUser.objects.create(
            name=name,
            register_id=register_id,
            password=password,
            role="Staff"
        )


        return Response({
            "success": True,
            "message": "Staff Added Successfully"
        })


    except Exception as e:

        print("ADD STAFF ERROR:", e)

        return Response({
            "success": False,
            "message": "Server Error"
        })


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


# ---------------- PLACE ORDER ----------------

@api_view(['POST'])
def place_order(request):

    user = request.data.get("user")
    items = request.data.get("items")
    total_amount = request.data.get("total_amount")

    order = Order.objects.create(
        user_id=user,
        items=items,
        total_amount=total_amount
    )

    # Reduce stock
    items_list = items.split(",")

    for item in items_list:

        try:
            name = item.split("x")[0].strip()
            qty = int(item.split("x")[1])

            product = Product.objects.get(name=name)

            product.quantity = product.quantity - qty

            if product.quantity < 0:
                product.quantity = 0

            product.save()

        except:
            pass

    return Response({
        "message": "Order placed",
        "id": order.id
    })

# ---------------- GET ORDERS ----------------

@api_view(['GET'])
def get_orders(request):

    orders = Order.objects.all().order_by('-date')

    serializer = OrderSerializer(
        orders,
        many=True
    )

    return Response(serializer.data)


# ---------------- USER ORDER HISTORY ----------------

@api_view(['GET'])
def user_orders(request, user_id):

    orders = Order.objects.filter(
        user_id=user_id
    ).order_by('-date')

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


# ---------------- DELETE ORDER ----------------

@api_view(['DELETE'])
def delete_order(request, pk):

    order = Order.objects.get(id=pk)
    order.delete()

    return Response({"message": "Deleted"})


# ---------------- STAFF DAILY SUMMARY ----------------

@api_view(['GET'])
def today_summary(request):

    today = now().date()

    orders = Order.objects.filter(
        date__date=today
    )

    total_orders = orders.count()

    total_amount = orders.aggregate(
        Sum('total_amount')
    )['total_amount__sum'] or 0

    return Response({
        "total_orders": total_orders,
        "total_amount": total_amount
    })


# ---------------- ADMIN DAILY SUMMARY ----------------

@api_view(['GET'])
def admin_summary(request):

    orders = Order.objects.all().order_by('-date')

    summary = {}

    for order in orders:

        date = str(order.date.date())

        if date not in summary:
            summary[date] = {
                "total_orders": 0,
                "total_items": 0,
                "total_amount": 0
            }

        summary[date]["total_orders"] += 1
        summary[date]["total_amount"] += order.total_amount

        items = order.items.split(",")

        for item in items:
            try:
                qty = int(item.split("x")[1])
                summary[date]["total_items"] += qty
            except:
                pass


    result = []

    for date, data in summary.items():

        result.append({
            "date": date,
            "total_orders": data["total_orders"],
            "total_items": data["total_items"],
            "total_amount": data["total_amount"]
        })


    return Response(result)


# ---------------- ADMIN ORDER HISTORY ----------------

@api_view(['GET'])
def admin_order_history(request):

    orders = Order.objects.all().order_by('-date')

    serializer = OrderSerializer(
        orders,
        many=True
    )

    return Response(serializer.data)


# ---------------- ADD ADMIN ----------------

@api_view(['POST'])
def add_admin(request):

    data = request.data.copy()
    data['role'] = "Admin"

    serializer = UserSerializer(data=data)

    if serializer.is_valid():
        serializer.save()
        return Response({"message": "Admin added"})

    return Response(serializer.errors)


# ---------------- DELETE STAFF ----------------

@api_view(['DELETE'])
def delete_staff(request, id):

    try:
        staff = CustomUser.objects.get(id=id)

    except CustomUser.DoesNotExist:

        return Response(
            {"error": "Staff not found"},
            status=404
        )

    staff.delete()

    return Response({
        "message": "Staff deleted"
    })

    # ---------------- CREATE RAZORPAY ORDER ----------------

@api_view(['POST'])
def create_razorpay_order(request):

    import razorpay
    from django.conf import settings

    amount = request.data.get("amount")       # e.g. 250.00
    order_id = request.data.get("order_id")   # your Django order ID

    client = razorpay.Client(
        auth=(settings.RAZORPAY_KEY_ID, settings.RAZORPAY_KEY_SECRET)
    )

    amount_paise = int(float(amount) * 100)   # Razorpay needs paise

    razorpay_order = client.order.create({
        "amount": amount_paise,
        "currency": "INR",
        "receipt": f"order_{order_id}",
        "payment_capture": 1
    })

    return Response({
        "razorpay_order_id": razorpay_order['id'],
        "amount": amount_paise,
        "currency": "INR",
        "key_id": settings.RAZORPAY_KEY_ID,
    })


# ---------------- VERIFY PAYMENT ----------------

@api_view(['POST'])
def verify_payment(request):

    import razorpay
    import hmac
    import hashlib
    from django.conf import settings

    razorpay_order_id   = request.data.get("razorpay_order_id")
    razorpay_payment_id = request.data.get("razorpay_payment_id")
    razorpay_signature  = request.data.get("razorpay_signature")
    order_id            = request.data.get("order_id")

    # Verify signature
    body = f"{razorpay_order_id}|{razorpay_payment_id}"

    expected_signature = hmac.new(
        settings.RAZORPAY_KEY_SECRET.encode(),
        body.encode(),
        hashlib.sha256
    ).hexdigest()

    if expected_signature == razorpay_signature:

        # Mark order as paid
        order = Order.objects.get(id=order_id)
        order.payment_status = "paid"
        order.razorpay_payment_id = razorpay_payment_id
        order.save()

        return Response({
            "success": True,
            "message": "Payment verified"
        })

    else:

        return Response({
            "success": False,
            "message": "Invalid signature"
        }, status=400)