
from django.db import transaction
from rest_framework import generics
from rest_framework.permissions import AllowAny, IsAuthenticated
from rest_framework.response import Response
from rest_framework.views import APIView
from rest_framework_simplejwt.views import TokenObtainPairView
from rest_framework_simplejwt.tokens import RefreshToken
from rest_framework_simplejwt.token_blacklist.models import (
    BlacklistedToken
)

from apps.accounts.models import User, UserRole
from apps.accounts.serializers import (
    RegisterSerializer,
    LoginTokenSerializer
)


class RegisterView(generics.CreateAPIView):

    serializer_class = RegisterSerializer
    permission_classes = [AllowAny]


class LoginView(TokenObtainPairView):

    serializer_class = LoginTokenSerializer
    permission_classes = [AllowAny]


class ProfileView(APIView):

    permission_classes = [IsAuthenticated]

    def get(self, request):

        user = request.user

        roles = UserRole.objects.filter(
            user_id=user.user_id,
            is_deleted=False,
            role__is_deleted=False
        ).values_list(
            "role__role_name",
            flat=True
        )

        return Response({
            "user_id": user.user_id,
            "email": user.email,
            "phone": user.phone,
            "email_verified": user.is_email_verified,
            "roles": list(roles)
        })


class LogoutView(APIView):

    permission_classes = [IsAuthenticated]

    def post(self, request):

        refresh_token = request.data.get("refresh")

        if not refresh_token:
            return Response(
                {"detail": "Refresh token is required."},
                status=400
            )

        try:
            token = RefreshToken(refresh_token)

            if str(token["user_id"]) != str(request.user.user_id):
                return Response(
                    {"detail": "Invalid refresh token."},
                    status=400
                )

            token.blacklist()

            return Response(
                {"detail": "Logged out successfully."},
                status=200
            )

        except Exception:
            return Response(
                {"detail": "Invalid or expired refresh token."},
                status=400
            )
