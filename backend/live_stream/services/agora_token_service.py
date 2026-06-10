import time
from agora_token_builder import RtcTokenBuilder

class AgoraTokenService:
    @staticmethod
    def generate_rtc_token(app_id, app_certificate, channel_name, uid, role=1):
        """
        role: 1 for Broadcaster, 2 for Subscriber
        """
        expiration_time_in_seconds = 3600
        current_timestamp = int(time.time())
        privilege_expired_ts = current_timestamp + expiration_time_in_seconds

        token = RtcTokenBuilder.buildTokenWithUid(
            app_id,
            app_certificate,
            channel_name,
            uid,
            role,
            privilege_expired_ts
        )
        return token
