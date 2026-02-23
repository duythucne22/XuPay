# XUPay Complete Test Suite & Verification Guide

**Date**: December 24, 2025  
**Status**: Complete Feature Validation & Testing

---

## 🎯 Test Execution Plan

All features from PROJECT_COMPLETION_SUMMARY are implemented. This guide verifies everything works end-to-end.

---

## ✅ FEATURE 1: User Authentication

### 1.1 User Registration
**Endpoint**: `POST /api/auth/register`  
**Frontend**: `/auth/register.html`

```
Test Case: Register New User
Input:
  - Email: john.doe@example.com
  - Password: Secure@Pass123
  - First Name: John
  - Last Name: Doe
  - Phone: +84901234567

Expected Output:
  - Status: 201 Created
  - Response includes: { token, tokenType, expiresIn, userId, email }
  - Token stored in localStorage as "accessToken"
  - User object stored as "currentUser"
  - Redirect to dashboard

Validation:
  ✓ Token format is valid JWT
  ✓ localStorage contains both token and user
  ✓ Dashboard loads without redirecting back
```

### 1.2 User Login
**Endpoint**: `POST /api/auth/login`  
**Frontend**: `/auth/login.html`

```
Test Case: Login with Valid Credentials
Input:
  - Email: john.doe@example.com
  - Password: Secure@Pass123

Expected Output:
  - Status: 200 OK
  - Response includes: { token, expiresIn, user }
  - Redirect to dashboard
  - Dashboard stays loaded (no redirect loop)

Validation:
  ✓ Token persists across page reloads
  ✓ Dashboard accessible after login
  ✓ No delayed redirect after 5 seconds
```

### 1.3 Token Validation
**Endpoint**: `GET /api/auth/validate`  
**Frontend**: Used internally by dashboard

```
Test Case: Validate Session Token
Input:
  - Authorization: Bearer {token}

Expected Output:
  - Status: 200 OK
  - Empty response body

Validation:
  ✓ Valid token returns 200
  ✓ Invalid token returns 401
  ✓ Missing token returns 401
```

### 1.4 Get Current User
**Endpoint**: `GET /api/auth/me`  
**Frontend**: `/dashboard/dashboard.html` (loadUserData)

```
Test Case: Fetch Current User Info
Input:
  - Authorization: Bearer {token}

Expected Output:
  - Status: 200 OK
  - Response: { id, email, firstName, lastName, phone, kycStatus, createdAt }

Validation:
  ✓ Dashboard displays user name
  ✓ Avatar shows user initials
  ✓ Profile info matches registration data
```

### 1.5 Logout
**Endpoint**: `POST /api/auth/logout`  
**Frontend**: Dashboard logout button

```
Test Case: User Logout
Input:
  - Authorization: Bearer {token}

Expected Output:
  - Status: 200 OK
  - localStorage cleared (token and user removed)
  - Redirect to login page

Validation:
  ✓ Token removed from localStorage
  ✓ Cannot access dashboard after logout (redirects to login)
  ✓ Login page loads normally
```

---

## ✅ FEATURE 2: User Profile Management

### 2.1 Get User Profile
**Endpoint**: `GET /api/users/me/profile`  
**Frontend**: `/profile/profile.html`

```
Test Case: Fetch User Profile Details
Input:
  - Authorization: Bearer {token}

Expected Output:
  - Status: 200 OK
  - Response: { id, email, firstName, lastName, phone, kycTier, kycStatus, createdAt }

Validation:
  ✓ Profile page displays all fields
  ✓ KYC tier shows correctly
  ✓ All information matches user registration
```

### 2.2 Update User Profile
**Endpoint**: `PUT /api/users/me/profile`  
**Frontend**: `/profile/profile.html` - Edit button

```
Test Case: Update Profile Information
Input:
  - Authorization: Bearer {token}
  - Body: { firstName: "Jane", lastName: "Smith", phone: "+84987654321" }

Expected Output:
  - Status: 200 OK
  - Response: Updated ProfileResponse

Validation:
  ✓ Profile page refreshes with new data
  ✓ Changes persist after page reload
  ✓ Dashboard user name updates
```

### 2.3 Get Transaction Limits
**Endpoint**: `GET /api/users/me/limits`  
**Frontend**: `/profile/limits.html`

