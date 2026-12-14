#!/bin/bash
# Builds tests/core_test.cpp with the sanitizers and runs it without threads, then with GMJobs' threads when its sources lie
# beside this repo. Linux or macOS. Usage: tests/run.sh [rounds] | tests/run.sh bench
cd "$(dirname "$0")/.." || exit 1
SRC=source/GMVoxel_gml/extensions/GMVoxel/source
JOBS=../GMJobs/source/GMJobs_gml/extensions/GMJobs/source
OUT=${GMVOXEL_TEST_OUT:-/tmp/gmvoxel_test}
CXX=${CXX:-clang++}; CC=${CC:-clang}
mkdir -p "$OUT"
FLAGS="-std=c++17 -Wall -Wextra -Wno-missing-field-initializers -g -ffp-contract=off -pthread"
INC="-I$SRC/src/core -I$SRC/src/include -I$SRC/third_party -I$SRC/third_party/miniz"

build() { # name, flags
    local o="$OUT/$1"
    mkdir -p "$o/lib"
    [ -e "$o/miniz.o" ] || $CC -w -O2 $2 -fPIC $INC -c $SRC/third_party/gmvoxel_miniz.c -o "$o/miniz.o" || exit 1
    [ "$o/vx_core.stamp" -nt $SRC/src/core/vx_core.h ] || rm -f "$o"/vx_*.o "$o"/core_test.o
    for f in $SRC/src/core/*.cpp tests/core_test.cpp; do
        t="$o/$(basename "$f" .cpp).o"
        [ "$t" -nt "$f" ] || echo "$CXX $FLAGS $2 $INC -c $f -o $t"
    done | xargs -P 4 -I{} sh -c '{}' || exit 1
    touch "$o/vx_core.stamp"
    $CXX $2 -pthread "$o"/*.o -ldl -o "$o/test" || exit 1
    if [ -d "$JOBS/src" ] && [ ! -e "$o/lib/libGMJobs.so" ]; then
        $CC -w -O2 $2 -fPIC -fvisibility=hidden -I$JOBS/third_party/miniz -c $JOBS/third_party/gmjobs_miniz.c -o "$o/lib/miniz.o" &&
            $CXX -std=c++17 -w $2 -fPIC -fvisibility=hidden -shared -pthread -I$JOBS/src/include -I$JOBS/src/core -I$JOBS/third_party \
                -I$JOBS/third_party/miniz $JOBS/src/core/*.cpp "$o/lib/miniz.o" -Wl,-soname,libGMJobs.so -o "$o/lib/libGMJobs.so"
    fi
}
run() { LD_LIBRARY_PATH="$OUT/$1/lib" "$OUT/$1/test" $2 $3; }

if [ "$1" = bench ]; then
    build fast -O2
    run fast bench
    exit
fi
build fast -O2
run fast alone "${1:-1}" || exit 1
[ -e "$OUT/fast/lib/libGMJobs.so" ] && { run fast threads "${1:-1}" || exit 1; }
build safe "-O1 -fsanitize=address,undefined -fno-sanitize-recover=undefined"
run safe alone "${1:-1}" || exit 1
if [ -e "$OUT/safe/lib/libGMJobs.so" ]; then
    run safe threads "${1:-1}" || exit 1
    build race "-O1 -fsanitize=thread"
    run race threads 1 || exit 1
fi
echo "all good"
