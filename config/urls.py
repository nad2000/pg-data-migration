from django.conf import settings
from django.conf.urls.static import static
from django.contrib import admin
from django.contrib.auth import views as auth_views
from django.contrib.staticfiles.storage import staticfiles_storage
from django.http import HttpResponse
from django.shortcuts import redirect
from django.urls import include, path
from django.views import defaults as default_views
from django.views.decorators.cache import cache_page
from django.views.generic import TemplateView
from django.views.generic.base import RedirectView
from drf_spectacular.views import SpectacularAPIView, SpectacularSwaggerView
from rest_framework.authtoken.views import obtain_auth_token


def favicon(request):
    return redirect(staticfiles_storage.url("favicon.ico"), permanent=True)


urlpatterns = [
    # path("", TemplateView.as_view(template_name="pages/home.html"), name="home"),
    path("", RedirectView.as_view(url="rfda/admin/", permanent=False)),
    path(
        "robots.txt",
        cache_page(None)(
            lambda *args, **kwargs: HttpResponse(
                "User-agent: *\nDisallow: /", content_type="text/plain"
            )
        ),
    ),
    path("favicon.ico", favicon),
    path("rfda/", include([
            path("", RedirectView.as_view(url="admin/", permanent=False), name="home"),
            path("about/", TemplateView.as_view(template_name="pages/about.html"), name="about"),
            # Django Admin, use {% url 'admin:index' %}
            path("admin/", admin.site.urls),
            # User management
            path("users/", include("rfda.users.urls", namespace="users")),
            path("accounts/", include("allauth.urls")),
            # Your stuff: custom urls includes go here
            path("pages/", include("django.contrib.flatpages.urls")),
            path(
                "password_reset/",
                auth_views.PasswordResetView.as_view(),
                name="admin_password_reset",
            ),
            path(
                "password_reset/done/",
                auth_views.PasswordResetDoneView.as_view(),
                name="password_reset_done",
            ),
            path(
                "reset/<uidb64>/<token>/",
                auth_views.PasswordResetConfirmView.as_view(),
                name="password_reset_confirm",
            ),
            path(
                "reset/done/",
                auth_views.PasswordResetCompleteView.as_view(),
                name="password_reset_complete",
            ),
            path("explorer/", include("explorer.urls")),
            path(
                "robots.txt",
                cache_page(None)(
                    lambda *args, **kwargs: HttpResponse(
                        "User-agent: *\nDisallow: /", content_type="text/plain"
                    )
                ),
            ),
            path("favicon.ico", favicon),
        ])
    )
] + static(settings.MEDIA_URL, document_root=settings.MEDIA_ROOT)

# API URLS
# urlpatterns += [
#     # # API base url
#     # path("api/", include("config.api_router")),
#     # # DRF auth token
#     # path("auth-token/", obtain_auth_token),
#     # path("api/schema/", SpectacularAPIView.as_view(), name="api-schema"),
#     # path(
#     #     "api/docs/",
#     #     SpectacularSwaggerView.as_view(url_name="api-schema"),
#     #     name="api-docs",
#     # ),
# ]

if settings.DEBUG:
    # This allows the error pages to be debugged during development, just visit
    # these url in browser to see how these error pages look like.
    urlpatterns += [
        path(
            "400/",
            default_views.bad_request,
            kwargs={"exception": Exception("Bad Request!")},
        ),
        path(
            "403/",
            default_views.permission_denied,
            kwargs={"exception": Exception("Permission Denied")},
        ),
        path(
            "404/",
            default_views.page_not_found,
            kwargs={"exception": Exception("Page not Found")},
        ),
        path("500/", default_views.server_error),
    ]
    if "debug_toolbar" in settings.INSTALLED_APPS:
        import debug_toolbar

        urlpatterns = [path("__debug__/", include(debug_toolbar.urls))] + urlpatterns
