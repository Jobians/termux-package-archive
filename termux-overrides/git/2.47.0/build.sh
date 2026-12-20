#!/bin/bash
set -e
ROOT="$GITHUB_WORKSPACE/termux-packages/packages"
sed -i 's|https://dlcdn.apache.org/apr/apr-1.7.5.tar.bz2|https://archive.apache.org/dist/apr/apr-1.7.5.tar.bz2|' "$ROOT/apr/build.sh"
sed -i 's|https://downloads.apache.org/apr/apr-util-1.6.3.tar.gz|https://archive.apache.org/dist/apr/apr-util-1.6.3.tar.gz|' "$ROOT/apr-util/build.sh"
sed -i 's|https://downloads.apache.org/subversion/subversion-1.14.4.tar.bz2|https://archive.apache.org/dist/subversion/subversion-1.14.4.tar.bz2|' "$ROOT/subversion/build.sh"