```
Test Case: Fetch Transaction Limits by KYC Tier
Input:
  - Authorization: Bearer {token}

Expected Output:
  - Status: 200 OK
  - Response: { kycTier, dailySendLimit, singleTxLimit, transactionCount }

Validation:
  ✓ Limits page displays tier and limits
  ✓ Limits vary by KYC tier (TIER_0, TIER_1, TIER_2)
  ✓ Transaction count shows daily usage
```

### 2.4 Get Daily Usage
**Endpoint**: `GET /api/users/me/daily-usage`  
**Frontend**: `/profile/limits.html` - Usage section

```
Test Case: Fetch Daily Transaction Usage
Input:
  - Authorization: Bearer {token}

Expected Output:
  - Status: 200 OK
  - Response: { date, totalSentCents, transactionCount }

Validation:
  ✓ Daily usage reflects transactions made today
  ✓ Counter increments after each transfer
  ✓ Resets at midnight
```

### 2.5 Check Transaction Limit
**Endpoint**: `POST /api/users/me/check-limit`  
**Frontend**: `/transactions/transfer.html` - Before initiating transfer

```
Test Case: Validate Transfer Amount Against Limits
Input:
  - Authorization: Bearer {token}
  - Body: { amountCents: 1000000 }

Expected Output:
  - Status: 200 OK
  - Response: { allowed: true/false, reason: "string" }

Validation:
  ✓ Allows transfer below daily limit
  ✓ Blocks transfer exceeding single transaction limit
  ✓ Blocks transfer exceeding daily limit
  ✓ Shows user-friendly error message
```

---

## ✅ FEATURE 3: KYC (Know Your Customer)

### 3.1 Upload KYC Document
**Endpoint**: `POST /api/kyc/upload-document`  
**Frontend**: `/kyc/kyc-upload.html`

```
Test Case: Upload Identity Document
Input:
  - Authorization: Bearer {token}
  - Form Data:
    - documentType: "PASSPORT" / "NATIONAL_ID" / "DRIVER_LICENSE"
    - file: [binary file]

Expected Output:
  - Status: 201 Created
  - Response: { id, userId, documentType, status, fileUrl, uploadedAt }

Validation:
  ✓ File uploaded successfully (mock S3/storage)
  ✓ Document appears in KYC documents list
  ✓ Status shows "PENDING_REVIEW" initially
  ✓ File URL accessible
```

### 3.2 Get KYC Documents
**Endpoint**: `GET /api/kyc/documents`  
**Frontend**: `/kyc/kyc-documents.html`

```
Test Case: Fetch User's KYC Documents
Input:
  - Authorization: Bearer {token}

Expected Output:
  - Status: 200 OK
  - Response: Array of [{ id, documentType, status, uploadedAt, fileUrl }]

Validation:
  ✓ All uploaded documents appear in list
  ✓ Document status displays correctly
  ✓ Can click to view document details
  ✓ Can delete pending documents
```

### 3.3 Get KYC Document Details
**Endpoint**: `GET /api/kyc/{documentId}`  
**Frontend**: `/kyc/kyc-detail.html`

```
Test Case: View Single KYC Document Details
Input:
  - Authorization: Bearer {token}
  - documentId: {uuid}

Expected Output:
  - Status: 200 OK
  - Response: { id, userId, documentType, status, fileUrl, uploadedAt }

Validation:
  ✓ Document details page displays
  ✓ Can view document preview/download
  ✓ Can see review comments if status is REJECTED
```

### 3.4 Get Pending KYC (Admin)
**Endpoint**: `GET /api/kyc/pending`  
**Frontend**: `/admin/admin-dashboard.html` - KYC Approval Section

```
Test Case: Admin Views Pending KYC Documents
Input:
  - Authorization: Bearer {admin_token}

Expected Output:
  - Status: 200 OK
  - Response: Array of pending documents

Validation:
  ✓ Admin can see all pending documents
  ✓ Can approve/reject with comments
  ✓ User receives status update in their KYC list
```

---

## ✅ FEATURE 4: Wallet Management

### 4.1 Create Wallet
**Endpoint**: `POST /api/wallets`  
**Frontend**: `/wallet/create-wallet.html`

