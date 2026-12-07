"""Firebase Cloud Messaging implementation of INotificationProvider (Task-3.8). The only module importing
firebase_admin.messaging. Uses the same service account as sign-in; no extra secret."""

import asyncio

from firebase_admin import exceptions, messaging

from app.adapters.firebase_identity import _app
from app.adapters.ports import PushFailed, PushTokenInvalid

CHANNEL = "smartride_alerts"  # high-importance Android channel created by the app at start


class FcmPushProvider:
    async def send(self, token: str, title: str, body: str, data: dict[str, str]) -> None:
        msg = messaging.Message(
            token=token,
            notification=messaging.Notification(title=title, body=body),
            data={k: str(v) for k, v in data.items()},
            android=messaging.AndroidConfig(
                priority="high", notification=messaging.AndroidNotification(channel_id=CHANNEL)),
        )
        try:
            await asyncio.to_thread(messaging.send, msg, app=_app())
        except (messaging.UnregisteredError, messaging.SenderIdMismatchError) as exc:
            raise PushTokenInvalid(str(exc)) from exc
        except exceptions.InvalidArgumentError as exc:
            # A malformed token is permanent; any other bad argument is a bug worth retrying visibly.
            if "registration token" in str(exc).lower():
                raise PushTokenInvalid(str(exc)) from exc
            raise PushFailed(str(exc)) from exc
        except (exceptions.FirebaseError, OSError) as exc:
            raise PushFailed(str(exc)) from exc
