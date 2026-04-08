# UTC Time Bar

A lightweight macOS menu bar application that displays UTC time (or any selected timezone) in your status bar.

## Features

- **Menu Bar Display**: Shows the current time in your selected primary timezone directly in the macOS menu bar
- **Multiple Timezones**: Add and manage multiple timezones
- **Customizable Format**: 
  - 12-hour or 24-hour format
  - Show/hide seconds
  - Show/hide date
  - Show/hide timezone abbreviation
- **Quick Switch**: Click on any timezone in the dropdown to set it as primary
- **Launch at Login**: Option to start automatically when you log in
- **Native macOS**: Built with Swift and SwiftUI for optimal performance

## Requirements

- macOS 13.0 (Ventura) or later

## Installation

1. Open `UTCTimeBar.xcodeproj` in Xcode
2. Select your development team in Signing & Capabilities
3. Build and run (⌘R)

## Usage

1. After launching, you'll see the current UTC time in your menu bar
2. Click on the time to see all your configured timezones
3. Click "Preferences..." to customize:
   - Add/remove timezones
   - Change display format
   - Enable launch at login

## Building from Source

```bash
# Clone the repository
cd UTCTimeBar

# Open in Xcode
open UTCTimeBar.xcodeproj
```

Then build using Xcode (⌘B) or from command line:

```bash
xcodebuild -project UTCTimeBar.xcodeproj -scheme UTCTimeBar -configuration Release build
```

## License

MIT License
