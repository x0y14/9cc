#!/bin/bash

# The compiler emits AArch64 (arm64) assembly using macOS/Darwin conventions
# (a leading-underscore `_main` symbol). Pick a build+run strategy for the host:
#   - macOS/arm64: assemble & run natively with `cc`.
#   - Linux x86_64 (e.g. Cloud Agent): cross-assemble with the aarch64 toolchain
#     and run under qemu user-mode emulation. `main` is aliased to `_main` at
#     link time so the ELF C runtime can find the entry point.
if command -v aarch64-linux-gnu-gcc >/dev/null 2>&1 && command -v qemu-aarch64 >/dev/null 2>&1; then
	build() { aarch64-linux-gnu-gcc -static tmp.s -Wl,--defsym,main=_main -o tmp; }
	run() { qemu-aarch64 ./tmp; }
else
	build() { cc -o tmp tmp.s; }
	run() { ./tmp; }
fi

assert() {
	expected="$1"
	input="$2"

	./9cc "$input" > tmp.s
	build
	run
	actual="$?"

	if [ "$actual" = "$expected" ]; then
		echo "$input => $actual"
	else
		echo "$input => $expected expected, but got $actual"
		exit 1
	fi
}

assert 0 0
assert 42 42
assert 5 "1+2+2"
assert 5 "10-7+2"
assert 3 " 1 + 3 + 5 - 4 -2"
assert 47 "5+6*7"
assert 15 "5*(9-6)"
assert 4 "(3+5)/2"

echo OK
