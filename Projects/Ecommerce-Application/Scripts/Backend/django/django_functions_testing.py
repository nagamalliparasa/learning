import django
import pkgutil

for module in pkgutil.walk_packages(
    django.__path__,
    django.__name__ + "."
):
    print(module.name)