```
Test Case: Create New Wallet
Input:
  - Authorization: Bearer {token}
  - Body: { currency: "VND", walletType: "PERSONAL" }

Expected Output:
  - Status: 201 Created
  - Response: { id, userId, currency, walletType, balanceCents, frozen, createdAt }

Validation:
  ✓ Wallet created with initial balance (0 cents)
  ✓ Not frozen initially
  ✓ Can create multiple wallets (one per currency)
  ✓ Appears in wallet list immediately
```

### 4.2 Get Wallet by User
**Endpoint**: `GET /api/wallets/user/{userId}`  
**Frontend**: `/wallet/wallet.html` - Wallet list

```
Test Case: Fetch User's Wallets
Input:
  - Authorization: Bearer {token}
  - userId: {current_user_id}

Expected Output:
  - Status: 200 OK
  - Response: { id, currency, balanceCents, frozen, createdAt }

Validation:
  ✓ All user wallets listed
  ✓ Shows balance in cents (formatted as currency)
  ✓ Shows frozen status
  ✓ Can click to view wallet details
```

### 4.3 Get Wallet Balance
**Endpoint**: `GET /api/wallets/{walletId}/balance`  
**Frontend**: `/wallet/wallet-detail.html` - Balance display

```
Test Case: Get Current Wallet Balance
Input:
  - Authorization: Bearer {token}
  - walletId: {wallet_id}

Expected Output:
  - Status: 200 OK
  - Response: { balanceCents, lastUpdated }

Validation:
  ✓ Shows current balance
  ✓ Updates after each transaction
  ✓ Shows historical balance changes
```

### 4.4 Freeze/Unfreeze Wallet
**Endpoint**: `PUT /api/wallets/{walletId}/freeze`  
**Frontend**: `/wallet/wallet-freeze.html`

```
Test Case: Freeze Wallet to Block Transactions
Input:
  - Authorization: Bearer {token}
  - walletId: {wallet_id}
  - Body: { frozen: true/false }

Expected Output:
  - Status: 200 OK
  - Response: { id, frozen, frozenAt }

Validation:
  ✓ Frozen wallet cannot send transfers
  ✓ Can still receive transfers to frozen wallet
  ✓ Can unfreeze and resume transfers
  ✓ Dashboard shows freeze status
```

---

## ✅ FEATURE 5: Contacts Management

### 5.1 Get Contacts
**Endpoint**: `GET /api/users/me/contacts`  
**Frontend**: `/contacts/` - Contact list (used in transfer form)

```
Test Case: Fetch User's Contact List
Input:
  - Authorization: Bearer {token}

Expected Output:
  - Status: 200 OK
  - Response: Array of [{ id, contactUserId, contactName, email, nickname }]

Validation:
  ✓ All added contacts appear
  ✓ Contact info displays in transfer form
  ✓ Can filter/search contacts
```

### 5.2 Add Contact
**Endpoint**: `POST /api/users/me/contacts`  
**Frontend**: `/contacts/` - Add contact form

```
Test Case: Add New Contact
Input:
  - Authorization: Bearer {token}
  - Body: { contactUserId: {uuid}, nickname: "John's Account" }

Expected Output:
  - Status: 201 Created
  - Response: { id, contactUserId, nickname, createdAt }

Validation:
  ✓ Contact added to list
  ✓ Can use contact in transfer form
  ✓ Nickname displays instead of email
```

### 5.3 Delete Contact
**Endpoint**: `DELETE /api/users/me/contacts/{contactId}`  
**Frontend**: `/contacts/` - Delete button

```
Test Case: Remove Contact from List
Input:
  - Authorization: Bearer {token}
  - contactId: {uuid}

Expected Output:
  - Status: 204 No Content

Validation:
  ✓ Contact removed from list
  ✓ Cannot select deleted contact in transfer form
```

---

## ✅ FEATURE 6: Transactions & Transfers

### 6.1 Process P2P Transfer
**Endpoint**: `POST /api/payments/transfer`  
**Frontend**: `/transactions/transfer.html`

```
Test Case: Send Money to Another User
Input:
  - Authorization: Bearer {token}
  - Body: {
      toUserId: {recipient_id},
      amountCents: 1000000,
      description: "Payment for services",
      idempotencyKey: "{unique_key}"
    }

Expected Output:
  - Status: 201 Created
  - Response: {
      transactionId, 
      status: "COMPLETED" / "PENDING",
      fromUserId, toUserId,
      amountCents, 
      createdAt
    }

Validation:
  ✓ Sender's wallet balance decreases
  ✓ Recipient's wallet balance increases
  ✓ Transaction appears in both users' histories
  ✓ Idempotency key prevents duplicate charges
  ✓ User notified of successful transfer
```

