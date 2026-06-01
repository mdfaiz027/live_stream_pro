import requests
from requests.auth import HTTPBasicAuth

class AgoraMediaPushService:
    def __init__(self, app_id, customer_id, customer_secret, region=None):
        self.app_id = app_id
        # Agora Media Push REST API base URL.
        # Most Agora REST APIs use https://api.agora.io/v1/projects/{app_id}
        # If region is needed, it might be used as a prefix or different domain,
        # but common practice for this API is v1 directly.
        if region:
            self.base_url = f"https://api.agora.io/{region}/v1/projects/{app_id}/rtmp-converters"
        else:
            self.base_url = f"https://api.agora.io/v1/projects/{app_id}/rtmp-converters"
        self.auth = HTTPBasicAuth(customer_id, customer_secret)

    def start(self, channel_name, rtmp_url, host_uid):
        """
        Creates a converter task to push stream to CDN.
        Using rawOptions (non-transcoding) for pass-through.
        """
        payload = {
            "converter": {
                "name": f"push_{channel_name}",
                "rtmpUrl": rtmp_url,
                "rawOptions": {
                    "rtcChannel": channel_name,
                    "rtcStreamUid": host_uid
                }
            }
        }
        response = requests.post(self.base_url, json=payload, auth=self.auth)
        if response.status_code not in [200, 201]:
            try:
                error_detail = response.json()
                message = error_detail.get('message') or error_detail.get('msg') or response.text
                raise Exception(f"Agora Error {response.status_code}: {message}")
            except ValueError:
                raise Exception(f"Agora Error {response.status_code}: {response.text}")

        # The API returns the converter object
        return response.json().get("converter", {}).get("id")

    def stop(self, converter_id):
        """Deletes the converter task."""
        url = f"{self.base_url}/{converter_id}"
        response = requests.delete(url, auth=self.auth)
        if response.status_code not in [200, 201, 204]:
            try:
                error_detail = response.json()
                message = error_detail.get('message') or error_detail.get('msg') or response.text
                raise Exception(f"Agora Error {response.status_code}: {message}")
            except ValueError:
                raise Exception(f"Agora Error {response.status_code}: {response.text}")
        return response.json() if response.status_code != 204 else {}

    def query(self, converter_id):
        """Queries the status of the converter task."""
        url = f"{self.base_url}/{converter_id}"
        response = requests.get(url, auth=self.auth)
        if response.status_code not in [200, 201]:
            try:
                error_detail = response.json()
                message = error_detail.get('message') or error_detail.get('msg') or response.text
                raise Exception(f"Agora Error {response.status_code}: {message}")
            except ValueError:
                raise Exception(f"Agora Error {response.status_code}: {response.text}")
        return response.json()
