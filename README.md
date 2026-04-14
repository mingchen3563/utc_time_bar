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

### Download

1. Go to [Releases](https://github.com/mingchen3563/utc_time_bar/releases)
2. Download the latest `UTCTimeBar-x.x.dmg`
3. Open the DMG and drag `UTCTimeBar.app` to `Applications`
4. Since this app is not notarized, macOS will block it on first launch. To open it:
   - Right-click (or Control-click) on `UTCTimeBar.app`
   - Select **Open** from the context menu
   - Click **Open** in the dialog that appears
   - You only need to do this once

### Build from Source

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
git clone https://github.com/mingchen3563/utc_time_bar.git
cd utc_time_bar
```

**Using Xcode:**
Open `UTCTimeBar.xcodeproj` and build (⌘B).

**Using the build script (produces DMG):**
```bash
./scripts/build-release.sh
```

## License

MIT License
