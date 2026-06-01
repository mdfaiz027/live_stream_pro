# ⚡ LiveStream Pro

<p align="center">
  <img src="assets/logo.png" width="120" height="120" alt="LiveStream Pro Logo">
</p>

<p align="center">
  <b>The Future of Ultra-Premium Live Broadcasting</b>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.11+-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter">
  <img src="https://img.shields.io/badge/Agora-Powered-099DFD?style=for-the-badge&logo=agora&logoColor=white" alt="Agora">
  <img src="https://img.shields.io/badge/Architecture-Clean-green?style=for-the-badge" alt="Clean Architecture">
  <img src="https://img.shields.io/badge/UI-Ultra%20Premium-7000FF?style=for-the-badge" alt="Premium UI">
</p>

---

**LiveStream Pro** is a high-performance, industry-grade live streaming ecosystem built with Flutter and Django. It leverages the **Agora RTC Engine** for sub-second latency and implements a custom **REST-to-RTMP Converter Service** to enable seamless restreaming to social platforms like Facebook and Restream.io.

Designed with a **Cinematic Dark Aesthetic**, the application provides a "Director-level" experience for hosts and a "Front-row" experience for the audience.

---

## 🚀 Key Pillars

### 🎙️ Professional Broadcasting (Host)
- **Ultra-Low Latency:** Sub-300ms latency powered by Agora's Global Accelerated Network (SD-RTN).
- **Glassmorphic HUD:** A minimal, non-intrusive control center that stays out of the host's way.
- **One-Tap Multi-Stream:** Push your broadcast to external RTMP destinations (FB, YouTube, etc.) via a dedicated Django service layer.
- **Hardware Optimized:** Intelligent use of camera and microphone permissions with real-time hardware switching.

### 📺 Cinematic Audience (Spectator)
- **High-Fidelity Video:** Optimized rendering for remote streams.
- **Live Status Heartbeat:** Real-time visual feedback on stream health and connection stability.
- **Adaptive UI:** Fully responsive design that respects Safe Areas and Notch configurations on all modern mobile devices.

### 🎨 Design Language
- **Neon-Dark Theme:** A curated palette of *Electric Purple*, *Cyan Neon*, and *Vibrant Pink*.
- **Blur & Depth:** Heavy use of Backdrop Filters and Mesh Gradients to create a modern, high-end feel.
- **Fluid Motion:** Smooth transitions and animated state indicators for a living UI.

---

## 🏗 Engineering & Architecture

This project strictly adheres to **Clean Architecture** and **SOLID principles**, ensuring a decoupled and testable codebase.

### Project Structure (Flutter)
```text
lib/
 ├── core/              # Shared utilities, routing, and theme constants
 ├── features/
 │    └── live_streaming/
 │         ├── data/    # Repositories & Data Sources (Agora & REST)
 │         ├── domain/  # Business Logic (Entities & UseCases)
 │         └── presentation/
 │              ├── providers/  # State Management (Riverpod)
 │              ├── screens/    # UI Layers
 │              └── widgets/    # Atomic UI Components
 └── main.dart          # Entry point & DI initialization
```

### State Management
- **Riverpod (Notifiers):** Used for reactive state management, providing compile-time safety and simplified testing.
- **Service Locator (GetIt):** Handles Dependency Injection for repositories and data sources.

---

## 🛠 Tech Stack

<table>
  <thead>
    <tr>
      <th style="background-color: white; color: black;">Component</th>
      <th style="background-color: white; color: black;">Technology</th>
      <th style="background-color: white; color: black;">Role</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td style="background-color: white; color: black;">Mobile</td>
      <td style="background-color: white; color: black;">Flutter</td>
      <td style="background-color: white; color: black;">Cross-platform UI & Logic</td>
    </tr>
    <tr>
      <td style="background-color: white; color: black;">Real-time</td>
      <td style="background-color: white; color: black;">Agora RTC</td>
      <td style="background-color: white; color: black;">Video/Audio Ingest & Delivery</td>
    </tr>
    <tr>
      <td style="background-color: white; color: black;">Backend</td>
      <td style="background-color: white; color: black;">Django (DRF)</td>
      <td style="background-color: white; color: black;">Media Push Orchestration</td>
    </tr>
    <tr>
      <td style="background-color: white; color: black;">State</td>
      <td style="background-color: white; color: black;">Riverpod</td>
      <td style="background-color: white; color: black;">Reactive Data Flow</td>
    </tr>
    <tr>
      <td style="background-color: white; color: black;">Database</td>
      <td style="background-color: white; color: black;">SQLite / PostgreSQL</td>
      <td style="background-color: white; color: black;">Active Task Tracking</td>
    </tr>
    <tr>
      <td style="background-color: white; color: black;">Styling</td>
      <td style="background-color: white; color: black;">Custom Theme</td>
      <td style="background-color: white; color: black;">Ultra-Premium Dark Aesthetic</td>
    </tr>
  </tbody>
</table>

---

## 🚦 Getting Started

### 1. Prerequisites
- Flutter SDK `^3.11.3`
- Python `3.9+`
- Agora App ID & REST Credentials

### 2. Backend Orchestrator Setup
The backend handles the complex Agora REST API handshakes for RTMP conversion.
```bash
cd backend
python -m venv venv
source venv/bin/activate
pip install -r requirements.txt
python manage.py migrate
python manage.py runserver
```
*Create a `.env` in `/backend` with `AGORA_APP_ID`, `AGORA_CUSTOMER_ID`, and `AGORA_CUSTOMER_SECRET`.*

### 3. Mobile Client Setup
1. **Environment Config:** Create a `.env` in the root directory.
   ```env
   AGORA_APP_ID=...
   FB_RTMP_URL=...
   FB_STREAM_KEY=...
   BACKEND_URL=http://localhost:8000/api/live # Use 10.0.2.2 for Android
   ```
2. **Launch:**
   ```bash
   flutter pub get
   flutter run
   ```

---

## 📡 API Interface (Backend)

<table>
  <thead>
    <tr>
      <th style="background-color: white; color: black;">Endpoint</th>
      <th style="background-color: white; color: black;">Method</th>
      <th style="background-color: white; color: black;">Payload</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td style="background-color: white; color: black;">/api/live/start-stream</td>
      <td style="background-color: white; color: black;">POST</td>
      <td style="background-color: white; color: black;">{"channel_name": "...", "rtmp_url": "...", "uid": 123}</td>
    </tr>
    <tr>
      <td style="background-color: white; color: black;">/api/live/status/&lt;ch&gt;</td>
      <td style="background-color: white; color: black;">GET</td>
      <td style="background-color: white; color: black;">Returns Agora Converter Status</td>
    </tr>
  </tbody>
</table>

---
<p align="center">
  Built with ❤️ for the future of streaming.
</p>
