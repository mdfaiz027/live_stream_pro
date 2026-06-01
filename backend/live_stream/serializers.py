from rest_framework import serializers
from .models import ActiveStream

class ActiveStreamSerializer(serializers.ModelSerializer):
    class Meta:
        model = ActiveStream
        fields = '__all__'

class StartStreamRequestSerializer(serializers.Serializer):
    channel_name = serializers.CharField(max_length=255)
    rtmp_url = serializers.URLField()
