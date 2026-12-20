#!/bin/bash
ROOT="$GITHUB_WORKSPACE/termux-packages/packages"
FOOT_BUILD="$GITHUB_WORKSPACE/termux-packages/x11-packages/foot/build.sh"
sed -i 's/148b0b545ca37e15b877ff9f6a768a4ce6feb0ed256f8a5f853cb2e16e3323c1/aa537908dff8a573adb68137974f8b317eed3b779d3e6954da84e0baff7b13a0/' "$FOOT_BUILD"
grep -q 'aa537908dff8a573adb68137974f8b317eed3b779d3e6954da84e0baff7b13a0' "$FOOT_BUILD"
sed -i 's|https://dlcdn.apache.org/apr/apr-1.7.5.tar.bz2|https://archive.apache.org/dist/apr/apr-1.7.5.tar.bz2|' "$ROOT/apr/build.sh"
sed -i 's|https://downloads.apache.org/apr/apr-util-1.6.3.tar.gz|https://archive.apache.org/dist/apr/apr-util-1.6.3.tar.gz|' "$ROOT/apr-util/build.sh"
sed -i 's|https://downloads.apache.org/subversion/subversion-1.14.4.tar.bz2|https://archive.apache.org/dist/subversion/subversion-1.14.4.tar.bz2|' "$ROOT/subversion/build.sh"
