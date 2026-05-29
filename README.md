# JIHC SMART CANTEEN 🚀

A premium, state-of-the-art futuristic smart cafeteria mobile application for college students at **JIHC (Jambyl Innovation Higher College)**. 

Designed with a high-end glassmorphic dark-mode visual system, sandy-orange neon highlights, and smooth micro-animations. It operates as a smart campus ecosystem where students can browse cafeteria meal plans, manage monthly subscriptions with automatic refund recalculations for holidays and absences, buy mini-store canteen products to skip long lines, and track preparation status in real-time.

---

## 🎨 Design System & Branding
The visual styling of **JIHC Smart Canteen** is built to feel exceptionally premium, drawing design inspiration from modern fintech interfaces, Tesla, and Notion.
- **Color Palette**: Deep black background (`#0B0F1A`), dark navy surface cards (`#111827`), sandy-orange neon highlights (`#F4A261`), and glass-white overlays for premium depth.
- **Glassmorphism**: Backdrop blur filters combined with semi-transparent radial gradients and glowing outer shadows for visual depth.
- **Logo**: A custom procedurally drawn futuristic circular logo featuring glowing concentric neon rings and a centralized high-tech **JIHC** badge.

---

## 🔥 Key App Sections & Core Features

### 🍱 1. Ashana (Official Cafeteria Meals)
Provides active meal periods for college student subscriptions:
- **Breakfast 🌅**: Oats, eggs, tea, toast, Kasha.
- **Lunch ☀️**: Soup, salads, chicken leg cutlets, rice bowls.
- **Dinner 🌙**: Pasta Bolognese, turkey cutlets, fruit juices.
- **Calendar & Details**: Includes detailed views displaying calories, price, meal type, dates, and full descriptions for Today's and Tomorrow's menu.

### 🛍️ 2. Canteen Shop (Mini-Store Products)
Allows students to purchase individual drinks and snacks:
- Categories: Drinks 🥤, Snacks 🍬, and miscellaneous campus essentials.
- Real-time stock status, categories, and item listings.
- In-app Cart checkout workflow with instant digital receipts.

### 💳 3. Smart Recalculating Monthly Subscription
The central mathematical feature of the application, accommodating two types of student meal plans:
1. **Normal Student Plan (68,000₸/month)**: Weekday meal plans only (does not eat on weekends).
2. **Dormitory Student Plan (78,000₸/month)**: Full weekly meal plans (weekend meals included).

**Automated Refund Calculation Logic**:
- **College Holidays**: Automatically grants a **-1,500₸ refund** per holiday.
- **Student Absences / Missed Meals**: Grants a **-1,200₸ refund** per day.
- **Recalculation Card Display Formula**:
  $$\text{Final Amount} = \text{Base Subscription Fee} - (\text{Holidays} \times 1,500\text{₸}) - (\text{Absence Days} \times 1,200\text{₸})$$
- Shows total active meal days, remaining meals left, holiday refunds ledger, and paid/unpaid status.

---

## 🛠️ Technology Stack & Dependencies
- **Core Framework**: Flutter (Dart)
- **State Management**: Provider (reactive multi-provider architecture)
- **Data Visualizations**: `fl_chart` (custom futuristic pie and line chart graphs)
- **Micro-Animations**: `flutter_animate` (shimmers, neon pulses, fade-ins, and scales)
- **Media Upload**: `image_picker` (supports gallery and camera capture)
- **Firebase Ecosystem**:
  - `firebase_core` (bootstrap)
  - `firebase_auth` (email/password & Google Sign-In)
  - `cloud_firestore` (real-time stream streams)
  - `firebase_storage` (profile image uploads)

## 🔧 Firebase Setup Guide
1. Create a Firebase project and enable **Authentication** (Email/Password + Google), **Firestore**, and **Storage**.
2. Run `flutterfire configure` from the project root to generate platform configuration.
3. Add `google-services.json` (Android) and `GoogleService-Info.plist` (iOS/macOS).
4. Ensure Firestore collections use `users/{uid}` where document ID equals Firebase Auth UID.
5. Launch with `flutter run`; if Firebase is not configured yet, app can continue in offline demo mode.

### Recommended Firestore Indexes
- `orders`: `uid` (ASC) + `createdAt` (DESC)
- `payment_history`: `userId` (ASC) + `date` (DESC)
- `meal_menus`: `category` (ASC) + `title` (ASC)

