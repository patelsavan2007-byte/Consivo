# Changelog

All notable changes to this project will be documented in this file.

## [1.1.0] - 2024-05-24

### Fixed
- **Firebase Initialization**: Handled "API key not valid" error by adding a configuration check. If placeholders are detected, a helpful "Setup Required" screen is shown with instructions to run `flutterfire configure`.

### Added
- **Measurable Habits Support**: 
  - Added visual progress indicators (linear progress bars) to habit cards.
  - Improved logging dialog to allow adding progress (e.g., "+1.5 km") instead of just setting the total value.
  - Added target value and current progress display in the dashboard.
- **Dedicated Settings Screen**: 
  - Created a new Settings section for appearance and notifications.
  - Moved settings out of the Profile screen for a cleaner UI.
- **Theme Support**: 
  - Added full support for **Light Mode**, **Dark Mode**, and **System Default**.
  - Implemented `ThemePreference` provider using `shared_preferences`.
- **Motivational Features**:
  - Added a "Daily Insight" section on the Home dashboard with rotating motivational quotes.
- **Logo Redesign**:
  - Replaced text-based logo with a stylish, modern "C" based logo widget.
  - Updated Splash and Login screens with the new branding.

### UI/UX Improvements
- **Typography & Spacing**: Updated to a more modern design system with better hierarchy and increased padding (20dp horizontal).
- **Navigation**: Improved `MainShell` with better label styling and transitions.
- **Profile Screen**: Redesigned to focus on stats and achievements, with a dedicated entry point for settings.
- **Modern Cards**: Updated habit cards with smoother corners and better visual feedback for completion.

### Code Changes
- Refactored `AppTheme` to use a flexible `_configureTheme` method for both light and dark variants.
- Updated `AppSettings` model to include `ThemePreference`.
- Introduced `ConsivoLogo` widget for consistent branding.
