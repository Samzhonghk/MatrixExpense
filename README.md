# 🕶️ Matrix Expense (快帐)

> *Welcome to the Real World.*

A high-fidelity, **Matrix-themed** personal finance tracker built with **Flutter**. This app combines immersive cyberpunk aesthetics with powerful AI capabilities to make expense tracking effortless and cool.

## ✨ Key Features

- **🎨 Immersive Matrix UI**: Custom-built dark mode interface with glowing neon effects, glassmorphism, and cyberpunk animations.
- **🧠 AI Smart Parsing**: Powered by **Google Gemini**. Just say or type "Taxi to airport 50", and it automatically extracts the category, amount, and description.
- **🎙️ Offline Voice Input**: Integrated **Vosk** for fast, offline speech-to-text recognition (supports English & Chinese).
- **☁️ Cloud Sync**: Real-time data synchronization using **Supabase**.
- **🌍 Multi-language**: Full support for **English** and **Chinese (简体中文)**.
- **📊 Smart Analysis**: Visual breakdown of your spending habits.
- **💳 Subscription System**: Free tier (limited entries) and Pro tier (unlimited) integration.

## 🛠️ Tech Stack

- **Framework**: [Flutter](https://flutter.dev/)
- **State Management**: [Riverpod](https://riverpod.dev/) (Code generation mode)
- **Backend**: [Supabase](https://supabase.com/) (Auth, Database, Realtime)
- **AI & Voice**:
  - `google_generative_ai` (Gemini)
  - `vosk_flutter` (Offline Speech-to-Text)
- **Navigation**: `go_router`
- **Payments**: `flutter_stripe` (Demo/Test mode implemented)
- **Localization**: `flutter_localizations`

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (3.0+)
- Supabase Account
- Google Gemini API Key

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/matrix-expense.git
   cd matrix-expense
   ```

2. **Install Dependencies**
   ```bash
   flutter pub get
   ```

3. **Setup Environment Variables**
   Update `lib/core/config/env_config.dart` (or your env file) with your actual keys:
   - `SUPABASE_URL`
   - `SUPABASE_ANON_KEY`
   - `GEMINI_API_KEY`

4. **Run Code Generator**
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

5. **Run the App**
   ```bash
   flutter run
   ```

## 📂 Project Structure

```
lib/
├── core/            # Global configs, theme, utils, providers
├── features/        # Feature-based architecture
│   ├── auth/        # Login, Register, Auth Controller
│   ├── expense/     # Expense list, Add expense, AI parsing
│   ├── home/        # Dashboard, Voice input UI
│   ├── settings/    # User profile, Language, Subscription
│   └── subscription/# Stripe integration logic
├── l10n/            # Localization (.arb files)
└── main.dart        # Entry point
```

## 💳 Backend (Optional for Stripe)

A simple Node.js backend is included in `backend/` for handling Stripe Payment Intents.

```bash
cd backend
npm install
node server.js
```

## 📄 License

This project is licensed under the MIT License.
