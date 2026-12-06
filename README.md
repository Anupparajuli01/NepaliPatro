# NepaliPatro | नेपाली पात्रो

[![Build, Test, & Release](https://github.com/TheBagarius/NepaliPatro/actions/workflows/swift.yml/badge.svg)](https://github.com/TheBagarius/NepaliPatro/actions/workflows/swift.yml)

A lightweight, native macOS menu bar application for the
Nepali Bikram Sambat (BS) calendar and Nepal Standard Time.

Designed for Nepalis living in Nepal and abroad who want
to stay connected with the Nepali calendar.

<img width="635" height="29" alt="image" src="https://github.com/user-attachments/assets/5f612882-3f75-42e4-b816-bca049e86c8c" />
<img width="263" height="409" alt="image" src="https://github.com/user-attachments/assets/8ea4540b-0913-4448-b871-0a2e995bcafd" />


## Features

- Native macOS menu bar integration
- Real-time Nepal Standard Time (UTC+05:45)
- Automatic Bikram Sambat date conversion
- Nepali calendar data from 2000 to 2090 BS
- Nepali and Arabic numeral options
- 12-hour and 24-hour time formats
- Customizable date and time display
- Optional dynamic calendar Dock icon
- Launch automatically at login
- Apple Calendar integration through ICS export
- Persistent user preferences
- Completely offline operation
- No advertisements or tracking

## System Requirements

- macOS 13.0 Ventura or later
- Apple Silicon or Intel processor

## Installation

1. Download NepaliPatro from the GitHub Releases page.
2. Open the downloaded DMG file.
3. Drag NepaliPatro into Applications.
4. Open NepaliPatro from Applications or Spotlight.
5. Look for the Nepali flag in the macOS menu bar.

The application runs in the menu bar by default.

## Usage

Click the NepaliPatro menu bar item to customize:

- Show Time
- Time Format
- Show Weekday
- Show Month and Date
- Show Year
- Nepali Numerals
- Show Dynamic Dock Icon
- Launch at Login

## Apple Calendar Integration

1. Open the NepaliPatro menu.
2. Select Export Nepali Calendar (.ics).
3. Save the exported file.
4. Open Apple Calendar.
5. Create a separate calendar named Nepali Patro.
6. Import the ICS file into that calendar.

Nepali dates appear as transparent all-day events
without alarms.

## Build from Source

Requirements:

- macOS
- Swift compiler
- Apple Command Line Tools

Build the application:

    ./package.sh

Run calendar tests:

    ./test.sh

Create a DMG installer:

    brew install create-dmg
    ./create_dmg.sh

## Calendar Data

NepaliPatro uses a bundled Bikram Sambat calendar dataset.

The dataset is derived from the open-source Nepali-date
project:

https://github.com/subeshb1/Nepali-date

Original attribution and license information are
included in the Resources directory.

Calendar conversions outside the supported dataset
are not guaranteed.

## Privacy

NepaliPatro does not collect, transmit, or sell user data.
Calendar conversion and time calculations are performed
locally on the device.

## Known Limitations

- The dynamic Dock icon updates while the application runs.
- The Finder application icon is static.
- Calendar support is limited to the bundled dataset.
- The application is currently ad-hoc signed and is
  not Apple-notarized.
- Intel and older macOS runtime compatibility require
  additional testing.

## Developer

Anup Parajuli

Website: https://aparajuli.com.np/

## License

MIT License, subject to the original licenses of
third-party resources.

