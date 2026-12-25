# Shared rules. The Makefile sets TESTS and SRC_<test>, then includes this file.
# Each test is one module, <test>, built from SRC_<test> and run inside build/.
IVERILOG ?= iverilog
VVP ?= vvp
COMMON := sim/
SHELL := /bin/bash

.PHONY: test clean $(TESTS)
test: $(TESTS)

$(TESTS): %: build/%.vvp
	@printf '%-14s %-29s ' $(notdir $(CURDIR)) $*
	@cd build && set -o pipefail && $(VVP) -n $*.vvp | tee $*.log && grep -q '^PASS' $*.log

.SECONDEXPANSION:
build/%.vvp: $$(SRC_$$*) $(COMMON)check.vh $(TEST_DEPS)
	@mkdir -p build
	@$(IVERILOG) -g2005-sv -Wall -Wno-timescale -Wno-implicit -Wno-sensitivity-entire-array -I $(COMMON) -s $* -o $@ $(SRC_$*)

clean:
	rm -rf build
