# ============================================================
# SEED TEST DATA SCRIPT
# Seeds the database with test users, wallets, and transactions
# ============================================================

Write-Host "============================================" -ForegroundColor Cyan
Write-Host "  XUPay Test Data Seeder" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan
Write-Host ""

# Check if Docker is running
$dockerRunning = docker ps 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: Docker is not running. Please start Docker first." -ForegroundColor Red
    exit 1
}

# Check if postgres containers are running
$pgUser = docker ps --filter "name=xupay-postgres-user" --format "{{.Names}}" 2>&1
$pgPayment = docker ps --filter "name=xupay-postgres-payment" --format "{{.Names}}" 2>&1

if (-not $pgUser) {
    Write-Host "Starting postgres-user container..." -ForegroundColor Yellow
    docker-compose up -d postgres-user
    Start-Sleep -Seconds 5
}

if (-not $pgPayment) {
    Write-Host "Starting postgres-payment container..." -ForegroundColor Yellow
    docker-compose up -d postgres-payment
    Start-Sleep -Seconds 5
}

Write-Host ""
Write-Host "Step 1: Seeding User Service Database..." -ForegroundColor Yellow
Write-Host "  Container: xupay-postgres-user" -ForegroundColor Gray
Write-Host "  Database:  user_db" -ForegroundColor Gray
Write-Host "  User:      user_service_user" -ForegroundColor Gray

# Seed User Service Database using docker exec
$userSqlPath = "infrastructure\db\user-service\seed.sql"
if (Test-Path $userSqlPath) {
    # Copy SQL file to container and execute
    docker cp $userSqlPath xupay-postgres-user:/tmp/seed.sql
    docker exec xupay-postgres-user psql -U user_service_user -d user_db -f /tmp/seed.sql 2>&1
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  [OK] User Service data seeded successfully!" -ForegroundColor Green
    } else {
        Write-Host "  [WARN] Some user data may already exist (this is OK)" -ForegroundColor Yellow
    }
} else {
    Write-Host "  [ERROR] User SQL file not found at $userSqlPath" -ForegroundColor Red
}

Write-Host ""
Write-Host "Step 2: Seeding Payment Service Database..." -ForegroundColor Yellow
Write-Host "  Container: xupay-postgres-payment" -ForegroundColor Gray
Write-Host "  Database:  payment_db" -ForegroundColor Gray
Write-Host "  User:      payment_service_user" -ForegroundColor Gray

# Seed Payment Service Database using docker exec
$paymentSqlPath = "infrastructure\db\payment-service\seed.sql"
if (Test-Path $paymentSqlPath) {
    # Copy SQL file to container and execute
    docker cp $paymentSqlPath xupay-postgres-payment:/tmp/seed.sql
    docker exec xupay-postgres-payment psql -U payment_service_user -d payment_db -f /tmp/seed.sql 2>&1
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  [OK] Payment Service data seeded successfully!" -ForegroundColor Green
    } else {
        Write-Host "  [WARN] Some payment data may already exist (this is OK)" -ForegroundColor Yellow
    }
} else {
    Write-Host "  [ERROR] Payment SQL file not found at $paymentSqlPath" -ForegroundColor Red
}

Write-Host ""
Write-Host "╔══════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║              TEST ACCOUNTS CREATED                           ║" -ForegroundColor Cyan
Write-Host "╚══════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""
Write-Host "┌──────────────────────────────────────────────────────────────┐" -ForegroundColor Magenta
Write-Host "│  ★ ADMIN ACCOUNT (TIER_3 = Admin privileges)                │" -ForegroundColor Magenta
Write-Host "├──────────────────────────────────────────────────────────────┤" -ForegroundColor Magenta
Write-Host "│  Email:    admin@xupay.com                                  │" -ForegroundColor White
Write-Host "│  Password: Admin@123456                                     │" -ForegroundColor White
Write-Host "│  Access:   Can approve/reject KYC documents                 │" -ForegroundColor Yellow
Write-Host "└──────────────────────────────────────────────────────────────┘" -ForegroundColor Magenta
Write-Host ""
Write-Host "TEST USER ACCOUNTS: (All use password: Test@123456)" -ForegroundColor Green
Write-Host ""
Write-Host "  1. john.doe@test.com" -ForegroundColor White
Write-Host "     KYC: TIER_2 (Enhanced - up to 10M VND/day)" -ForegroundColor Gray
Write-Host "     Wallet Balance: ~530,000 VND" -ForegroundColor Gray
Write-Host ""
Write-Host "  2. jane.smith@test.com" -ForegroundColor White
Write-Host "     KYC: TIER_1 (Basic - up to 1M VND/day)" -ForegroundColor Gray
Write-Host "     Wallet Balance: ~270,000 VND" -ForegroundColor Gray
Write-Host ""
Write-Host "  3. bob.wilson@test.com" -ForegroundColor White
Write-Host "     KYC: TIER_0 (PENDING - needs admin approval)" -ForegroundColor Yellow
Write-Host "     Wallet Balance: ~70,000 VND" -ForegroundColor Gray
Write-Host ""
Write-Host "  4. alice.brown@test.com" -ForegroundColor White
Write-Host "     KYC: TIER_1 (Basic - up to 1M VND/day)" -ForegroundColor Gray
Write-Host "     Wallet Balance: ~930,000 VND" -ForegroundColor Gray
Write-Host ""
Write-Host "============================================" -ForegroundColor Cyan
Write-Host "  Ready to test! Go to:" -ForegroundColor Cyan
Write-Host "  http://localhost:3000" -ForegroundColor Yellow
Write-Host "============================================" -ForegroundColor Cyan