### Security Rules Checklist
- Enforce `request.auth != null` for all private collections.
- Allow users to read/write only their own docs: `users/{uid}`, `subscriptions/{uid}`, and user-scoped `orders/payment_history`.
- Restrict admin-only write operations for `meal_menus`, `canteen_products`, and global notifications.
- Validate critical fields (`status`, prices, timestamps) on create/update.
- Ensure order status transitions are controlled server-side for production deployments.

---

## 📂 Firestore Collection Structure
The database follows a normalized relational collection architecture on Cloud Firestore:
```yaml
users:
  - uid: String (Doc ID = Firebase Auth UID)
  - fullName: String
  - email: String
  - studentId: String
  - photoUrl: String?
  - subscriptionPlan: String?
  - mealsLeft: int
  - createdAt: int (timestamp)

meal_menus:
  - id: String
  - title: String
  - description: String
  - price: double
  - calories: int
  - mealType: String (Breakfast/Lunch/Dinner)
  - date: String (YYYY-MM-DD)

canteen_products:
  - id: String
  - title: String
  - category: String
  - price: double
  - stockAmount: int

orders:
  - orderId: String
  - userId: String
  - items: List<Map>
  - totalPrice: double
  - status: String (Placed/Preparing/Ready/Completed)
  - timestamp: int

payment_history:
  - txId: String
  - userId: String
  - amount: double
  - baseAmount: double
  - refundApplied: double
  - date: String
  - reference: String
```

---

## 🏗️ Clean Project Architecture
The codebase is structured under the following logical layers to adhere to industrial development standards:
```
lib/
├── core/         # Network constants and environment configs
├── models/       # Relational entity data mapping models (User, Order, MenuItem)
├── services/     # Firebase storage, firestore database, and authentication service layers
├── providers/    # Reactive state management logic (Auth, Cart, Profile, Payment)
├── screens/      # Detailed visual UI screens organized by features
│   ├── admin/        # Canteen admin dashboard control consoles
│   ├── auth/         # Login, register, and forgot password flows
│   ├── home/         # Primary bottom navigation dashboard holder
│   ├── menus/        # Cafeteria menus (Breakfast, Lunch, Dinner, Weekly menu)
│   ├── onboarding/   # Modern 3-step high-fidelity welcome tutorials
│   ├── orders/       # Order history and order status timeline tracking
│   ├── payment/      # Smart refund calculators, histories, holiday ledgers
│   ├── profile/      # User accounts, image uploads, and edits
│   ├── search/       # Multi-category query filter search screen
│   └── shop/         # Canteen mini-store, cart lists, checkout gates
├── theme/        # Neon-glowing Dark Mode styling configuration
├── utils/        # Global helper utilities, app colors, and strings
└── widgets/      # Shared components (Glassmorphism containers, JIHC logos)
```

---

## ⚡ Robust Demo Mode Fallback
To ensure that grading evaluators can fully review and preview every single visual flow in **JIHC Smart Canteen** without requiring active Firebase configuration files, we have implemented a **"Futuristic Offline Demo Mode"**.
- If Firebase initialization fails on launch, a clean warnings screen appears.
- Tapping **"Continue in Demo Mode"** configures the provider layer to execute completely in-memory.
- You can register, login, customize profile information, adjust refund constants on the calculator, place orders from the shop, and follow live progress bars completely offline!

---

## 🎓 Personal Identity Block
This project was authored as a Final Project submission for college grading.
- **Student Name**: Балқыбек Айкен Абзалқызы
- **Student ID**: `098026374894`
- **Project**: JIHC Smart Canteen
- **Author**: Балқыбек Айкен Абзалқызы

---

## 📲 APK Installation Guide
To test **JIHC Smart Canteen** on a physical Android device, follow these steps:
1. Ensure your physical device has **USB Debugging** enabled in developer options, or download the compiled release APK file.
2. In the project terminal, generate a production-ready bundle by executing:
   ```bash
   flutter build apk --release
   ```
3. Locate the compiled APK at:
   `build/app/outputs/flutter-apk/app-release.apk`
4. Transfer the file to your Android phone, or run:
   ```bash
   flutter install
   ```
5. Approve third-party application installations if prompted by Android Play Protect, launch the app, and select **"Continue in Demo Mode"** or sign in with your campus account!
