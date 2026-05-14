# EdMaster Admin Portal

A comprehensive Flutter-based School Management Admin Portal built with Firebase integration.

## Features

- **Admin Authentication**: Secure login and role-based access control
- **Dashboard**: Real-time analytics and school statistics
- **User Management**: Manage teachers, students, and staff
- **Class Management**: Create, edit, and manage classes
- **Grade Management**: Track and manage student grades
- **Reports**: Generate comprehensive school reports
- **Settings**: Configure school information and admin preferences

## Prerequisites

- Flutter SDK >=3.3.0
- Dart SDK >=3.3.0
- Firebase account with initialized project
- Android Studio or Xcode for mobile development

## Installation

1. Clone the repository:
```bash
git clone https://github.com/MusicBoxApp/edmaster_admin.git
cd edmaster_admin
```

2. Install dependencies:
```bash
flutter pub get
```

3. Configure Firebase:
```bash
flutter pub global activate flutterfire_cli
flutterfire configure
```

4. Run the application:
```bash
flutter run
```

## Project Structure

```
lib/
├── main.dart                 # Application entry point
├── config/                   # Configuration files
│   ├── firebase_config.dart
│   ├── router_config.dart
│   └── theme.dart
├── features/                 # Feature modules
│   ├── auth/
│   ├── dashboard/
│   ├── users/
│   ├── classes/
│   ├── grades/
│   └── reports/
├── models/                   # Data models
├── providers/                # Riverpod providers
├── services/                 # Business logic services
└── widgets/                  # Reusable widgets
```

## Development

### Running Tests
```bash
flutter test
```

### Building APK
```bash
flutter build apk
```

### Building Web
```bash
flutter build web
```

## Firebase Setup

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Create a new project
3. Add iOS, Android, and Web apps
4. Download configuration files
5. Run `flutterfire configure` to automatically configure

## Supported Platforms

- Android
- iOS
- Web
- Windows

## License

This project is proprietary and maintained by MusicBoxApp.

## Support

For support, please create an issue in the GitHub repository.
