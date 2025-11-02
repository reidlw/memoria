# Memoria

Semantic photo search for your Apple Photos library using Claude AI.

## 🎯 Overview

Memoria analyzes your photos with AI and lets you search them using natural language like:
- "photo of Charlie learning to walk"
- "orcas from my drone footage"
- "sunset at the beach with friends"

## 📦 Repository Structure

This is a **monorepo** containing both the macOS app and Python backend:

```
Memoria/
├── Memoria/              # macOS app (Swift + SwiftUI)
│   ├── Models/           # Data models
│   ├── Services/         # Business logic
│   ├── Views/            # SwiftUI views
│   └── Assets/           # Images, colors, etc.
├── backend/              # Analysis service (Python + FastAPI)
│   ├── main.py           # FastAPI service
│   └── requirements.txt  # Python dependencies
├── Memoria.xcodeproj     # Xcode project
└── README.md             # This file
```

## 🚀 Quick Start

### 1. Start the Backend Service

```bash
cd backend
uv venv
source .venv/bin/activate
uv pip install -r requirements.txt
python main.py
```

The backend will start at `http://localhost:8000`

### 2. Run the macOS App

1. Open `Memoria.xcodeproj` in Xcode
2. Build and run (Cmd+R)
3. Grant Photos access when prompted
4. Add your Anthropic API key in Settings (Cmd+,)

## ✨ Features

- ✅ **Phase 1**: PhotoKit integration with iCloud support
- 🚧 **Phase 2**: AI-powered image analysis (in progress)
- 📋 **Phase 3**: Local database for descriptions
- 📋 **Phase 4**: Semantic/vector search with embeddings

## 🛠 Tech Stack

**Frontend (macOS)**
- Swift + SwiftUI
- PhotoKit (iCloud-aware photo access)

**Backend (Python)**
- FastAPI (REST API)
- Anthropic SDK (Claude vision API)
- Python 3.11+

**Future**
- SQLite/SwiftData for local storage
- iOS version (shared codebase)

## 📖 Documentation

- [Backend API Documentation](backend/README.md)
- [Development Setup](SETUP_GUIDE.md)

## 🔑 API Key

Get your Anthropic API key from [console.anthropic.com](https://console.anthropic.com)

You can either:
1. Set it in the app Settings (Cmd+,)
2. Or set environment variable: `export ANTHROPIC_API_KEY="sk-ant-..."`

## 📝 License

MIT