### 6.2 Get Transaction Details
**Endpoint**: `GET /api/payments/{transactionId}`  
**Frontend**: `/transactions/transaction-detail.html`

```
Test Case: View Transaction Details
Input:
  - Authorization: Bearer {token}
  - transactionId: {transaction_id}

Expected Output:
  - Status: 200 OK
  - Response: {
      id, fromUserId, toUserId,
      amountCents, status,
      ledgerEntries: [{ walletId, amountCents, type }],
      createdAt
    }

Validation:
  ✓ Shows sender and recipient names
  ✓ Shows amount and status
  ✓ Shows ledger entries (debit/credit)
  ✓ Shows timestamp
```

### 6.3 Get Transactions by User
**Endpoint**: `GET /api/payments?userId={userId}`  
**Frontend**: `/transactions/transactions.html` - Transaction history

```
Test Case: Fetch User's Transaction History
Input:
  - Authorization: Bearer {token}
  - userId: {current_user_id}

Expected Output:
  - Status: 200 OK
  - Response: Array of [{ id, from, to, amount, status, date }]

Validation:
  ✓ All transactions listed
  ✓ Can filter by date range
  ✓ Can sort by amount/date
  ✓ Shows 10 most recent by default
```

### 6.4 Get by Idempotency Key
**Endpoint**: `GET /api/payments/idempotency/{key}`  
**Frontend**: Used internally to prevent duplicate transfers

```
Test Case: Retrieve Transaction by Idempotency Key
Input:
  - Authorization: Bearer {token}
  - idempotencyKey: {unique_key}

Expected Output:
  - Status: 200 OK if exists, 404 if not found
  - Response: TransactionDetailResponse

Validation:
  ✓ Same key returns same transaction (idempotency)
  ✓ Prevents duplicate charges on retry
```

---

## ✅ FEATURE 7: Admin Dashboard

### 7.1 Admin View All Users
**Endpoint**: `GET /api/users/admin/list` (or similar)  
**Frontend**: `/admin/admin-users.html`

```
Test Case: Admin Fetches All Users
Input:
  - Authorization: Bearer {admin_token}

Expected Output:
  - Status: 200 OK
  - Response: Array of user summaries

Validation:
  ✓ Admin can see all registered users
  ✓ Can view user KYC status
  ✓ Can view user account status
```

### 7.2 Admin KYC Approval
**Endpoint**: `PUT /api/kyc/{documentId}/approve` (or similar)  
**Frontend**: `/admin/admin-dashboard.html` - KYC section

```
Test Case: Admin Approves KYC Document
Input:
  - Authorization: Bearer {admin_token}
  - documentId: {doc_id}
  - Body: { status: "APPROVED", comments: "Document verified" }

Expected Output:
  - Status: 200 OK
  - User's KYC status updates
  - User can now make transfers

Validation:
  ✓ Document status changes to APPROVED
  ✓ User can now make transactions
  ✓ Transaction limits increase based on tier
```

---

## 🧪 Quick Manual Test Flow

### Quick 10-Minute Test
```bash
# Time: 10 minutes
# Goal: Verify core flow works end-to-end

1. START SERVICES (3 min)
   cd C:\Users\duyth\FinTech
   .\start-backend.ps1
   # Wait for "All services ready"

2. OPEN FRONTEND (2 min)
   # Open in browser: http://localhost:3000
   # Or file:///C:/Users/duyth/FinTech/frontend/simple-fe/index.html

3. TEST LOGIN FLOW (5 min)
   - Click "Register"
   - Enter: test123@example.com / Test@1234 / John / Doe / +84901234567
   - Click "Register" → Should redirect to dashboard
   - Dashboard should load and STAY LOADED (no redirect)
   - Check user name shows in header
   - Click "Logout" → Back to login page

✓ If you stay on dashboard and don't get redirected back to login = SUCCESS!
```

---

## 📊 Full Test Execution (30 minutes)

### Phase 1: Authentication (5 min)
- [ ] Register new user
- [ ] Login with registered credentials
- [ ] Verify token in localStorage
- [ ] Verify dashboard loads
- [ ] Verify no redirect loop
- [ ] Logout and verify session clear

