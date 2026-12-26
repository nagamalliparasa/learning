
from django.contrib.auth.hashers import make_password
from django.contrib.auth.password_validation import validate_password
from django.db import transaction
from rest_framework import serializers
from rest_framework_simplejwt.serializers import (
    TokenObtainPairSerializer
)

from apps.accounts.models import User, Role, UserRole


class RegisterSerializer(serializers.Serializer):

    email = serializers.EmailField()
    password = serializers.CharField(
        write_only=True,
        min_length=8
    )
    phone = serializers.CharField(
        max_length=20,
        required=False,
        allow_blank=True
    )

    def validate_email(self, value):
        
        value = value.strip().lower()

        if User.objects.filter(
            email__iexact=value,
            is_deleted=False
        ).exists():
            raise serializers.ValidationError(
                "Email is already registered."
            )

        return value

    def validate_password(self, value):
        validate_password(value)
        return value

    @transaction.atomic
    def create(self, validated_data):

        customer_role = Role.objects.get(
            role_name="CUSTOMER",
            is_deleted=False
        )

        user = User.objects.create(
            email=validated_data["email"],
            password_hash=make_password(
                validated_data["password"]
            ),
            phone=validated_data.get("phone") or None,
            is_email_verified=False,
            account_status_id=1,
            is_deleted=False
        )

        UserRole.objects.create(
            user=user,
            role=customer_role,
            is_deleted=False
        )

        return user


class LoginTokenSerializer(TokenObtainPairSerializer):

    username_field = "email"
