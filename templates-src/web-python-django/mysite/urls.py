from django.http import HttpResponse, JsonResponse
from django.urls import path


def index(request):
    return HttpResponse("<h1>__TITLE__</h1><p>Django is running.</p>")


def health(request):
    return JsonResponse({"status": "ok"})


urlpatterns = [
    path("", index),
    path("health", health),
]
