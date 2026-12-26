
from rest_framework.permissions import BasePermission

from apps.accounts.models import UserRole


class HasRole(BasePermission):

    allowed_roles = []

    def has_permission(self, request, view):

        user = request.user

        if not user or not user.is_authenticated:
            return False

        if not user.is_active:
            return False

        return UserRole.objects.filter(
            user_id=user.user_id,
            role__role_name__in=self.allowed_roles,
            role__is_deleted=False,
            is_deleted=False
        ).exists()


class IsCustomer(HasRole):
    allowed_roles = ["CUSTOMER"]


class IsSeller(HasRole):
    allowed_roles = ["SELLER"]


class IsAdmin(HasRole):
    allowed_roles = ["ADMIN"]


class IsSellerOrAdmin(HasRole):
    allowed_roles = ["SELLER", "ADMIN"]
