
from django.contrib.auth.backends import BaseBackend
from django.contrib.auth.hashers import check_password

from apps.accounts.models import User


class EmailAuthenticationBackend(BaseBackend):

    def authenticate(
        self,
        request,
        username=None,
        password=None,
        email=None,
        **kwargs
    ):
        email = email or username

        if not email or not password:
            return None

        try:
            user = User.objects.get(
                email__iexact=email,
                is_deleted=False
            )
        except User.DoesNotExist:
            return None

        if not user.is_active:
            return None

        if not check_password(password, user.password_hash):
            return None

        return user

    def get_user(self, user_id):
        try:
            user = User.objects.get(
                user_id=user_id,
                is_deleted=False
            )
            return user if user.is_active else None
        except User.DoesNotExist:
            return None
