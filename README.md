# Timeli - Your Global Time Assistant

Timeli is a next-generation mobile application designed to solve the complexity and friction inherent in global time coordination and time zone management. By blending powerful voice-AI with a minimal, intuitive UI, Timeli makes global time tangible, contextual, and actionable for everyone.

## 🌟 Features

### The Pulse (Zone 1) - ✅ Implemented
- **Global Clock Display**: Real-time local time with elegant typography
- **The Pulse Statement**: Dynamic, contextual descriptions of what's happening around the world
- **Saved Cities**: Horizontal scrolling cards showing time across multiple cities
- **City Detail Cards**: Rich context including business hours, weather, and local insights
- **Soft Realism UI**: Beautiful neumorphic design with smooth animations

### Golden Window (Zone 2) - 🚧 Coming Soon
- Smart scheduling across multiple time zones
- Find optimal meeting times for global teams
- Visual time grid with availability overlays

### Jet-Lag Genius (Zone 3) - 🚧 Coming Soon
- Personalized jet lag recovery tips
- Travel preparation recommendations
- Sleep schedule optimization

### Voice Assistant - ✅ Core Implemented
- Voice-activated time queries
- Natural language processing for time-related commands
- Text-to-speech responses with contextual greetings

## 🏗️ Architecture

### Frontend (Flutter)
- **State Management**: Riverpod for reactive state management
- **Local Storage**: Isar (high-performance NoSQL database)
- **Voice Integration**: Speech-to-text and text-to-speech
- **UI Framework**: Custom neumorphic components with soft realism aesthetic

### Backend (Planned)
- **API**: Node.js/Express REST API
- **Database**: MongoDB for user data and scheduling groups
- **Time Handling**: Moment-timezone for precise DST calculations

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.10.3 or higher)
- Dart SDK
- iOS Simulator / Android Emulator / Physical device

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd timeli
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate Isar schemas**
   ```bash
   dart run build_runner build
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

## 📱 Current Implementation

### What's Working
- ✅ Beautiful home screen with real-time clock
- ✅ Dynamic "Pulse" statements based on time of day
- ✅ Saved cities with horizontal scrolling
- ✅ City detail cards with rich context
- ✅ Voice assistant integration (basic)
- ✅ Neumorphic UI components
- ✅ State management with Riverpod
- ✅ Local storage with Isar

### What's Next
- 🔄 Golden Window scheduling algorithm
- 🔄 Jet-lag recovery system
- 🔄 Backend API integration
- 🔄 Enhanced voice commands
- 🔄 Weather and holiday data integration

## 🎨 Design Philosophy

**Soft Realism**: The UI embraces a "soft realism" aesthetic with:
- Subtle neumorphic shadows and highlights
- Gentle gradients and rounded corners
- Calming color palette focused on blues and grays
- Smooth animations and transitions
- Typography that's both elegant and readable

## 🛠️ Tech Stack

### Core Technologies
- **Flutter**: Cross-platform mobile framework
- **Dart**: Programming language
- **Riverpod**: State management
- **Isar**: Local NoSQL database
- **Google Fonts**: Typography (Inter font family)

### Voice & Audio
- **speech_to_text**: Voice input recognition
- **flutter_tts**: Text-to-speech output
- **permission_handler**: Microphone permissions

### Networking & Storage
- **dio**: HTTP client for API calls
- **path_provider**: File system access
- **timezone**: Time zone data and calculations

## 📂 Project Structure

```
lib/
├── features/           # Feature-based modules
│   ├── core/          # Authentication, user management, voice assistant
│   ├── pulse/         # Global clock and city time displays
│   ├── golden_window/ # Scheduling features (planned)
│   └── jet_lag/       # Travel wellness features (planned)
├── providers/         # Riverpod state management
├── services/          # External service integrations
├── ui/               # Custom UI components and themes
└── main.dart         # App entry point
```

## 🎯 Development Focus

The current implementation focuses on **The Pulse** feature, providing a solid foundation for:
1. Real-time clock management across time zones
2. Beautiful, responsive UI components
3. Voice interaction capabilities
4. Local data persistence
5. Modular, scalable architecture

## 🤝 Contributing

This is a demonstration project showcasing modern Flutter development practices. The codebase is designed to be:
- **Modular**: Features are separated into distinct modules
- **Scalable**: Architecture supports adding new features easily
- **Maintainable**: Clean code with proper separation of concerns
- **Testable**: Structure supports unit and widget testing

## 📄 License

This project is for demonstration purposes.
