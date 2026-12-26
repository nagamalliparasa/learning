import os
import environ
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent
print(BASE_DIR)


env = environ.Env(
    DEBUG=(bool, False)
)

environ.Env.read_env(BASE_DIR / ".env")

SECRET_KEY = env("SECRET_KEY")
print(SECRET_KEY)
DEBUG = env("DEBUG")
print(DEBUG)
