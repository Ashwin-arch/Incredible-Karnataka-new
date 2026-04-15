import os
import json
from datetime import datetime
from pathlib import Path
from fastapi import FastAPI, File, UploadFile, HTTPException, Request, Form, Header, Depends
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import StreamingResponse, FileResponse
import aiofiles
import uuid
import jwt
import firebase_admin
from firebase_admin import credentials, firestore

# Initialize Firebase Admin
try:
    cred = credentials.Certificate("../backend/config/serviceAccountKey.json")
    firebase_admin.initialize_app(cred)
    db = firestore.client()
except Exception as e:
    print(f"Warning: Firebase Admin initialization failed: {e}")
    db = None

app = FastAPI(title="Video Upload & Streaming API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

UPLOAD_DIR = Path("uploads")
VIDEOS_DIR = UPLOAD_DIR / "videos"
THUMBNAILS_DIR = UPLOAD_DIR / "thumbnails"

VIDEOS_DIR.mkdir(parents=True, exist_ok=True)
THUMBNAILS_DIR.mkdir(parents=True, exist_ok=True)

JWT_SECRET = os.getenv("JWT_SECRET", "KARNATAKA_TOURISM_SECRET_2026")

def verify_token(authorization: str):
    if not authorization or not authorization.startswith("Bearer "):
        raise HTTPException(status_code=401, detail="No token, authorization denied")
    
    token = authorization.split(" ")[1]
    try:
        decoded = jwt.decode(token, JWT_SECRET, algorithms=["HS256"])
        return decoded
    except Exception as e:
        raise HTTPException(status_code=401, detail="Token is not valid")

@app.post("/upload")
async def upload_video(
    title: str = Form("Untitled Video"),
    description: str = Form(""),
    tags: str = Form(""),
    author: str = Form("Local Explorer"),
    category: str = Form("Miscellaneous"),
    video: UploadFile = File(...),
    thumbnail: UploadFile = File(None),
    authorization: str = Header(None)
):
    user = verify_token(authorization)
    user_id = user.get("id", "anonymous")
    
    # Save Video
    if not video.filename:
        raise HTTPException(status_code=400, detail="Video file required")
        
    video_uid = str(uuid.uuid4())
    v_filename = f"{video_uid}_{video.filename.replace(' ', '_')}"
    v_path = VIDEOS_DIR / v_filename
    
    async with aiofiles.open(v_path, "wb") as buffer:
        while True:
            chunk = await video.read(1024 * 1024)
            if not chunk:
                break
            await buffer.write(chunk)
            
    # Save Thumbnail
    t_url = ""
    if thumbnail and thumbnail.filename:
        t_filename = f"{video_uid}_{thumbnail.filename.replace(' ', '_')}"
        t_path = THUMBNAILS_DIR / t_filename
        async with aiofiles.open(t_path, "wb") as buffer:
            while True:
                chunk = await thumbnail.read(1024 * 1024)
                if not chunk:
                    break
                await buffer.write(chunk)
        t_url = f"http://127.0.0.1:8000/thumbnail/{t_filename}"

    # Insert Document to Firebase Firestore
    video_url = f"http://127.0.0.1:8000/video/{v_filename}"
    
    new_video = {
        "title": title,
        "description": description,
        "category": category,
        "tags": tags,
        "videoUrl": video_url,
        "status": "READY", # bypasses HLS transcoding req since it's mp4 direct HTTP Range streamed
        "thumbnailUrl": t_url,
        "uploaderId": user_id,
        "views": 0,
        "likes": [],
        "createdAt": datetime.utcnow().isoformat() + "Z"
    }
    
    doc_id = video_uid
    if db:
        doc_ref = db.collection(u'videos').add(new_video)
        doc_id = doc_ref[1].id
        new_video["id"] = doc_id
    
    return {
        "message": "Video upload accepted and is ready.",
        "video": new_video
    }

def send_bytes_range_requests(file_obj, start: int, end: int, chunk_size: int = 1024 * 1024):
    """Send a file in chunks using Range Requests specification RFC7233"""
    with file_obj as f:
        f.seek(start)
        while (pos := f.tell()) <= end:
            read_size = min(chunk_size, end + 1 - pos)
            chunk = f.read(read_size)
            if not chunk:
                break
            yield chunk

@app.api_route("/video/{filename}", methods=["GET", "HEAD"])
async def get_video(filename: str, request: Request):
    file_path = VIDEOS_DIR / filename
    if not file_path.is_file():
        raise HTTPException(status_code=404, detail="Video not found")
        
    file_size = file_path.stat().st_size
    
    if request.method == "HEAD":
        return Response(
            headers={
                "Accept-Ranges": "bytes",
                "Content-Length": str(file_size),
                "Content-Type": "video/mp4",
            }
        )

    range_header = request.headers.get("range")
    if range_header:
        try:
            match = range_header.replace("bytes=", "").split("-")
            start = int(match[0]) if match[0] else 0
            end = int(match[1]) if len(match) > 1 and match[1] else file_size - 1
        except Exception:
            raise HTTPException(status_code=400, detail="Invalid Range header")
            
        if start >= file_size:
            return Response(status_code=416)
        if end >= file_size:
            end = file_size - 1
            
        chunk_size = (end - start) + 1
        headers = {
            "Content-Range": f"bytes {start}-{end}/{file_size}",
            "Accept-Ranges": "bytes",
            "Content-Length": str(chunk_size),
            "Content-Type": "video/mp4",
        }
        return StreamingResponse(
            send_bytes_range_requests(open(file_path, "rb"), start, end),
            headers=headers,
            status_code=206,
        )
    else:
        headers = {
            "Accept-Ranges": "bytes",
            "Content-Length": str(file_size),
            "Content-Type": "video/mp4",
        }
        return StreamingResponse(
            send_bytes_range_requests(open(file_path, "rb"), 0, file_size - 1),
            headers=headers,
            status_code=200,
        )

@app.get("/thumbnail/{filename}")
async def get_thumbnail(filename: str):
    file_path = THUMBNAILS_DIR / filename
    if not file_path.is_file():
        raise HTTPException(status_code=404, detail="Thumbnail not found")
    return FileResponse(file_path)

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
