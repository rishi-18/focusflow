# FocusFlow - System Architecture

FocusFlow is designed with a modern monorepo structure separating the mobile client (`/mobile`) and the backend API (`/backend`).

## System Architecture Diagram

```mermaid
flowchart TD
    subgraph Mobile [Flutter Client]
        UI[Presentation Layer - UI / Widgets]
        Riverpod[State Management - Riverpod Providers]
        Domain[Domain Layer - Entities & Use Cases]
        Data[Data Layer - Repositories & API Client]
        Cache[Local Persistence - Cache / Prefs]
        
        UI --> Riverpod
        Riverpod --> Domain
        Domain --> Data
        Data --> Cache
    end

    subgraph Backend [FastAPI Backend]
        API[API Endpoints / Controllers]
        Auth[JWT Auth Middleware]
        Services[Business Logic / Services]
        Scheduler[Adaptive Scheduling Engine]
        AI[AI Service Abstraction]
        DB_ORM[SQLAlchemy Async ORM]

        API --> Auth
        Auth --> Services
        Services --> Scheduler
        Services --> AI
        Services --> DB_ORM
    end

    Data -- HTTP / JSON REST API --> API
    DB_ORM -- Async Driver --> Postgres[(PostgreSQL Database)]
```

## Architectural Design Principles

1. **Feature-Oriented Clean Architecture**: Mobile features (`auth`, `tasks`, `planner`, `focus`, `analytics`) maintain independent data, domain, and presentation layers.
2. **Deterministic Scheduling Engine**: Core time-blocking and adaptive rescheduling algorithms operate without dependency on external AI services.
3. **AI Service Abstraction**: LLM integrations are decoupled through standard interfaces (`AIService`), enforcing Pydantic schema validation on output.
4. **Non-Blocking Async Backend**: FastAPI async request handling backed by PostgreSQL with SQLAlchemy 2.0 Async Session management.
