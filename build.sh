#!/bin/bash
set -e

cd "$(dirname "$0")"

echo "Compiling NepaliPatro..."

swiftc Sources/*.swift \
    -o NepaliPatro \
    -framework Cocoa

echo "Build successful."

pkill -x NepaliPatro 2>/dev/null || true

nohup ./NepaliPatro > /tmp/NepaliPatro.log 2>&1 &

echo "NepaliPatro launched."
echo "Process ID: $!"
