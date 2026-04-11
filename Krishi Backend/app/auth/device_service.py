from uuid import uuid4
from fastapi import Request


# =====================================================
# GENERATE DEVICE ID
# =====================================================

def generate_device_id():
    """
    Create unique device id
    Used when client does not send one
    """
    return str(uuid4())


# =====================================================
# GET DEVICE FROM REQUEST
# =====================================================

def get_device_id(request: Request) -> str:
    """
    Extract device id from headers
    Flutter will send:
    device-id: XXXXX
    """

    device_id = request.headers.get("device-id")

    if not device_id:
        device_id = generate_device_id()

    return device_id