#!/bin/bash
# Copies the repo (with extgen's generated CMake files, without build outputs) from this laptop to the Windows PC
# (C:\gmx\gmpinchscreens\GMPinchScreens). Run tools/mac/pull_generated.sh first after an extgen run.
set -e
cd "$(dirname "$0")/../../.."
tar cf - --exclude=out --exclude='_work*' --exclude='*.dll' --exclude='*.dylib' --exclude='*.so' --exclude='*.zip' \
  --exclude='*.xcframework' --exclude=.git GMPinchScreens \
  | ssh windowspc "(if not exist C:\gmx\gmpinchscreens mkdir C:\gmx\gmpinchscreens) & cd /d C:\gmx\gmpinchscreens && tar xmf -"