### Phase 2: Profile Management (5 min)
- [ ] View profile
- [ ] Update profile information
- [ ] View transaction limits
- [ ] Check daily usage
- [ ] Verify update persists

### Phase 3: KYC Verification (5 min)
- [ ] Upload KYC document
- [ ] View uploaded document in list
- [ ] View document details
- [ ] (Admin) Approve KYC document
- [ ] Verify user tier increases

### Phase 4: Wallet Management (5 min)
- [ ] Create wallet (VND)
- [ ] View wallets
- [ ] View wallet balance
- [ ] Freeze wallet
- [ ] Unfreeze wallet

### Phase 5: Transactions (5 min)
- [ ] Add a contact
- [ ] Initiate transfer
- [ ] Verify balance changes
- [ ] View transaction history
- [ ] View transaction details

### Phase 6: Admin (5 min)
- [ ] Login as admin (or use user with admin role)
- [ ] View pending KYC documents
- [ ] Approve KYC document
- [ ] View all users
- [ ] Verify user update reflects in system

---

## 🐛 Known Issues & Fixes

### Issue 1: Redirect Loop After Login (FIXED)
**Problem**: User logs in, dashboard loads, then redirects back to login after 2-5 seconds  
**Root Cause**: Background token validation was too aggressive  
**Fix Applied**: Removed background async validation from `requireAuth()`; let API calls handle 401 errors  
**Verification**: Login and stay on dashboard without any redirect

### Issue 2: Missing Auth Module (FIXED)
**Problem**: "Auth is not defined" error  
**Fix Applied**: Use `window.Auth` instead of bare `Auth` in dashboard.js  
**Verification**: No console errors on dashboard load

### Issue 3: Token Not Stored
**Problem**: Token not appearing in localStorage  
**Fix Applied**: UserService.login/register now handles both `token` and `accessToken` response formats  
**Verification**: Check localStorage after login - should have `accessToken` key

---

## ✅ Success Criteria

All features are implemented. Success = **ALL of the following work**:

```
✓ Can register new user
✓ Can login without redirect loop  
✓ Dashboard loads and stays loaded
✓ Can view/update profile
✓ Can view transaction limits
✓ Can upload KYC documents
✓ Can create wallets
✓ Can initiate transfers
✓ Can view transaction history
✓ Admin can view and approve KYC
✓ All API endpoints return correct data
✓ Frontend displays data correctly
✓ No console errors
✓ No network errors in DevTools
```

---

## 📝 Test Results Template

```
PROJECT: XUPay FinTech
DATE: [DATE]
TESTER: [NAME]

AUTHENTICATION:
  ✓/✗ Register: [PASS/FAIL] - [Notes]
  ✓/✗ Login: [PASS/FAIL] - [Notes]
  ✓/✗ No Redirect Loop: [PASS/FAIL] - [Notes]
  ✓/✗ Logout: [PASS/FAIL] - [Notes]

PROFILE:
  ✓/✗ View Profile: [PASS/FAIL] - [Notes]
  ✓/✗ Update Profile: [PASS/FAIL] - [Notes]
  ✓/✗ View Limits: [PASS/FAIL] - [Notes]

KYC:
  ✓/✗ Upload Document: [PASS/FAIL] - [Notes]
  ✓/✗ View Documents: [PASS/FAIL] - [Notes]
  ✓/✗ Admin Approval: [PASS/FAIL] - [Notes]

WALLETS:
  ✓/✗ Create Wallet: [PASS/FAIL] - [Notes]
  ✓/✗ View Balance: [PASS/FAIL] - [Notes]
  ✓/✗ Freeze Wallet: [PASS/FAIL] - [Notes]

TRANSACTIONS:
  ✓/✗ Send Transfer: [PASS/FAIL] - [Notes]
  ✓/✗ View History: [PASS/FAIL] - [Notes]

ADMIN:
  ✓/✗ View Users: [PASS/FAIL] - [Notes]
  ✓/✗ Approve KYC: [PASS/FAIL] - [Notes]

OVERALL: [PASS/FAIL]
ISSUES FOUND: [List]
```

---

## 🚀 Ready to Test!

**Your system is now complete and ready for comprehensive testing.**

Run the quick 10-minute test to verify everything works, then run the full 30-minute test suite for complete validation.

**Good luck! 🎉**
