#!/usr/bin/env bash
# Build the alpaca fuzz harnesses (sanitized) and the upstream doctest suite (normal flags).
set -euo pipefail
[ -n "${SOURCE_DATE_EPOCH:-}" ] || unset SOURCE_DATE_EPOCH
: "${SANITIZER_FLAGS=-fsanitize=address,undefined -fno-sanitize-recover=all -fno-omit-frame-pointer}"
: "${DEBUG_FLAGS:=-g -gdwarf-3}"
: "${CC:=clang}" ; : "${CXX:=clang++}" ; : "${LIB_FUZZING_ENGINE:=-fsanitize=fuzzer}"
: "${MAYHEM_JOBS:=$(nproc)}"
: "${COVERAGE_FLAGS=}"
export SANITIZER_FLAGS DEBUG_FLAGS CC CXX LIB_FUZZING_ENGINE MAYHEM_JOBS COVERAGE_FLAGS
cd "$SRC"

# Header-only library: nothing to compile for the project itself; the harnesses instantiate it
# with $SANITIZER_FLAGS, so the fuzzed code is instrumented.
OBJ=/tmp/alpaca-fuzz-obj
mkdir -p "$OBJ"
$CXX $SANITIZER_FLAGS $DEBUG_FLAGS -c mayhem/lsan_off.cc -o "$OBJ/lsan_off.o"
$CC $SANITIZER_FLAGS $DEBUG_FLAGS -c "$STANDALONE_FUZZ_MAIN" -o "$OBJ/standalone_main.o"

for t in fuzz_default fuzz_fixed fuzz_options fuzz_misc; do
  $CXX -std=c++17 -O1 $SANITIZER_FLAGS $DEBUG_FLAGS -Iinclude -c "mayhem/$t.cc" -o "$OBJ/$t.o"
  $CXX $SANITIZER_FLAGS $DEBUG_FLAGS $LIB_FUZZING_ENGINE "$OBJ/$t.o" "$OBJ/lsan_off.o" -o "/mayhem/$t"
  $CXX $SANITIZER_FLAGS $DEBUG_FLAGS "$OBJ/$t.o" "$OBJ/standalone_main.o" "$OBJ/lsan_off.o" -o "/mayhem/$t-standalone"
done

# Upstream's doctest suite, NORMAL flags, out of tree (build/ is gitignored via mayhem/.gitignore rule below).
cmake -S . -B build -DALPACA_BUILD_TESTS=ON -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_CXX_FLAGS="$COVERAGE_FLAGS"
cmake --build build -j"$MAYHEM_JOBS"
