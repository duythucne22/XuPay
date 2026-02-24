<p align="center">
  <img src="https://img.shields.io/badge/XUPay-FinTech%20Platform-blueviolet?style=for-the-badge&logo=cashapp&logoColor=white" alt="XUPay" />
</p>

<h1 align="center">💸 XUPay — Microservices FinTech Backend</h1>

<p align="center">
  A production-grade P2P payment platform built with <strong>Spring Boot 3.4</strong>, <strong>gRPC</strong>, and <strong>double-entry bookkeeping</strong> — designed for real-world financial transaction integrity.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Java-21-ED8B00?style=flat-square&logo=openjdk&logoColor=white" />
  <img src="https://img.shields.io/badge/Spring%20Boot-3.4.1-6DB33F?style=flat-square&logo=springboot&logoColor=white" />
  <img src="https://img.shields.io/badge/gRPC-Protobuf-244C5A?style=flat-square&logo=google&logoColor=white" />
  <img src="https://img.shields.io/badge/PostgreSQL-15-336791?style=flat-square&logo=postgresql&logoColor=white" />
  <img src="https://img.shields.io/badge/Redis-7-DC382D?style=flat-square&logo=redis&logoColor=white" />
  <img src="https://img.shields.io/badge/Docker-Compose-2496ED?style=flat-square&logo=docker&logoColor=white" />
  <img src="https://img.shields.io/badge/License-MIT-green?style=flat-square" />
</p>

---

## Table of Contents

