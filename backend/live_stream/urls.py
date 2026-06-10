from django.urls import path
from .views import StartMediaPushView, StopMediaPushView, StreamStatusView, GenerateTokenView

urlpatterns = [
    path('token', GenerateTokenView.as_view(), name='generate-token'),
    path('start-stream', StartMediaPushView.as_view(), name='start-media-push'),
    path('stop-stream', StopMediaPushView.as_view(), name='stop-media-push'),
    path('status/<str:channel_name>', StreamStatusView.as_view(), name='stream-status'),
]
