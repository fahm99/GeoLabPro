# GeoLabPro

[![Flutter](https://img.shields.io/badge/Flutter-%5E3.22.0-blue)](https://flutter.dev/)
[![License](https://img.shields.io/github/license/your-username/geolabpro)](LICENSE)
[![Platform](https://img.shields.io/badge/platform-android%20%7C%20ios%20%7C%20web%20%7C%20desktop-lightgrey)]()

GeoLabPro is a comprehensive geotechnical laboratory management system built with Flutter. It provides a unified platform for managing laboratory tests, generating reports, accessing technical standards, and leveraging AI-powered assistance for technical guidance.

## Table of Contents
- [Features](#features)
- [Screenshots](#screenshots)
- [Tech Stack](#tech-stack)
- [Architecture](#architecture)
- [Getting Started](#getting-started)
  - [Prerequisites](#prerequisites)
  - [Installation](#installation)
  - [Environment Setup](#environment-setup)
- [Project Structure](#project-structure)
- [Building the Application](#building-the-application)
- [Database Schema](#database-schema)
- [Email Templates](#email-templates)
- [Contributing](#contributing)
- [License](#license)
- [Acknowledgements](#acknowledgements)

## Features

### Core Functionality
- 🧪 Laboratory test management
- 📊 Report generation and visualization
- 🤖 AI-powered assistant for technical guidance
- 📚 Technical standards reference library
- 👤 User authentication and profile management
- 📱 Responsive UI for all device sizes

### Admin Features
- 📈 Dashboard with analytics
- ⚙️ System configuration
- 👥 User management
- 📁 Standards management

### User Features
- 🔍 Search and filter capabilities
- 💾 Save and organize test data
- 📤 Export reports in multiple formats
- 📢 Notifications and alerts

## Screenshots

> _Add screenshots of your application here_

## Tech Stack

- **Frontend**: [Flutter](https://flutter.dev/) with Dart
- **State Management**: [Provider](https://pub.dev/packages/provider)
- **Backend**: [Supabase](https://supabase.io/)
- **AI Integration**: Gemini API
- **Database**: PostgreSQL (via Supabase)

### Key Dependencies
- `supabase_flutter`: Backend-as-a-Service integration
- `provider`: State management
- `pdf`: PDF generation
- `printing`: Document printing capabilities
- `video_player` & `chewie`: Video playback support
- `image_picker`: Image selection functionality
- `url_launcher`: External URL opening

## Architecture

The application follows a clean architecture pattern with separation of concerns:

```
lib/
├── admin/              # Admin-specific UI components
├── models/             # Data models
├── providers/          # State management providers
├── repository/         # Data access layer
├── screens/            # Main application screens
├── theme/              # Theming and styling
└── widgets/            # Reusable UI components
```

## Getting Started

### Prerequisites

- Flutter SDK >= 3.22.0
- Dart SDK >= 3.0.0 <4.0.0
- Supabase account for backend services

### Installation

1. Clone the repository:
   ```bash
   git clone https://github.com/your-username/geolabpro.git
   ```

2. Navigate to the project directory:
   ```bash
   cd geolabpro
   ```

3. Install dependencies:
   ```bash
   flutter pub get
   ```

4. Set up environment variables (see [Environment Setup](#environment-setup))

5. Run the application:
   ```bash
   flutter run
   ```

### Environment Setup

Create a `.env` file in the root directory with your Supabase credentials:

```env
SUPABASE_URL=your_supabase_project_url
SUPABASE_ANON_KEY=your_supabase_anon_key
```

## Project Structure

```
.
├── lib/
│   ├── admin/                 # Admin panel components
│   ├── models/                # Data models
│   ├── providers/             # State management providers
│   ├── repository/            # Data repositories
│   ├── screens/               # Application screens
│   ├── theme/                 # Application theme
│   ├── widgets/               # Custom widgets
│   └── main.dart              # Entry point
├── assets/                    # Static assets
│   └── images/
├── templates/                 # Email templates
├── database_complete_new.sql  # Database schema
└── pubspec.yaml              # Project dependencies
```

## Building the Application

### Android
```bash
flutter build apk
# or for split per ABI
flutter build apk --split-per-abi
```

### iOS
```bash
flutter build ios
```

### Web
```bash
flutter build web
```

### Desktop
```bash
# Windows
flutter build windows

# macOS
flutter build macos

# Linux
flutter build linux
```

## Database Schema

The database schema is defined in [database_complete_new.sql](database_complete_new.sql) and includes tables for:
- Users and profiles
- Laboratory tests
- Technical standards
- Reports and report files
- Gemini API configuration
- Chat messages
- Analytics

## Email Templates

Email templates for user verification are located in the [templates](templates) directory:
- `email_verification.html` - HTML template for email verification
- `email_verification.txt` - Plain text template for email verification

To use these templates:
1. Go to your Supabase project dashboard
2. Navigate to Authentication > Email Templates
3. Select "Confirm signup" template
4. Replace the existing template with the content from `email_verification.html`
5. For the plain text version, use the content from `email_verification.txt`

## Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a new branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

Please ensure your code follows the project's coding standards and includes appropriate tests.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgements

- [Flutter](https://flutter.dev/) - UI toolkit for building natively compiled applications
- [Supabase](https://supabase.io/) - Open source Firebase alternative
- [Provider](https://pub.dev/packages/provider) - State management solution for Flutter