- [Overview](#-overview)
- [Features](#-features)
- [Tech Stack](#-tech-stack)
- [Architecture](#-architecture)
- [Quick Start](#-quick-start)
- [Project Structure](#-project-structure)
- [Security](#-security)
- [Testing](#-testing)
- [API Reference](#-api-reference)
- [Database Design](#-database-design)
- [Design Patterns](#-design-patterns)
- [Contributing](#-contributing)
- [License](#-license)

---

## 🎯 Overview

**XUPay** is a microservices-based peer-to-peer payment platform that processes VND (Vietnamese Dong) transfers with enterprise-grade reliability. The backend enforces financial integrity through **double-entry bookkeeping**, **tiered KYC verification**, **real-time fraud detection**, and **idempotent transaction processing**.

### Why this project matters

- **Financial correctness** — Wallet balances are never stored; they're always derived from immutable ledger entries (CQRS-inspired)
- **Production patterns** — Idempotency, fraud scoring, gRPC inter-service auth, circuit-breaking, atomic UPSERT operations
- **Scalable from day one** — Stateless services, isolated databases, containerized infrastructure

---

## ✨ Features

| Feature | Description |
|---|---|
| **Double-Entry Ledger** | Every transfer creates balanced CREDIT/DEBIT entries. Wallet balance = `Σ(DEBIT) - Σ(CREDIT)` — no stale data, ever. |
| **12-Step Transfer Pipeline** | Idempotency check → fraud scoring → user validation (gRPC) → balance check → ledger write → cache response |
| **Tiered KYC System** | TIER_0 → TIER_3 with progressive transaction limits. Admin approval workflow with document verification |
| **Real-Time Fraud Engine** | Rule-based scoring: velocity limits, amount thresholds, pattern matching. Configurable via JSONB rules in PostgreSQL |
| **Two-Tier Idempotency** | Redis (24h TTL) → PostgreSQL fallback. Duplicate transfers return cached response instead of double-charging |
| **gRPC Inter-Service Communication** | Protobuf-defined contracts with JWT-authenticated interceptors between Payment → User service |
| **JWT Stateless Auth** | HS256 tokens with KYC tier claims, BCrypt(12) password hashing, role-based endpoint protection |

---

## 🛠 Tech Stack

### Backend

| Layer | Technology |
|---|---|
| Language | ![Java](https://img.shields.io/badge/Java_21-ED8B00?style=flat-square&logo=openjdk&logoColor=white) |
| Framework | ![Spring Boot](https://img.shields.io/badge/Spring_Boot_3.4.1-6DB33F?style=flat-square&logo=springboot&logoColor=white) Spring Security · Spring Data JPA |
| IPC | ![gRPC](https://img.shields.io/badge/gRPC-Protobuf_3.25-244C5A?style=flat-square&logo=google&logoColor=white) with `grpc-spring-boot-starter` 3.1.0 |
| Database | ![PostgreSQL](https://img.shields.io/badge/PostgreSQL_15-336791?style=flat-square&logo=postgresql&logoColor=white) × 2 isolated instances |
| Cache | ![Redis](https://img.shields.io/badge/Redis_7-DC382D?style=flat-square&logo=redis&logoColor=white) (idempotency cache, AOF persistence) |
| Migration | Flyway (Payment Service) · JPA ddl-auto (User Service) |
| Mapping | MapStruct 1.5.5 · Lombok |
| Auth | JJWT 0.12.5 (HS256) |
| Docs | Springdoc OpenAPI 2.6.0 (Swagger UI) |
| Build | Maven with Protobuf compiler plugin |

### Infrastructure

| Component | Configuration |
|---|---|
| Orchestration | Docker Compose with health checks and dependency ordering |
| Networking | Custom bridge network (`172.20.0.0/16`) with static IPs |
| DB Tuning | `shared_buffers=512MB`, `SERIALIZABLE` isolation for ledger DB |
| Message Queue | RabbitMQ 3.12 (provisioned for future async events) |

---

## 🏗 Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                        Clients                              │
│                  (REST API / Swagger UI)                    │
└──────────┬──────────────────────────────────┬───────────────┘
           │                                  │
           ▼                                  ▼
┌─────────────────────┐  gRPC (50053) ┌─────────────────────┐
│                     │◄──────────────│                     │
│    User Service     │               │  Payment Service    │
│    (Port 8081)      │               │   (Port 8082)       │
│                     │               │                     │
│  • Authentication   │  ValidateUser │  • P2P Transfers    │
│  • Profile/KYC      │  CheckLimit   │  • Wallet Mgmt      │
│  • Transaction      │  RecordTxn    │  • Fraud Detection  │
│    Limits           │  GetKycStatus │  • Idempotency      │
│  • Contact Mgmt     │               │  • Double-Entry     │
│                     │               │    Bookkeeping      │
└────────┬────────────┘               └──┬──────────┬───────┘
         │                               │          │
         ▼                               ▼          ▼
┌─────────────────┐           ┌──────────────┐ ┌─────────┐
│  PostgreSQL     │           │  PostgreSQL  │ │  Redis  │
│  user_db        │           │  payment_db  │ │  Cache  │
│  (Port 5432)    │           │  (Port 5433) │ │ (6379)  │
└─────────────────┘           └──────────────┘ └─────────┘
```

### Key Architecture Decisions

| Decision | Rationale |
|---|---|
| **Database-per-service** | Each microservice owns its data. No shared tables, no cross-DB joins |
| **gRPC for IPC** | Type-safe Protobuf contracts, ~10× faster than REST for internal calls |
| **Computed balances (CQRS-lite)** | Wallet balance derived from ledger entries at query time — eliminates race conditions |
| **SERIALIZABLE isolation** | Payment DB uses strictest isolation level for financial consistency |
| **Stateless JWT** | No server-side session store. Token contains KYC tier, enabling limit checks without DB roundtrip |

### Transfer Flow (12 Steps)

```mermaid
sequenceDiagram
    participant C as Client
    participant PS as Payment Service
    participant R as Redis
    participant US as User Service (gRPC)
    participant DB as Payment DB

    C->>PS: POST /api/payments/transfer
    PS->>R: 1. Check idempotency key
    R-->>PS: Cache miss
    PS->>PS: 2. Validate not self-transfer
    PS->>PS: 3. Fraud evaluation (rule engine)
    PS->>US: 4. ValidateUser(sender)
    US-->>PS: active, KYC approved
    PS->>US: 5. ValidateUser(receiver)
    US-->>PS: active, not suspended
    PS->>DB: 6-7. Get & validate wallets
    PS->>DB: 8. Check sender balance
    PS->>DB: 9. Create Transaction (PENDING)
    PS->>DB: 10. Create Ledger Entries (CREDIT + DEBIT)
    PS->>DB: 11. Mark COMPLETED
    PS->>US: RecordTransaction (async)
    PS->>R: 12. Cache response (24h TTL)
    PS-->>C: 201 Created
```

---

## 🚀 Quick Start

### Prerequisites

- **Java 21+** — `java -version`
- **Maven 3.8+** — `mvn -version`
- **Docker & Docker Compose** — `docker compose version`

### 1. Start Infrastructure

```bash
# Clone the repository
git clone https://github.com/your-username/xupay-fintech.git
cd xupay-fintech

# Start PostgreSQL (×2), Redis, RabbitMQ
docker compose up -d postgres-user postgres-payment redis rabbitmq

# Verify all containers are healthy
docker compose ps
```

### 2. Start Services

```bash
# Terminal 1 — User Service (must start first, gRPC server)
cd backend/user-service
./mvnw spring-boot:run

# Terminal 2 — Payment Service (gRPC client)
cd backend/payment-service
./mvnw spring-boot:run
```

### 3. Verify

```bash
curl http://localhost:8081/actuator/health   # → {"status":"UP"}
curl http://localhost:8082/actuator/health   # → {"status":"UP"}
```

### 4. Seed Test Data (Optional)

```powershell
./seed-test-data.ps1
# Creates admin + 4 test users with wallets and transaction history
```

### Environment Variables

| Variable | Default | Description |
|---|---|---|
| `SERVER_PORT` | 8081 / 8082 | HTTP port per service |
| `SPRING_DATASOURCE_URL` | `jdbc:postgresql://localhost:5432/user_db` | Database connection |
| `JWT_SECRET` | (dev key) | HS256 signing key (≥256 bits in production) |
| `JWT_EXPIRATION` | `86400000` | Token TTL in milliseconds (24h) |
| `GRPC_SERVER_PORT` | `50053` | User Service gRPC listen port |
| `SPRING_REDIS_HOST` | `localhost` | Redis host for idempotency cache |
| `SPRING_REDIS_PASSWORD` | (dev password) | Redis auth |

---

## 📁 Project Structure

```
backend/
├── user-service/                     # Authentication, KYC, Limits
│   ├── pom.xml                       # Spring Security, gRPC Server, MapStruct, JJWT
│   └── src/main/java/com/xupay/user/
│       ├── config/                   # SecurityConfig, JwtConfig, OpenApiConfig, GrpcServerConfig
│       ├── controller/               # AuthController, UserController, KycController
│       ├── dto/
│       │   ├── request/              # 8 request DTOs (Java Records)
│       │   └── response/             # 8 response DTOs (Java Records)
│       ├── entity/                   # User, KycDocument, TransactionLimit, DailyUsage, ...
│       ├── exception/                # 7 domain exceptions + GlobalExceptionHandler
│       ├── grpc/                     # UserGrpcServiceImpl + JWT/Logging interceptors
│       ├── mapper/                   # 3 MapStruct mappers (User, Contact, KycDocument)
│       ├── repository/               # 6 JPA repositories with custom queries
│       ├── security/                 # JwtAuthenticationFilter (OncePerRequestFilter)
│       └── service/                  # 4 service interfaces + 3 impl classes
│
├── payment-service/                  # Transfers, Wallets, Fraud, Ledger
│   ├── pom.xml                       # gRPC Client, Redis, Flyway, REST Assured
│   └── src/main/java/com/xupay/payment/
│       ├── config/                   # RedisConfig (custom serializer)
│       ├── controller/               # TransactionController, WalletController
│       ├── dto/                      # TransferRequest/Response, FraudEvaluationResult, ...
│       ├── entity/                   # Wallet, Transaction, LedgerEntry, FraudRule, ...
│       ├── exception/                # GlobalExceptionHandler + ErrorResponse
│       ├── grpc/                     # UserServiceClient (6 RPC method wrappers)
│       ├── repository/               # 7 JPA repositories
│       └── service/                  # 4 service interfaces + 4 impl classes
│
└── docker-compose.yml                # Full infra: 2× PostgreSQL, Redis, RabbitMQ
```

**File count**: 62 Java source + 4 test files (User) · 46 Java source + 5 test files (Payment)

---

## 🔐 Security

| Layer | Implementation |
|---|---|
| **Authentication** | Stateless JWT (HS256) via `JwtAuthenticationFilter` on every request |
| **Password Storage** | BCrypt with strength 12 |
| **Authorization** | KYC-tier based limits. TIER_3 users get admin endpoints |
| **gRPC Auth** | `JwtGrpcInterceptor` validates Bearer token from gRPC metadata headers |
| **Input Validation** | Jakarta Bean Validation (`@Min`, `@NotBlank`, `@Email`) on all request DTOs |
| **SQL Injection** | Parameterized queries via Spring Data JPA + native query bind params |
| **CORS** | Whitelist-only origins configured in `SecurityConfig` |
| **Idempotency** | Prevents duplicate charges — same key returns cached result |
| **DB Isolation** | Payment DB runs `SERIALIZABLE` isolation — prevents phantom reads on ledger |

### KYC Tier Progression

```
TIER_0 (Unverified)  →  TIER_1 (Basic)  →  TIER_2 (Enhanced)  →  TIER_3 (Admin)
   │                       │                    │                      │
   0 VND/day            1M VND/day          10M VND/day         Unlimited
   No transfers         500K single          5M single           Full access
```

---

## 🧪 Testing

### Test Strategy

| Service | Unit Tests | Integration | Framework |
|---|---|---|---|
| **User Service** | `AuthController`, `UserController`, `KycController`, `AuthService` | `@WebMvcTest` with MockMvc | JUnit 5, Mockito |
| **Payment Service** | `TransactionController`, `WalletController`, `FraudDetectionService`, `IdempotencyService` | `@WebMvcTest`, TestContainers-ready | JUnit 5, Mockito, REST Assured |

### Run Tests

```bash
# User Service
cd backend/user-service
./mvnw test

# Payment Service
cd backend/payment-service
./mvnw test
```

### Key Test Scenarios

**Fraud Detection Tests** — Verifies scoring accumulation across multiple rules, BLOCK thresholds, velocity window calculations

**Idempotency Tests** — Redis cache hit returns instantly, DB fallback on Redis miss, both-miss triggers normal flow, 24h TTL verified

**KYC Controller Tests** — Document upload returns 201, owner-check returns 403 for other users, admin-only endpoints enforced

**Transfer Controller Tests** — Validates 12-step flow returns 201 on success, handles PROCESSING status (fraud review), idempotency key lookup with 404/200

---

## 📊 API Reference

> Full interactive docs: `http://localhost:8081/swagger-ui.html` (User Service)

### Auth Endpoints

```http
POST /api/auth/register
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "SecureP@ss123",
  "firstName": "John",
  "lastName": "Doe",
  "phoneNumber": "+84901234567"
}
→ 201 { "id": "uuid", "email": "...", "token": "eyJhbG..." }
```

```http
POST /api/auth/login
Content-Type: application/json

{ "email": "user@example.com", "password": "SecureP@ss123" }
→ 200 { "token": "eyJhbG...", "user": { ... } }
```

### Transfer Endpoint (Payment Service)

```http
POST /api/payments/transfer
Content-Type: application/json

{
  "fromUserId": "sender-uuid",
  "toUserId": "receiver-uuid",
  "amountCents": 500000,
  "description": "Lunch split",
  "idempotencyKey": "client-generated-uuid"
}
→ 201 {
  "transactionId": "txn-uuid",
  "status": "COMPLETED",
  "fraudScore": 5,
  "ledgerEntries": [ ... ]
}
```

### Wallet Endpoints

```http
POST /api/wallets
{ "userId": "uuid", "walletType": "PERSONAL", "currency": "VND" }
→ 201 { "walletId": "uuid", "glAccountCode": "1110" }

GET /api/wallets/{id}/balance
→ 200 { "walletId": "uuid", "balanceCents": 5300000, "computedFromLedger": true }
```

### Full Endpoint Map

| Service | Method | Endpoint | Description |
|---|---|---|---|
| **User** | `POST` | `/api/auth/register` | Register user |
| | `POST` | `/api/auth/login` | Login → JWT |
| | `POST` | `/api/auth/logout` | Logout |
| | `GET` | `/api/auth/validate` | Validate token |
| | `GET` | `/api/auth/me` | Current user |
| | `GET` | `/api/users/me/profile` | Get profile |
| | `PUT` | `/api/users/me/profile` | Update profile |
| | `GET` | `/api/users/me/limits` | KYC-tier limits |
| | `GET` | `/api/users/me/daily-usage` | Today's usage |
| | `POST` | `/api/users/me/check-limit` | Pre-check transfer |
| | `GET/POST/DELETE` | `/api/users/me/contacts` | Manage contacts |
| | `POST` | `/api/kyc/upload-document` | Upload KYC doc |
| | `GET` | `/api/kyc/documents` | List my docs |
| | `POST` | `/api/kyc/{id}/approve` | Admin: approve KYC |
| | `POST` | `/api/kyc/{id}/reject` | Admin: reject KYC |
| **Payment** | `POST` | `/api/payments/transfer` | Execute transfer |
| | `GET` | `/api/payments/{id}` | Transaction detail |
| | `GET` | `/api/payments/idempotency/{key}` | Lookup by key |
| | `POST` | `/api/wallets` | Create wallet |
| | `GET` | `/api/wallets/user/{userId}` | Get user wallet |
| | `GET` | `/api/wallets/{id}/balance` | Computed balance |
| | `PUT` | `/api/wallets/{id}/freeze` | Freeze/unfreeze |

### gRPC Service (Protobuf)

```protobuf
service UserService {
  rpc ValidateUser (ValidateUserRequest)         returns (ValidateUserResponse);
  rpc GetUser (GetUserRequest)                   returns (UserInfo);
  rpc CheckTransactionLimit (CheckLimitRequest)  returns (CheckLimitResponse);
  rpc GetKycStatus (GetKycStatusRequest)         returns (KycStatusResponse);
  rpc RecordTransaction (RecordTxnRequest)       returns (RecordTxnResponse);
}
```

---

## 💾 Database Design

### User Service — `user_db`

```
┌──────────────┐     ┌──────────────────┐     ┌───────────────────┐
│    users     │────<│  kyc_documents   │     │ transaction_limits│
│──────────────│     │──────────────────│     │───────────────────│
│ id (UUID PK) │     │ id (UUID PK)     │     │ tierName (PK)     │
│ email (UQ)   │     │ user_id (FK)     │     │ dailySendLimit    │
│ phone (UQ)   │     │ documentType     │     │ singleTxLimit     │
│ kycTier      │     │ status           │     │ monthlyLimit      │
│ kycStatus    │     │ fileUrl          │     │ maxTxnsPerDay     │
│ isActive     │     │ extractedData    │     └───────────────────┘
│ isSuspended  │     │   (JSONB)        │
└──────┬───────┘     └──────────────────┘
       │
       ├────<┌──────────────────┐
       │     │   daily_usage    │
       │     │──────────────────│
       │     │ user_id (FK)     │
       │     │ usageDate        │
       │     │ totalSentCents   │
       │     │ hourlyCounts     │
       │     │   (JSONB)        │
       │     └──────────────────┘
       │
       └────<┌──────────────────┐
             │  user_contacts   │
             │──────────────────│
             │ user_id (FK)     │
             │ contact_id (FK)  │
             │ nickname         │
             │ isFavorite       │
             └──────────────────┘
```

### Payment Service — `payment_db`

```
┌──────────────┐     ┌──────────────────┐     ┌───────────────────┐
│   wallets    │     │  transactions    │────<│  ledger_entries   │
│──────────────│     │──────────────────│     │───────────────────│
│ id (UUID PK) │<────│ fromWalletId(FK) │     │ id (UUID PK)      │
│ userId (UQ)  │<────│ toWalletId (FK)  │     │ transactionId(FK) │
│ walletType   │     │ idempotencyKey   │     │ walletId (FK)     │
│ glAccountCode│     │   (UNIQUE)       │     │ amountCents       │
│ isFrozen     │     │ amountCents      │     │ entryType         │
│ ⚠️ NO balance│     │ status           │     │   (DEBIT/CREDIT)  │
│   column!    │     │ fraudScore       │     │ ⚠️ IMMUTABLE      │
└──────────────┘     │ isFlagged        │     └───────────────────┘
                     └──────────────────┘
                                               Balance = Σ(DEBIT) - Σ(CREDIT)
                                               per wallet from ledger_entries

┌──────────────────┐     ┌────────────────────┐
│   fraud_rules    │     │ idempotency_cache  │
│──────────────────│     │────────────────────│
│ ruleName (UQ)    │     │ idempotencyKey(PK) │
│ ruleType (enum)  │     │ responseData(JSONB)│
│ parameters(JSONB)│     │ expiresAt          │
│ riskScorePenalty │     └────────────────────┘
│ action (enum)    │
└──────────────────┘
```

---

## 🧩 Design Patterns

| Pattern | Where | Why |
|---|---|---|
| **Double-Entry Bookkeeping** | `LedgerEntry` | Financial audit trail. Balance = sum of entries, not a mutable field |
| **CQRS-lite** | Wallet balance | Write to ledger entries, read balance via aggregation query |
| **Idempotency (Two-Tier)** | `IdempotencyService` | Redis → PostgreSQL fallback. Prevents duplicate charges on retry |
| **Strategy Pattern** | `FraudDetectionService` | Different rule types (velocity, threshold, pattern) evaluated uniformly |
| **Repository Pattern** | All repositories | Spring Data JPA with custom `@Query` and native SQL where needed |
| **DTO / Record Pattern** | User Service DTOs | Immutable Java Records for request/response separation |
| **Interceptor Chain** | gRPC layer | `JwtGrpcInterceptor` → `LoggingGrpcInterceptor` → service method |
| **Interface Segregation** | All services | `TransactionService` (interface) → `TransactionServiceImpl` |
| **Global Exception Handler** | Both services | `@RestControllerAdvice` maps domain exceptions → HTTP status codes |
| **Atomic UPSERT** | `DailyUsage` | Native SQL `INSERT ... ON CONFLICT DO UPDATE` — no lost updates |

---

## 🤝 Contributing

```bash
# Fork & clone
git clone https://github.com/your-username/xupay-fintech.git

# Create feature branch
git checkout -b feature/your-feature

# Run tests before committing
cd backend/user-service && ./mvnw test
cd backend/payment-service && ./mvnw test

# Submit PR with description of changes
```

### Code Style

- **Java 21** — Records, pattern matching, sealed classes where applicable
- **Lombok** — `@Builder`, `@Data`, `@Slf4j` for boilerplate reduction
- **MapStruct** — Type-safe mapping (no manual `toDto()` methods)
- Service layer always has interface + impl separation
- DTOs are never entities; entities are never exposed via REST

---

## 📄 License

This project is licensed under the **MIT License** — see [LICENSE](LICENSE) for details.

---

<p align="center">
  <strong>Built with ☕ Java 21 and real-world fintech patterns</strong><br/>
  <sub>Architecture · Security · Financial Integrity</sub>
</p>
