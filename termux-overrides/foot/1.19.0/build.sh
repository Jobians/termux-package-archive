#!/bin/bash
set -e

BUILD="$GITHUB_WORKSPACE/termux-packages/x11-packages/foot/build.sh"

sed -i \
  's/148b0b545ca37e15b877ff9f6a768a4ce6feb0ed256f8a5f853cb2e16e3323c1/aa537908dff8a573adb68137974f8b317eed3b779d3e6954da84e0baff7b13a0/' \
  "$BUILD"

grep -q 'aa537908dff8a573adb68137974f8b317eed3b779d3e6954da84e0baff7b13a0' "$BUILD"
