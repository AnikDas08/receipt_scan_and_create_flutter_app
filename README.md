# Rizipt Receipt Scanner App

A comprehensive Flutter-based receipt management application designed for both users and merchants to digitize, organize, and manage receipts efficiently.

## Overview

Rizipt is a dual-platform mobile application that revolutionizes receipt management through digital scanning, organization, and analytics. The app serves two distinct user types:

### For Users
- **Receipt Scanning**: Capture and digitize physical receipts using device camera
- **OCR Technology**: Scan using OCR to automatically extract text, amounts, and merchant information from receipts
- **Smart Organization**: Automatically categorize and organize receipts into folders
- **Digital Archive**: Create a permanent digital backup of all receipts
- **Easy Search**: Quickly find specific receipts by date, merchant, or category
- **Expense Tracking**: Monitor spending patterns and analyze purchase history

### For Merchants
- **Digital Receipt Generation**: Create and issue digital receipts to customers
- **Customer Engagement**: Send targeted offers and promotions
- **Business Analytics**: Track sales performance and customer behavior
- **Activity Monitoring**: View recent transactions and business activities
- **Offer Management**: Create and manage promotional campaigns

## Key Features

### Core Functionality
- **Camera Integration**: Advanced receipt scanning with OCR capabilities
- **OCR Technology**: Scan using OCR to automatically extract text, amounts, dates, and merchant information
- **Document Management**: Organize receipts in customizable folders
- **Multi-Role Support**: Separate experiences for users and merchants
- **Real-time Notifications**: Stay updated with transaction alerts
- **Secure Authentication**: Role-based access control with password recovery

### Technical Highlights
- **Clean Architecture**: Modular feature-based code organization
- **State Management**: GetX for reactive UI and dependency injection
- **Networking**: Dio for HTTP requests with cookie management
- **Socket Integration**: Real-time communication capabilities
- **Responsive Design**: Optimized for various screen sizes

## Technology Stack

- **Framework**: Flutter 3.11.4+
- **State Management**: GetX 4.7.3
- **HTTP Client**: Dio 5.9.0 with logging
- **Image Processing**: Camera, Image Picker, flutter_doc_scanner
- **UI Components**: Google Fonts, Flutter SVG, Cached Network Images
- **Storage**: SharedPreferences for local data persistence
- **Real-time**: Socket.IO Client for live updates
- **Architecture**: Clean Architecture with feature-based organization

## Project Structure

```
lib/
├── features/
│   ├── common/          # Shared features (auth, nav, etc.)
│   ├── user/           # User-specific features
│   │   ├── camera/     # Receipt scanning
│   │   ├── home/       # User dashboard
│   │   ├── profile/    # User management
│   │   └── receipt/    # Receipt management
│   ├── merchant/       # Merchant-specific features
│   │   ├── home/       # Merchant dashboard
│   │   ├── offer/      # Offer management
│   │   ├── profile/    # Business information
│   │   └── receipts/   # Receipt creation
│   ├── message/        # Chat/messaging system
│   ├── notifications/  # Push notifications
│   └── setting/        # App settings
├── config/             # App configuration
├── services/           # External services
├── utils/              # Utility functions
└── component/          # Reusable UI components
```

## Getting Started

### Prerequisites
- Flutter SDK 3.11.4 or higher
- Dart SDK compatible with Flutter version
- Android Studio / VS Code with Flutter extensions
- Physical device or emulator for testing

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd rizipt_receipt_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure environment variables**
   - Create `.env` file in root directory
   - Add necessary API keys and configuration

4. **Run the application**
   ```bash
   flutter run
   ```

### Development Setup

For detailed setup instructions and Flutter development guidance, visit:
- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For comprehensive Flutter documentation, tutorials, and API reference:
[Flutter Documentation](https://docs.flutter.dev/)

## App Features in Detail

### User Experience
- **Onboarding**: Guided introduction for new users
- **Role Selection**: Choose between user and merchant roles
- **Secure Authentication**: Email verification, password recovery
- **Dashboard**: Overview of recent receipts and spending
- **Camera Integration**: Advanced receipt scanning with edge detection
- **OCR Scanning**: Scan using OCR to automatically extract receipt data including amounts, dates, and merchant details
- **Folder Management**: Organize receipts by category, date, or custom tags
- **Search & Filter**: Quick access to specific receipts
- **Profile Management**: Personal information and preferences

### Merchant Experience
- **Business Setup**: Configure business information and preferences
- **Receipt Creation**: Generate digital receipts for customers
- **Offer Management**: Create and distribute promotional offers
- **Analytics Dashboard**: Track sales performance and customer engagement
- **Customer Communication**: Built-in messaging system
- **Recent Activity**: Monitor all business transactions

### Shared Features
- **Real-time Notifications**: Transaction alerts and updates
- **Messaging System**: Communication between users and merchants
- **Settings**: App preferences, privacy policy, terms of service
- **Multi-language Support**: Localized content for different regions
- **Offline Mode**: Basic functionality without internet connection

## Contributing

This project follows clean architecture principles and Flutter best practices. When contributing:
- Follow the existing code structure and naming conventions
- Ensure all features are properly tested
- Maintain responsive design across different screen sizes
- Document new features and API changes

## License

This project is proprietary and not published to pub.dev. All rights reserved.
