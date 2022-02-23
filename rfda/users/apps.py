from django.apps import AppConfig
from django.utils.translation import gettext_lazy as _


class UsersConfig(AppConfig):
    name = "rfda.users"
    verbose_name = _("Users")

    def ready(self):
        try:
            import rfda.users.signals  # noqa F401
        except ImportError:
            pass
