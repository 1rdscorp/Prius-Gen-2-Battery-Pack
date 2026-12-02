#!/bin/bash
# Batocera "Ports" launcher for VOLT SURGE (alternative to the pygame system).
# Put this file in /userdata/roms/ports/ and voltsurge.pygame in /userdata/roms/ports/volt-surge/
cd "$(dirname "$0")/volt-surge" || exit 1
exec python3 ./voltsurge.pygame "$@"
