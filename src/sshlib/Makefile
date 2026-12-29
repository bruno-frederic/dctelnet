# src/sshlib/Makefile -- ssh.library, the SSH engine as an AmigaOS shared library.
#
#   make all          ->  build/68000/ssh.library and build/68020/ssh.library
#   make docker-all   ->  run the "all" target inside the Docker builder image
#   make 68020        ->  one CPU
#   make test         ->  build and test every CPU with local vbcc and volamos
#   make docker-test  ->  build and test every CPU inside Docker
#   make clean
#
# Needs vbcc (vc, vasmm68k_mot, vlink; VBCC below), the NDK 3.2 headers (NDK32_INC below) and Volamos
# CPU variants come from CPUS and
# the per-CPU settings below. Every build carries both multiply loops in
# bn_muladd.s; bignum.c picks the 16-bit one at run time on the 68000 and
# the 68060 (Bn_HasMul64), so no variant needs its own assembler source.
# "?=" lets an environment variable or command line value override it.
VAMOS ?= vamos

# Image based on walkero/docker4amigavbcc, with only the Volamos binary added for tests:
BUILDER_IMAGE ?= ghcr.io/bruno-frederic/vbcc-builder:2.0.0-volamos-0.28.0

.DEFAULT_GOAL := all

# Goals that do not need VBCC or the NDK; all other goals require both.
GOALS_EXCEPTIONS := docker-% clean FORCE
ifneq ($(filter-out $(GOALS_EXCEPTIONS),$(or $(MAKECMDGOALS),$(.DEFAULT_GOAL))),)
  ifeq ($(strip $(VBCC)),)
    $(error VBCC environment variable is not set. Set it to your VBCC installation directory)
  endif
  ifeq ($(strip $(NDK32_INC)),)
    $(error NDK32_INC environment variable is not set. Set it to your AmgiaOS 3.2 NDK Include_H directory.)
  endif
endif

CPUS := 68000 68020 68040 68060
SRC  := ..
# One Makefile variable per CPU: what vc and vasm get besides -cpu.
DIV_68000 := build/68000/ssh_div.o
ASFLAGS_68000 := -m68000
ASFLAGS_68020 := -m68020
ASFLAGS_68040 := -m68040
ASFLAGS_68060 := -m68060

# -DSSH_LIBRARY: random.c locks its pool. -DBN_ASM: bignum.c uses bn_muladd.s.
# The stack check and small data are off: the library runs on its caller's stack.
WARN   := -warn=-1 "-dontwarn=163,166,167,168,170,306,307" -warnings-as-errors
# VBCC's target headers MUST take precedence over the NDK.
# Force this include order here, since it is simpler than customising VBCC's aos68k config file.
CFLAGS := +aos68k $(WARN) -O3 -speed -DSSH_LIBRARY -DBN_ASM \
          -Iinclude -I$(SRC) -I$(SRC)/crypto \
		  -I$(VBCC)/targets/m68k-amigaos/include -I$(NDK32_INC)
# vbcc stops at 30 optimizer passes; the engine needs more at -speed (src/Makefile).
ENGINE_CFLAGS := -maxoptpasses=100

