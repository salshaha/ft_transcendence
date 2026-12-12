
import os

from app import create_app
from app.extensions import socketio


app = create_app()


if __name__ == "__main__":
    ssl_cert = os.environ.get(
        "TLS_CERT_FILE",
        "/etc/backend/certs/backend.pem"
    )

    ssl_key = os.environ.get(
        "TLS_KEY_FILE",
        "/etc/backend/certs/backend-key.pem"
    )

    socketio.run(
        app,
        host="0.0.0.0",
        port=5000,
        debug=app.config.get("DEBUG", False),
        allow_unsafe_werkzeug=True,
        ssl_context=(ssl_cert, ssl_key),
    )
