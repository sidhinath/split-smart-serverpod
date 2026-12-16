# 💸 SplitSmart — Smart Expense & Split Bill Tracker

**SplitSmart** is a full-stack expense tracking and bill-splitting application built with **Flutter** and **Serverpod**. It helps friends, roommates, and travel groups log shared expenses, store records permanently in a PostgreSQL database, and automatically calculate who owes whom.

🌐 **Live Web App:** https://splitsmart-sidhinath.serverpod.space/  
🔌 **Live Backend API:** https://splitsmart-sidhinath.api.serverpod.space/


---

## ✨ Key Features

* **Light/Dark Mode Toggle:** Switch between a bright theme and a deep-slate dark theme with high-contrast text and a teal accent, right from the app bar.
* **Custom SplitSmart Logo:** A branded wallet logo in the app bar and empty states gives the app a distinct, polished identity.
* **"Who Pays Whom" Debt Simplification:** Balances are reduced to the minimum number of settlement transfers, so groups know exactly who pays whom.
* **Smart Auto-Category Icons:** Expenses are automatically categorized by title (food, travel, stay, or generic) with matching icons at a glance.
* **Quick Member ActionChips:** Pick who paid and who shared an expense with one tap using reusable, auto-suggested member chips.
* **Instant Optimistic UI Updates:** New expenses appear immediately and roll back automatically if saving fails, with silent server refreshes keeping data in sync.
* **Group Expense Logging:** Track expenses by trip or room name (e.g., *Manali Trip*, *Room 302*).
* **Automatic Bill Splitting:** Equally splits expenses among selected members and computes real-time net balances (who gets money back vs. who owes money).
* **Persistent Cloud Database:** All expense entries are safely stored in a managed **PostgreSQL** database via Serverpod ORM.
* **Instant Expense Management:** Add new expenses, refresh live records, or delete entries seamlessly from a clean Material 3 interface.

---

## 🛠️ Tech Stack

* **Frontend:** Flutter (Dart, Material 3)
* **Backend:** Serverpod 3.x / 4.x (Dart)
* **Database:** PostgreSQL (via Docker locally & Serverpod Cloud in production)
* **Hosting & Deployment:** Serverpod Cloud

---

## 📂 Project Structure

```text
split_smart/
├── split_smart_server/     # Serverpod backend, database models (.spy.yaml), and endpoints
├── split_smart_client/     # Auto-generated type-safe Dart client
└── split_smart_flutter/    # Cross-platform Flutter UI (Web, Android, Windows)
```

---

## 🚀 Run Locally

### Prerequisites
* [Flutter SDK](https://flutter.dev)
* [Docker Desktop](https://docker.com)
* Serverpod CLI (`dart pub global activate serverpod_cli`)

### 1. Start the Backend Server
```bash
cd split_smart_server
docker compose up --build --detach
dart bin/main.dart --apply-migrations
```

### 2. Run the Flutter App
Open a new terminal and run:
```bash
cd split_smart_flutter
flutter pub get
flutter run -d chrome
```

---

## 👤 Author

Built for the **Serverpod Hackathon** by **Sidhinath Kumar**.