ENGINE_C := $(SRC)/ssh.c $(wildcard $(SRC)/crypto/*.c)
SSH_HEADERS := include/libraries/ssh.h $(SRC)/ssh.h $(wildcard $(SRC)/crypto/*.h)

.PHONY: all clean test test-legacy test-conn-legacy $(CPUS)
all: $(CPUS)

define CPU_RULES
$(1): build/$(1)/ssh.library

build/$(1)/ssh.library: build/$(1)/ssh_romtag.o build/$(1)/ssh_lib.o build/$(1)/ssh_libc.o \
		$(patsubst $(SRC)/%.c,build/$(1)/engine/%.o,$(ENGINE_C)) build/$(1)/bn_muladd.o $$(DIV_$(1))
	vlink -bamigahunk -x -Bstatic -Cvbcc -nostdlib -o $$@ $$^
	@echo "[OK] $$@ ($$$$(wc -c < $$@) bytes)"

# The ROM tag first: no startup code, the first hunk starts with it.
build/$(1)/ssh_romtag.o: ssh_romtag.asm Makefile
	@mkdir -p build/$(1)
	vasmm68k_mot -quiet -Fhunk $$(ASFLAGS_$(1)) -o $$@ $$<

build/$(1)/ssh_div.o: ssh_div.asm Makefile
	@mkdir -p build/$(1)
	vasmm68k_mot -quiet -Fhunk $$(ASFLAGS_$(1)) -o $$@ $$<

build/$(1)/bn_muladd.o: $(SRC)/crypto/bn_muladd.s Makefile
	@mkdir -p build/$(1)
	vasmm68k_mot -quiet -Fhunk -nowarn=62 $$(ASFLAGS_$(1)) -o $$@ $$<

build/$(1)/ssh_%.o: ssh_%.c $$(SSH_HEADERS) Makefile
	@mkdir -p build/$(1)
	vc $$(CFLAGS) -cpu=$(1) -c -o $$@ $$<

build/$(1)/engine/%.o: $(SRC)/%.c $$(SSH_HEADERS) Makefile
	@mkdir -p $$(dir $$@)
	vc $$(CFLAGS) $$(ENGINE_CFLAGS) -cpu=$(1) -c -o $$@ $$<
endef
$(foreach c,$(CPUS),$(eval $(call CPU_RULES,$(c))))

# Under vamos on a LIBS: assign of its own (a copy of the built 68000 library).
TEST_CPU ?= 68000
# vamos has no 68060 model; the 68040 one runs the 68060 build. It then
# reports a 68040, so the 060 multiply pick (Bn_HasMul64) is tested on the
# host (tests/test_crypto.c), not here.
VAMOS_CPU := $(if $(filter 68060,$(TEST_CPU)),68040,$(TEST_CPU))
test-legacy: build/$(TEST_CPU)/ssh.library
	@mkdir -p build/test/LIBS
	cp build/$(TEST_CPU)/ssh.library build/test/LIBS/ssh.library
	vc $(CFLAGS) -cpu=$(TEST_CPU) -Iinclude -o build/test/ssh_lib_test test/ssh_lib_test.c
	$(VAMOS) -C $(VAMOS_CPU) -V sshtest:$(CURDIR)/build/test -V sshrec:$(abspath $(CURDIR)/../../tests/ssh_sessions) -a LIBS:sshtest:LIBS \
		sshtest:ssh_lib_test sshrec:curve25519_password_rekey.bin

# The application's side: ../sshconn.c itself (DCTelnet.h and all) with the
# requesters, console and sockets replaced (test/sshconn_test.c), run once
# with ssh.library in LIBS: and once with an empty LIBS: (a directory of its
# own: vamos finds the library in a sibling LIBS directory otherwise).
APP_INC := -I$(SRC) -I$(SRC)/third_party/retro32-term -I$(SRC)/third_party/Xem/INCLUDE \
           -I$(SRC)/third_party/Xpr/include -I$(SRC)/third_party/netinclude \
           -I$(SRC)/third_party/ReqTools/include
test-conn-legacy: build/$(TEST_CPU)/ssh.library
	@mkdir -p build/test/LIBS build/test-nolib/LIBS
	cp build/$(TEST_CPU)/ssh.library build/test/LIBS/ssh.library
	vc +aos68k $(WARN) -O3 -cpu=$(TEST_CPU) -DBUILD_HASH=test -DCOMPILER_STRING=test $(APP_INC) -Iinclude \
		-I$(VBCC)/targets/m68k-amigaos/include -I$(NDK32_INC) \
		-o build/test/sshconn_test test/sshconn_test.c $(SRC)/sshconn.c $(SRC)/knownhosts.c
	$(VAMOS) -C $(VAMOS_CPU) -V sshtest:$(CURDIR)/build/test -a LIBS:sshtest:LIBS sshtest:sshconn_test present
	cp build/test/sshconn_test build/test-nolib/sshconn_test
	$(VAMOS) -C $(VAMOS_CPU) -V sshtest:$(CURDIR)/build/test-nolib -a LIBS:sshtest:LIBS sshtest:sshconn_test missing

test: $(addprefix test-cpu-,$(CPUS))
	@test -n "$(strip $(CPUS))" || { echo "CPUS must not be empty" >&2; exit 1; }

# Volamos test target, used by DCTelnet CI. It supports all CPU models, including the 68060.
# Volamos expects the executable's host filesystem path, not an Amiga path.
define CPU_TEST_RULES
.PHONY: test-cpu-$(1)
test-cpu-$(1): build/$(1)/ssh.library
	@echo "=========================== Test $1 =================================="
	@mkdir -p build/test/$(1)/LIBS build/test-nolib/$(1)/LIBS
	@cp build/$(1)/ssh.library build/test/$(1)/LIBS/ssh.library

	@echo "--- Checks the SSH library API and the start of a recorded SSH session: ---"
	vc $$(CFLAGS) -cpu=$(1) -Iinclude -o build/test/$(1)/ssh_lib_test test/ssh_lib_test.c
	volamos --cpu $(1) -V sshtest:build/test/$(1) -V sshrec:../../tests/ssh_sessions -a LIBS:sshtest:LIBS \
		build/test/$(1)/ssh_lib_test sshrec:curve25519_password_rekey.bin

#	The application's side:
	@echo "--- Checks that the application starts and closes an SSH session using the library: ---"
	vc +aos68k $$(WARN) -O3 -cpu=$(1) -DBUILD_HASH=test -DCOMPILER_STRING=test $$(APP_INC) -Iinclude \
		-I$$(VBCC)/targets/m68k-amigaos/include -I$$(NDK32_INC) \
		-o build/test/$(1)/sshconn_test test/sshconn_test.c $$(SRC)/sshconn.c $$(SRC)/knownhosts.c
	volamos --cpu $(1) -V sshtest:build/test/$(1) -a LIBS:sshtest:LIBS \
		build/test/$(1)/sshconn_test present

	@echo "--- Checks that the app reports a missing library without attempting a connection: ---"
	@cp build/test/$(1)/sshconn_test build/test-nolib/$(1)/sshconn_test
	volamos --cpu $(1) -V sshtest:build/test-nolib/$(1) -a LIBS:sshtest:LIBS \
		build/test-nolib/$(1)/sshconn_test missing
endef
$(foreach c,$(CPUS),$(eval $(call CPU_TEST_RULES,$(c))))

clean:
	rm -rf build

# Proper user IDs avoid git warnings about safe.directory. GNU stat uses -c ; BSD stat uses -f
DOCKER_USER ?= $(shell stat -c '%u:%g' Makefile 2>/dev/null || stat -f '%u:%g' Makefile)

# Run the matching target inside Docker (e.g. docker-foo runs make foo).
docker-%: FORCE
	docker run --user $(DOCKER_USER) -q --rm -v "../..:/work" --workdir /work/src/sshlib \
		--entrypoint "" "$(BUILDER_IMAGE)" \
			 make IN_DOCKER=1 "$*"

# "FORCE:" target forces docker-% targets to run even if a matching "docker-..." file exists.
# Do not declare docker-% as .PHONY: GNU Make treats .PHONY prerequisites as literal names.
.PHONY: FORCE
FORCE:
