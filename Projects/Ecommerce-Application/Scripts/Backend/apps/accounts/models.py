
from django.db import models

class AccountStatus(models.Model):
    account_status_id = models.IntegerField(
        primary_key=True,
        db_column="AccountStatusId"
    )

    status_name = models.CharField(
        max_length=50,
        db_column="StatusName"
    )

    class Meta:
        managed = False
        db_table = "security.AccountStatuses"


class User(models.Model):
    USERNAME_FIELD = "email"

    user_id = models.BigIntegerField(
        primary_key=True,
        db_column="UserId"
    )
    email = models.EmailField(
        max_length=255,
        db_column="Email"
    )
    password_hash = models.CharField(
        max_length=255,
        db_column="PasswordHash"
    )
    phone = models.CharField(
        max_length=20,
        null=True,
        blank=True,
        db_column="Phone"
    )
    is_email_verified = models.BooleanField(
        db_column="IsEmailVerified"
    )
    account_status = models.ForeignKey(
        AccountStatus,
        on_delete=models.DO_NOTHING,
        db_column="AccountStatusId",
        related_name="users"
    )
    is_deleted = models.BooleanField(
        db_column="IsDeleted"
    )

    class Meta:
        managed = False
        db_table = "security.Users"

    @property
    def pk(self):
        return self.user_id

    @property
    def is_authenticated(self):
        return True

    @property
    def is_anonymous(self):
        return False

    @property
    def is_active(self):
        return (
            not self.is_deleted
            and self.account_status_id == 1
        )


class Role(models.Model):
    role_id = models.AutoField(
        primary_key=True,
        db_column="RoleId"
    )
    role_name = models.CharField(
        max_length=50,
        db_column="RoleName"
    )
    description = models.CharField(
        max_length=255,
        null=True,
        blank=True,
        db_column="Description"
    )
    is_deleted = models.BooleanField(
        db_column="IsDeleted"
    )

    class Meta:
        managed = False
        db_table = "security.Roles"


class UserRole(models.Model):
    user_role_id = models.BigAutoField(
        primary_key=True,
        db_column="UserRoleId"
    )
    user = models.ForeignKey(
        User,
        on_delete=models.DO_NOTHING,
        db_column="UserId"
    )
    role = models.ForeignKey(
        Role,
        on_delete=models.DO_NOTHING,
        db_column="RoleId"
    )
    is_deleted = models.BooleanField(
        db_column="IsDeleted"
    )

    class Meta:
        managed = False
        db_table = "security.UserRoles"
