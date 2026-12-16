# 💸 SplitSmart — Smart Expense & Split Bill Tracker

**SplitSmart** is a full-stack expense tracking and bill-splitting application built with **Flutter** and **Serverpod**. It helps friends, roommates, and travel groups log shared expenses, store records permanently in a PostgreSQL database, and automatically calculate who owes whom.

🌐 **Live Web App:** https://splitsmart-sidhinath.serverpod.space/  
🔌 **Live Backend API:** https://splitsmart-sidhinath.api.serverpod.space/


---

## ✨ Key Features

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
