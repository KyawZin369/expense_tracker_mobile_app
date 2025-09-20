# Income & Expense Tracker Flutter App

A modern Flutter application for tracking income and expenses with internationalization support, state management using Provider, and local/cloud data synchronization.

## Project Structure

This project follows Flutter best practices with a clean architecture:

```
lib/
├── core/                    # Core utilities and configurations
│   ├── constants/
│   │   └── app_constants.dart
│   └── theme/
│       └── app_theme.dart
├── l10n/                   # Internationalization files
│   ├── app_en.arb         # English translations
│   └── app_es.arb         # Spanish translations
├── models/                 # Data models
│   ├── category.dart
│   └── transaction.dart
├── providers/              # State management (Provider pattern)
│   ├── app_settings_provider.dart
│   └── transaction_provider.dart
├── screens/                # UI screens
│   ├── add_transaction_screen.dart
│   └── dashboard_screen.dart
├── services/               # Business logic and data services
│   ├── api_service.dart
│   └── storage_service.dart
└── main.dart              # App entry point
```

## Features

- ✅ **State Management**: Provider pattern for reactive state management
- ✅ **Internationalization**: Support for multiple languages (English, Spanish)
- ✅ **Theme Support**: Light, dark, and system themes
- ✅ **Local Storage**: SQLite for offline data persistence
- ✅ **API Integration**: Dio for HTTP requests with error handling
- ✅ **Offline First**: Works offline with sync capabilities
- ✅ **Modern UI**: Material Design 3 with custom theming
- ✅ **Form Validation**: Robust input validation
- ✅ **Navigation**: Bottom navigation with multiple screens

## Setup Instructions

### Prerequisites

1. Install Flutter SDK (3.8.1 or higher)
2. Install Dart SDK
3. Set up your preferred IDE (VS Code, Android Studio, or IntelliJ)

### Installation

1. **Clone the repository**

   ```bash
   git clone <repository-url>
   cd income_expense_app
   ```

2. **Install dependencies**

   ```bash
   flutter pub get
   ```

3. **Generate localization files**

   ```bash
   flutter gen-l10n
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

## Dependencies

### Main Dependencies

- `provider`: State management
- `dio`: HTTP client for API calls
- `shared_preferences`: Local key-value storage
- `sqflite`: SQLite database
- `google_fonts`: Custom fonts
- `intl`: Internationalization
- `uuid`: Unique identifier generation

### Development Dependencies

- `flutter_lints`: Linting rules
- `build_runner`: Code generation

## Architecture

### State Management

- Uses Provider pattern for state management
- Separate providers for different concerns (transactions, app settings)
- Reactive UI updates using Consumer widgets

### Data Layer

- **Local Storage**: SQLite for offline data persistence
- **Remote API**: RESTful API integration with Dio
- **Offline-First**: Local data takes priority, syncs with API when available

### UI Structure

- **Material Design 3**: Modern, accessible UI components
- **Responsive Design**: Adapts to different screen sizes
- **Theme Support**: Light/dark modes with custom color schemes

## Configuration

### API Configuration

Update the API base URL in `lib/core/constants/app_constants.dart`:

```dart
static const String baseUrl = 'https://your-api-endpoint.com';
```

### Adding New Languages

1. Create a new `.arb` file in `lib/l10n/` (e.g., `app_fr.arb`)
2. Add translations following the existing structure
3. Update supported locales in `main.dart`
4. Run `flutter gen-l10n` to generate the new localization files

### Customizing Themes

Modify colors and styles in `lib/core/theme/app_theme.dart`:

```dart
static const Color primaryColor = Color(0xFF2E7D32);
static const Color secondaryColor = Color(0xFF4CAF50);
```

## Usage

### Adding Transactions

1. Tap the floating action button on the dashboard
2. Select income or expense
3. Fill in amount, description, and category
4. Choose a date
5. Save the transaction

### Managing Categories

Categories are pre-defined but can be extended in `app_constants.dart`:

```dart
static const List<String> incomeCategories = [
  'Salary', 'Freelance', 'Investment', 'Gift', 'Other Income',
];
```

### Settings

- **Theme**: Switch between light, dark, and system themes
- **Language**: Toggle between supported languages
- **Data Sync**: Manual sync with remote API (when implemented)

## Development

### Adding New Screens

1. Create screen file in `lib/screens/`
2. Add route in `main.dart`
3. Update navigation as needed

### Adding New Providers

1. Create provider file in `lib/providers/`
2. Extend `ChangeNotifier`
3. Add to `MultiProvider` in `main.dart`

### Database Schema

The app uses SQLite with the following tables:

- `transactions`: Stores income/expense data
- `categories`: Stores transaction categories

## Testing

Run tests with:

```bash
flutter test
```

## Building for Production

### Android

```bash
flutter build apk --release
```

### iOS

```bash
flutter build ios --release
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.
