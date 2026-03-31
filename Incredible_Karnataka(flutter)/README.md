# Incredible Karnataka

A comprehensive exploration platform for Karnataka's tourism, featuring a Flutter frontend, Node.js backend, and a FastAPI-powered video streaming service.

> [!NOTE]
> **Project Status:** UI changes completed. Backend is still in active development.

## Project Structure

- **Frontend:** Flutter application (root directory).
- **Primary Backend:** Node.js/Express service for core features (`backend/`).
- **Video Backend:** FastAPI service for high-performance video streaming (`video_backend/`).

---

## Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install)
- [Node.js](https://nodejs.org/en/download/) (v16+)
- [Python 3.9+](https://www.python.org/downloads/)
- [Firebase account](https://console.firebase.google.com/) with a project set up.

---

## Getting Started

### 1. Backend Setup (Node.js)

1. Navigate to the backend directory:
   ```bash
   cd backend
   ```
2. Install dependencies:
   ```bash
   npm install
   ```
3. **Configuration:**
   - Place your Firebase `serviceAccountKey.json` in `backend/config/`.
   - Create a `.env` file with necessary keys (JWT_SECRET, Mongo/Firebase URI, etc.).
4. Start the server:
   ```bash
   node index.js
   ```

### 2. Video Backend Setup (FastAPI)

1. Navigate to the video backend directory:
   ```bash
   cd video_backend
   ```
2. Create and activate a virtual environment (optional but recommended):
   ```bash
   python -m venv venv
   source venv/bin/activate  # On Windows: venv\Scripts\activate
   ```
3. Install dependencies:
   ```bash
   pip install -r requirements.txt
   ```
4. **Configuration:**
   - Ensure `backend/config/serviceAccountKey.json` is present (it is referenced relatively).
   - Set `JWT_SECRET` in your environment.
5. Start the API:
   ```bash
   uvicorn main:app --reload
   ```

### 3. Frontend Setup (Flutter)

1. Open the project in your IDE or terminal.
2. Fetch dependencies:
   ```bash
   flutter pub get
   ```
3. Run the application:
   ```bash
   flutter run
   ```

---

## Development Notes

- **Authentication:** Both backends share the same JWT logic.
- **Video Processing:** Currently supports direct HTTP Range requests for seamless streaming.
- **Database:** Uses Firebase Firestore for data persistence.
