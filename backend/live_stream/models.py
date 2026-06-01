from django.db import models

class ActiveStream(models.Model):
    channel_name = models.CharField(max_length=255, unique=True)
    converter_id = models.CharField(max_length=255)
    platform = models.CharField(max_length=50)
    created_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"{self.channel_name} - {self.platform}"
