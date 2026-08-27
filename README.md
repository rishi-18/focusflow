# FocusFlow — AI-Powered Study Planning & Task Scheduling Engine

FocusFlow is an AI-powered study-planning and task management mobile application built for university students. It combines task management with an **adaptive scheduling engine** that dynamically plans daily study sessions based on priority, deadline urgency, difficulty, estimated vs remaining effort, and past completion rates.

---

## 🌟 Key Features

- 🎯 **Smart Adaptive Scheduling Engine**: Automatically creates realistic time-blocked study schedules and dynamically reschedules uncompleted session work.
- 🤖 **AI Study Assistant**: Converts natural language requests into structured tasks and breaks complex study goals into actionable subtasks.
- ⏱️ **Focus Timer (Pomodoro / Custom)**: Track real-time study sessions with automatic backend synchronization.
- 📊 **Academic Analytics**: Measure completed tasks, focus hours, completion rates, and subject-wise effort distribution.
- 🔒 **Clean Authentication**: Secure JWT-based access with encrypted token persistence.
- 📱 **Modern Material 3 UI**: Polished Flutter client supporting clean dark/light themes and responsive bottom navigation.

---

## 📐 Architecture

FocusFlow follows **Feature-Oriented Clean Architecture** on the mobile client and a clean layered service architecture on the backend.

```text
focusflow/
├── mobile/                 # Flutter mobile client (Clean Architecture)
│   ├── lib/
│   │   ├── core/           # Shared components, theme, router, network client
│   │   └── features/       # Feature modules (auth, tasks, planner, focus, analytics)
│   └── test/
├── backend/                # FastAPI backend API
│   ├── app/
│   │   ├── api/            # API endpoints & routing
│   │   ├── core/           # Configuration & security
│   │   ├── db/             # SQLAlchemy async engine & models
│   │   ├── services/       # Core business logic & scheduler engine
│   │   └── ai/             # AI service provider abstraction
│   └── tests/
├── docs/                   # Architecture documentation
├── docker-compose.yml      # Local development container orchestration
└── README.md
```

---

## 🚀 Quick Start (Local Setup)

### Prerequisites
- Python 3.11+
- Flutter SDK 3.x
- Docker & Docker Compose

### 1. Backend Setup with Docker
```bash
# Start PostgreSQL database and FastAPI backend
docker-compose up -d
```
The API documentation will be accessible at: `http://localhost:8000/docs`

### 2. Backend Manual Setup (Alternative)
```bash
cd backend
python -m venv .venv
# On Windows: .venv\Scripts\activate | On macOS/Linux: source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
uvicorn app.main:app --reload --port 8000
```

### 3. Flutter Client Setup
```bash
cd mobile
flutter pub get
flutter run
```

---

## 🧪 Testing

### Running Backend Tests
```bash
cd backend
pytest
```

### Running Flutter Tests
```bash
cd mobile
flutter test
```

---

## 📄 License
MIT License.
