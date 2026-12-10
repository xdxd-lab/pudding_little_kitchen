#!/bin/sh
# Run only against an independently prepared, isolated source copy.
set -eu
if [ "$#" -ne 1 ]; then
  echo "Usage: $0 ISOLATED_SOURCE_DIRECTORY" >&2
  exit 2
fi
cd "$1"
# Tests provide their own DOM/storage substitutes. Native Node Web Storage
# exposes accessor descriptors incompatible with this snapshot's property mocks.
NODE_OPTIONS="${NODE_OPTIONS:+$NODE_OPTIONS }--no-experimental-webstorage" npm test
