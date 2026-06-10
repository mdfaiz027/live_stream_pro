from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status
from django.conf import settings
from .services.agora_media_push_service import AgoraMediaPushService
from .services.agora_token_service import AgoraTokenService
from .models import ActiveStream

class GenerateTokenView(APIView):
    def get(self, request):
        channel_name = request.query_params.get('channel_name')
        uid = request.query_params.get('uid', 0)

        if not channel_name:
            return Response({"error": "channel_name is required"}, status=status.HTTP_400_BAD_REQUEST)

        if not settings.AGORA_APP_CERTIFICATE:
            return Response({"token": ""}, status=status.HTTP_200_OK)

        try:
            token = AgoraTokenService.generate_rtc_token(
                settings.AGORA_APP_ID,
                settings.AGORA_APP_CERTIFICATE,
                channel_name,
                int(uid)
            )
            return Response({"token": token}, status=status.HTTP_200_OK)
        except Exception as e:
            return Response({"error": str(e)}, status=status.HTTP_500_INTERNAL_SERVER_ERROR)

class StartMediaPushView(APIView):
    def post(self, request):
        channel_name = request.data.get('channel_name')
        rtmp_url = request.data.get('rtmp_url')
        uid = request.data.get('uid')

        if not channel_name or not rtmp_url or uid is None:
            return Response({"error": "channel_name, rtmp_url, and uid are required"}, status=status.HTTP_400_BAD_REQUEST)

        service = AgoraMediaPushService(
            settings.AGORA_APP_ID,
            settings.AGORA_CUSTOMER_ID,
            settings.AGORA_CUSTOMER_SECRET
        )

        try:
            # use the actual host uid from the client
            converter_id = service.start(channel_name, rtmp_url, host_uid=int(uid))

            # Store the stream info to stop it later
            ActiveStream.objects.update_or_create(
                channel_name=channel_name,
                defaults={'converter_id': converter_id, 'platform': 'external'}
            )

            return Response({
                "message": "Media push started",
                "converter_id": converter_id
            }, status=status.HTTP_200_OK)
        except Exception as e:
            return Response({"error": str(e)}, status=status.HTTP_500_INTERNAL_SERVER_ERROR)

class StopMediaPushView(APIView):
    def post(self, request):
        channel_name = request.data.get('channel_name')

        try:
            stream = ActiveStream.objects.get(channel_name=channel_name)
            service = AgoraMediaPushService(
                settings.AGORA_APP_ID,
                settings.AGORA_CUSTOMER_ID,
                settings.AGORA_CUSTOMER_SECRET
            )
            service.stop(stream.converter_id)
            stream.delete()
            return Response({"message": "Media push stopped"}, status=status.HTTP_200_OK)
        except ActiveStream.DoesNotExist:
            return Response({"error": "No active stream found for this channel"}, status=status.HTTP_404_NOT_FOUND)
        except Exception as e:
            return Response({"error": str(e)}, status=status.HTTP_500_INTERNAL_SERVER_ERROR)

class StreamStatusView(APIView):
    def get(self, request, channel_name):
        try:
            stream = ActiveStream.objects.get(channel_name=channel_name)
            service = AgoraMediaPushService(
                settings.AGORA_APP_ID,
                settings.AGORA_CUSTOMER_ID,
                settings.AGORA_CUSTOMER_SECRET
            )
            status_info = service.query(stream.converter_id)

            # Map Agora status to UI status
            # Status can be: 'connecting', 'connected', 'failed', 'stopping'
            agora_status = status_info.get("converter", {}).get("status", "idle")

            return Response({"status": agora_status}, status=status.HTTP_200_OK)

        except ActiveStream.DoesNotExist:
            return Response({"status": "idle"}, status=status.HTTP_200_OK)
        except Exception as e:
            if "404" in str(e):
                return Response({"status": "idle"}, status=status.HTTP_200_OK)
            return Response({"error": str(e)}, status=status.HTTP_500_INTERNAL_SERVER_ERROR)
