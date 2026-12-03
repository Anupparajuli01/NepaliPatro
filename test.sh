#!/bin/bash

set -e

cd "$(dirname "$0")"

echo "Compiling calendar tests..."

swiftc \
    Sources/NepaliCalendar.swift \
    Tests/CalendarTests.swift \
    -o CalendarTests

trap 'rm -f CalendarTests' EXIT

echo "Running calendar tests..."

./CalendarTests
