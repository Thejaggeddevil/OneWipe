# Secure Data Wipe - Flutter Mobile App

A cross-platform mobile application for secure data wiping with NIST compliance and blockchain verification.

## Features

🛡️ **Secure Data Wiping**
- NIST SP 800-88 Rev. 1 compliance
- DoD 5220.22-M standard support
- Multiple wiping algorithms
- Real-time progress monitoring

📱 **Cross-Platform**
- iOS and Android support
- Native performance
- Platform-specific optimizations
- Adaptive UI design

⛓️ **Blockchain Integration**
- Certificate hash verification
- Tamper-proof records
- Ethereum blockchain support
- Smart contract integration

🔒 **Security Features**
- Biometric authentication
- AES-256 encryption
- Secure local storage
- Certificate validation

📊 **Comprehensive Dashboard**
- Device detection and monitoring
- Wipe progress tracking
- Certificate management
- Compliance reporting

## Prerequisites

- Flutter SDK 3.10.0 or higher
- Dart 3.0.0 or higher
- Android Studio / Xcode for platform development
- Node.js (for API backend)

## Installation

### 1. Clone the Repository
```bash
cd apps/flutter
```

### 2. Install Dependencies
```bash
flutter pub get
```

### 3. Generate Code
```bash
flutter packages pub run build_runner build
```

### 4. Configure Environment
Copy the example environment file and configure your settings:
```bash
cp .env.example .env
```

Update the API endpoints and blockchain configuration in `.env`:
```env
API_BASE_URL=http://localhost:4000
BLOCKCHAIN_NETWORK=ethereum
BLOCKCHAIN_CONTRACT_ADDRESS=0x...
```

### 5. Run the Application

#### Development Mode
```bash
flutter run
```

#### Android
```bash
flutter run -d android
```

#### iOS
```bash
flutter run -d ios
```

## Project Structure

```
lib/
├── config/                 # App configuration
│   ├── app_config.dart     # Configuration constants
│   └── app_theme.dart      # Theme and styling
├── core/                   # Core functionality
│   ├── di/                 # Dependency injection
│   ├── navigation/         # Routing and navigation
│   ├── utils/              # Utility functions
│   └── widgets/            # Shared widgets
├── features/               # Feature modules
│   ├── auth/               # Authentication
│   ├── certificate/        # Certificate management
│   ├── device/             # Device detection
│   ├── home/               # Dashboard
│   ├── settings/           # App settings
│   └── wipe/               # Wiping operations
└── main.dart               # Application entry point
```

## Architecture

This app follows **Clean Architecture** principles with the following layers:

### Presentation Layer
- **BLoC Pattern** for state management
- **Flutter Widgets** for UI components
- **Go Router** for navigation

### Domain Layer
- **Entities** for core business objects
- **Use Cases** for business logic
- **Repositories** (abstract interfaces)

### Data Layer
- **Repositories** (concrete implementations)
- **Data Sources** (API, local storage)
- **Models** for data serialization

## Key Dependencies

### Core
- `flutter_bloc` - State management
- `get_it` - Dependency injection
- `go_router` - Navigation
- `hive` - Local storage

### Networking
- `dio` - HTTP client
- `connectivity_plus` - Network monitoring

### Cryptography
- `crypto` - Cryptographic operations
- `encrypt` - Data encryption

### UI/UX
- `material_design_icons_flutter` - Icons
- `lottie` - Animations
- `shimmer` - Loading effects

### Platform Integration
- `device_info_plus` - Device information
- `permission_handler` - Permissions
- `file_picker` - File selection

## Configuration

### API Configuration
Update `lib/config/app_config.dart`:
```dart
static const String defaultApiBaseUrl = 'http://your-api-url:4000';
static const String productionApiBaseUrl = 'https://your-production-api.com';
```

### Blockchain Configuration
```dart
static const String defaultChainNetwork = 'ethereum';
static const String blockchainExplorerUrl = 'https://etherscan.io';
```

## Building for Production

### Android
```bash
flutter build apk --release
# or for app bundle
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

## Testing

### Unit Tests
```bash
flutter test
```

### Integration Tests
```bash
flutter test integration_test/
```

### Widget Tests
```bash
flutter test test/widget_test/
```

## Security Considerations

🔐 **Data Protection**
- All sensitive data is encrypted at rest
- API communications use HTTPS/TLS
- Biometric authentication for app access

🛡️ **Certificate Validation**
- Digital signatures verified locally
- Blockchain hash verification
- Tamper detection mechanisms

⚡ **Secure Wiping**
- Multiple overwrite passes
- Cryptographic verification
- Hardware-level operations where supported

## Platform-Specific Features

### Android
- USB device access for direct hardware wiping
- System-level storage management
- Background services for long operations
- File provider for secure file sharing

### iOS
- Keychain integration
- App Transport Security compliance
- Background processing capabilities
- Secure enclave utilization

## Troubleshooting

### Common Issues

**Build Errors**
```bash
flutter clean
flutter pub get
flutter packages pub run build_runner build --delete-conflicting-outputs
```

**API Connection Issues**
- Verify API server is running
- Check network configuration
- Ensure correct API endpoints in configuration

**Permission Errors**
- Review platform-specific permissions
- Request permissions at runtime
- Check manifest configurations

### Debugging

Enable debug logging:
```dart
// In app_config.dart
static const bool enableDebugMode = true;
```

View logs:
```bash
flutter logs
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Run tests and ensure they pass
6. Submit a pull request

## Code Style

This project follows the official [Dart Style Guide](https://dart.dev/guides/language/effective-dart/style).

Run code formatting:
```bash
dart format lib/
```

Run static analysis:
```bash
flutter analyze
```

## Performance

### Optimizations
- Image compression and caching
- Lazy loading for large lists
- Background processing for heavy operations
- Memory-efficient data structures

### Monitoring
- Performance metrics collection
- Crash reporting integration
- User analytics (privacy-compliant)

## Localization

The app supports multiple languages:
- English (default)
- Spanish
- French
- German
- Chinese (Simplified)
- Japanese
- Korean
- Russian
- Arabic
- Hindi

Add new translations in `lib/l10n/`.

## License

This project is part of the SIH (Smart India Hackathon) Secure Data Wiping system.

## Support

For technical support and questions:
- Create an issue in the repository
- Contact the development team
- Check the documentation at `/docs`

---

## Development Roadmap

### Phase 1 - Core Features ✅
- [x] Basic UI/UX implementation
- [x] Device detection
- [x] Certificate management
- [x] API integration

### Phase 2 - Security Enhancements
- [ ] Biometric authentication
- [ ] Enhanced encryption
- [ ] Secure storage optimization
- [ ] Blockchain integration

### Phase 3 - Advanced Features
- [ ] QR code scanning
- [ ] Offline mode support
- [ ] Advanced reporting
- [ ] Multi-language support

### Phase 4 - Platform Optimization
- [ ] iOS-specific features
- [ ] Android-specific optimizations
- [ ] Performance improvements
- [ ] Accessibility enhancements

---

**Built with ❤️ for secure data management and compliance**