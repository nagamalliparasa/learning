
from rest_framework_simplejwt.authentication import JWTAuthentication
from rest_framework_simplejwt.exceptions import AuthenticationFailed
from rest_framework_simplejwt.settings import api_settings

from apps.accounts.models import User


class ShopSphereJWTAuthentication(JWTAuthentication):

    def get_user(self, validated_token):

        user_id = validated_token.get(
            api_settings.USER_ID_CLAIM
        )

        if user_id is None:
            raise AuthenticationFailed(
                "Token does not contain a user ID."
            )

        try:
            user = User.objects.get(
                user_id=user_id,
                is_deleted=False
            )
        except User.DoesNotExist:
            raise AuthenticationFailed(
                "User does not exist."
            )

        if not user.is_active:
            raise AuthenticationFailed(
                "User account is inactive."
            )

        return user
