"""Pre-signed object URLs of the local storage adapter (Task-2.2; project profile sections 7, 9, 12).

No session or bearer token: the signed token in the path is the authority, as with S3/R2 pre-signed URLs. A PUT
must carry the content type it was signed for; a GET serves the object with no caching.
"""

from fastapi import APIRouter, Depends, Request, Response

from app.adapters.local_storage import StorageTokenInvalid
from app.api.deps import get_storage, request_id
from app.core.envelope import AppError, ErrorCode, success_body

router = APIRouter(prefix="/storage", tags=["storage"])
MAX_UPLOAD = 15 * 1024 * 1024  # project profile section 9


def _grant(storage, token: str, op: str):
    try:
        g = storage.grant(token)
    except (StorageTokenInvalid, ValueError):
        raise AppError(ErrorCode.FORBIDDEN, "This link has expired or is not valid.") from None
    if g.op != op:
        raise AppError(ErrorCode.FORBIDDEN, "This link has expired or is not valid.")
    return g


@router.put("/{token}", include_in_schema=False)
async def put_object(token: str, request: Request, storage=Depends(get_storage)):
    g = _grant(storage, token, "put")
    if (request.headers.get("content-type") or "").split(";")[0].strip() != g.content_type:
        raise AppError(ErrorCode.VALIDATION_ERROR, "Content type does not match the upload link.",
                       {"expected": g.content_type})
    data = bytearray()
    async for chunk in request.stream():
        data += chunk
        if len(data) > MAX_UPLOAD:
            raise AppError(ErrorCode.VALIDATION_ERROR, "File is too large.", {"max_bytes": MAX_UPLOAD})
    if not data:
        raise AppError(ErrorCode.VALIDATION_ERROR, "Empty upload.")
    storage.write(g.key, bytes(data))
    return success_body({"stored": True, "size_bytes": len(data)}, request_id(request))


@router.get("/{token}", include_in_schema=False)
async def get_object(token: str, storage=Depends(get_storage)):
    g = _grant(storage, token, "get")
    data = storage.read(g.key)
    if data is None:
        raise AppError(ErrorCode.NOT_FOUND, "Not found.")
    ext = g.key.rsplit(".", 1)[-1]
    media = {"jpg": "image/jpeg", "png": "image/png", "webp": "image/webp", "pdf": "application/pdf"}.get(ext,
                                                                                                     "application/octet-stream")
    return Response(data, media_type=media, headers={"Cache-Control": "no-store, private",
                                                     "X-Content-Type-Options": "nosniff"})
