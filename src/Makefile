# Makefile for building with VBCC or GCC
#
# Official build (also used by GitHub CI workflow):
#   Run "make ci" from "src" folder.
#   Requires GNU Make and Docker (plus WSL on Windows), but no locally installed C compiler.
#   Outputs binaries under build/vbcc-680x0-...
#
# Local builds with compiler toolchain installed:
#   Run from "src" with the selected compiler toolchain installed and its bin directory first in
#   PATH. Use PowerShell on Windows.
# make                    ->  build 68000 & 68020 release binaries with VBCC
# make TOOLCHAIN=gcc      ->  build 68000 & 68020 release binaries with GCC
# make 68000              ->  build only 68000 release binary
# make debug              ->  build 68000 & 68020 debug binaries
# make docker-debug       ->  build only 68000 debug binary inside the Docker build container
# make DEBUG=yes 68000    ->  build only 68000 debug binary
# make xemviewdata        ->  build xemviewdata.library with m68k-linux-gnu-gcc & elf2hunk.py
# make ibmcon             ->  build ibmcon.device binary with VASM inside the Docker build container
# make DEBUG=yes clean    ->  clean debug binaries
# make clean              ->  clean release binaries
# make allclean           ->  clean debug & release binaries, ibmcon, sshlib, xemviewdata
# make docs-check         ->  check that docs/DCTelnet.readme and DCTelnet.guide are up to date
#
# Tested on Windows with:
#   VBCC 0.9h patch 3
#   Bebbo's Amiga-GCC 6.5.0b
#   GNU Make 4.2.90 built for Windows32 & 4.4.1 built for x86_64-pc-msys
#
# Notes:
#  - Put the selected toolchain's bin directory first in PATH.
#    Otherwise, commands from the other toolchain may be picked up instead.
#  - On Windows, Bebbo's Amiga-GCC 6.5.0b replaces GNU Make with a patched executable that is
#    unreliable with current versions of GNU Make. Restore the original executable from the GCC
#    toolchain before building:
#      copy amiga-gcc\bin\_make.exe amiga-gcc\bin\make.exe
#
# Include path configuration with VBCC:
#  - For local builds without Docker under Windows/Linux, set NDK32_INC and NET_INC environment variables.
#      NDK32_INC : /path/to/NDK3.2R4/Include_H
#      NET_INC   : /path/to/Roadshow-SDK/netinclude
#
#  - The Docker builder used by "make ci" defines NDK32_INC and NET_INC automatically.
#
#  - On Windows, if either variable is unset, Makefile falls back to its corresponding legacy default:
#      NDK32_INC : $(VBCC)/NDK3.2R4/Include_H
#      NET_INC   : third_party/netinclude
#
#  - TODO: On MacOS
#
#  - On AmigaOS, add the following paths to the "vincludeos3:" assign in this order:
#      assign >NIL: vincludeos3:  <path/to/NDK3.2R4>/Include_H       ADD
#      assign >NIL: vincludeos3:  <path/to/Roadshow-SDK>/netinclude  ADD
#      assign >NIL: vincludeos3:  third_party/ReqTools/include       ADD
$(info =========================== make $(MAKECMDGOALS) ==================================)

# vbcc or gcc
TOOLCHAIN ?= vbcc
CPU       ?= 68000

ifeq ($(OS),Windows_NT)
	NDK32_INC ?= $(VBCC)/NDK3.2R4/Include_H
	NET_INC   ?= third_party/netinclude
else
	OS = $(shell uname -s)
endif

ifeq ($(TOOLCHAIN),gcc)
#	These variables are not set in AmigaDev GCC builder image but CROSS_ROOT is defined:
	export NDK32_INC=$(CROSS_ROOT)/m68k-amigaos/ndk-include
	export NET_INC=$(NDK32_INC)
endif

INCLUDES := \
	-I$(NDK32_INC) \
	-I$(NET_INC) \
	-Ithird_party/retro32-term \
	-Ithird_party/vtcon/engine \
	-Ithird_party/vtcon/render \
	-Ithird_party/Xem/INCLUDE \
	-Ithird_party/Xpr/include \
	-Isshlib/include

ifeq ($(MAKECMDGOALS),build)
  ifeq ($(strip $(NDK32_INC)),)
    $(error NDK32_INC environment variable is not set. Set it to your AmgiaOS 3.2 NDK Include_H directory.)
  endif
  ifeq ($(strip $(NET_INC)),)
    $(error NET_INC environment variable is not set. Set it to your Roadshow SDK netinclude directory.)
  endif
endif

ifeq ($(OS),Windows_NT)
#    Windows-specific: PowerShell accepts '/' as path separator which eases cross-platform Makefile,
#    but disallows backslash line continuation. Thus, all commands MUST fit on a SINGLE line.
#    Helper functions below operate on multiple paths in one call
	SHELL       := powershell.exe
	.SHELLFLAGS := -NoProfile -NoLogo -NonInteractive -ExecutionPolicy bypass -Command
	RM    := function rmps{ foreach ($$f in $$args){rm -Literal $$f -EA Silent} } ; rmps
	CP:=cp
	TOUCH := $$null = New-Item -ItemType File -Force -Path
	MKDIR := function mdps{ foreach ($$f in $$args){$$null = mkdir -Force -Path  $$f} } ; mdps
#   PODMAN_USERNS=keep-id needed when podman is used instead of docker:
	DOCKER := wsl -- env PODMAN_USERNS=keep-id  docker
	STAT   := wsl stat
	NULL   := $$null
	AMIGADATE = $(shell Get-Date -Format 'd.M.yyyy')
else
	RM:=rm -f
	CP:=cp -p
	TOUCH:=touch
	MKDIR := mkdir -p
	DOCKER := env PODMAN_USERNS=keep-id  docker
	STAT   := stat
	NULL   := /dev/null
	AMIGADATE = $(shell date +"%-d.%-m.%Y")
endif

ifeq ($(TOOLCHAIN),vbcc)
#	Image based on walkero/docker4amigavbcc, with only the Volamos binary added for tests:
	BUILDER_IMAGE ?= ghcr.io/bruno-frederic/vbcc-builder:2.0.0-volamos-0.28.0

  ifeq ($(MAKECMDGOALS),build)
    ifeq ($(strip $(VBCC)),)
      $(error VBCC environment variable is not set. Set it to your VBCC installation directory)
    endif
  endif

	CC              := vc
#	Do not use spaces, which causes problems:
	COMPILER_STRING := VBCC-$(word 2,$(shell vbccm68k 2>$(NULL)))
#	VBCC's customized headers MUST take priority over the NDK, ReqTools, and project headers:
#	Force this include order here, since it is simpler than customising VBCC's aos68k config file.
	INCLUDES        := -I$(VBCC)/targets/m68k-amigaos/include  $(INCLUDES)  -Ithird_party/ReqTools/include
	WARN            := -warn=-1 "-dontwarn=163,166,167,168,170,307,65" -warnings-as-errors	# TODO re-enable warning #65
	CFLAGS          := +aos68k $(WARN) -cpu=$(CPU)
#		No -stack-check: vbcc checks SP against the MAIN task's stack bottom only, and code run
#		by a second process (the Connecting window, CreateNewProc) then "overflows" and calls
#		exit() from that process: the machine resets (tests/Makefile check-debug-stack).
		DEBUG_CFLAGS    := -g -D_DEBUG
		RELEASE_CFLAGS  := -O3 -speed
	ASRCS           :=
else ifeq ($(TOOLCHAIN),gcc)
	BUILDER_IMAGE := amigadev/crosstools:m68k-amigaos-gcc10

	CC              := m68k-amigaos-gcc
	COMPILER_STRING := GCC-v$(shell m68k-amigaos-gcc -dumpfullversion 2>$(NULL))
#	TODO: Review the temporarily disabled GCC warnings below one by one and fix code to enable them
	WARN            := -Wall -Wextra -Werror \
                       -Wno-unused-value \
                       -Wno-switch -Wno-return-type \
                       -Wno-implicit-fallthrough \
                       -Wno-sign-compare \
                       -Wno-discarded-qualifiers \
                       -Wno-unused-parameter \
                       -Wno-attributes \
	                   -Wno-pointer-sign -Wno-parentheses -Wno-missing-braces # These 3 warnings cannot be re-enabled.
	CFLAGS          := -mcrt=nix20 $(WARN) -m$(CPU)
		DEBUG_CFLAGS    := -g -D_DEBUG -fstack-check
		RELEASE_CFLAGS  := -O3
	ASRCS           :=
else
	$(error Invalid TOOLCHAIN value '$(TOOLCHAIN)'; choose 'vbcc' or 'gcc')
endif

BUILD_HASH := $(shell git rev-parse --short HEAD 2>$(NULL))

CFLAGS += -D"COMPILER_STRING=$(COMPILER_STRING)-$(OS)" -DBUILD_HASH=$(BUILD_HASH) -D"AMIGADATE=$(AMIGADATE)"  $(INCLUDES)


TARGET     := DCTelnet
SRCS       := DCTelnet.c connect.c guis.c Xfer.c Xem_wrapper.c requesters.c utils.c prefs.c prefs_file.c \
              petscii_screencode.c petscii_fallback.c petscii_keymap.c petscii_dispatch.c site_prefs.c palette.c \
              screenfont.c progdir.c shipped.c listsel.c textedit.c dsr.c keys.c clip.c charset.c ansiscan.c ticks.c renderer.c waitfor.c rexxcmd.c rlogin.c ansimusic.c sound.c booklist.c sshconn.c knownhosts.c connectaddr.c vtpersonality.c vtpens.c vtinput.c glyphraster.c \
              third_party/vtcon/engine/vtengine.c third_party/vtcon/render/glyphmap.c
DEPS       := vtbuiltin.c third_party/vtcon/engine/vtengine.h third_party/vtcon/render/glyphmap.h abook.h connect.h DCTelnet.h DCTelnet-debug.h DCTelnet-protocol.h third_party/retro32-term/term-engine.c edit.h fkey.h guis.h Xfer.h Xem_wrapper.h requesters.h utils.h prefs.h prefs_file.h site_prefs.h palette.h screenfont.h progdir.h shipped.h listsel.h textedit.h dsr.h keys.h clip.h charset.h ansiscan.h ticks.h waitfor.h rexxcmd.h rlogin.h ansimusic.h sound.h booklist.h sshconn.h knownhosts.h sshlib/include/libraries/ssh.h connectaddr.h renderer.h vtpersonality.h vtpens.h vtinput.h glyphraster.h
INSTALLDIR := ../tests/installed/DCTelnet

# OBJ subdir depends on TOOLCHAIN and DEBUG flag (use DEBUG=yes to enable)
OBJ_SUFFIX ?= release
ifeq ($(DEBUG),yes)
	CFLAGS += $(DEBUG_CFLAGS)
	OBJ_SUFFIX := debug
else
	CFLAGS += $(RELEASE_CFLAGS)
	OBJ_SUFFIX := release
endif

# final OBJDIR depends on TOOLCHAIN, CPU and OBJ_SUFFIX
OBJDIR     := ../build/$(TOOLCHAIN)-$(CPU)-$(OBJ_SUFFIX)
OBJS       := $(SRCS:%.c=$(OBJDIR)/%.o) $(ASRCS:%.s=$(OBJDIR)/%.o)
TARGET_EXE := $(OBJDIR)/$(TARGET).$(CPU)
MAKEFILE_UPTODATE=$(OBJDIR)/Makefile.uptodate


# make treats a phony target as always out-of-date and runs its recipe when requested.
.PHONY: all clean allclean debug release ci docker-debug docker-release xemviewdata ibmcon sshlib tests package docs-check

all: $(MAKEFILE_UPTODATE) 68000 68020

68000:
	$(MAKE) CPU=68000 build

68020:
	$(MAKE) CPU=68020 build

build: $(TARGET_EXE)



# Setting properly the user avoids git warnings about safe.directory: Owner of this checkout.
# "?=" lets an environment variable or command line value override it.
ifeq ($(OS),Windows_NT) # WSL's stat supports the -c format used here.
    DOCKER_USER ?= $(shell $(STAT) -c '%u:%g' Makefile)
else  # GNU stat takes -c, BSD stat (macOS) takes -f.
    DOCKER_USER ?= $(shell $(STAT) -c '%u:%g' Makefile 2>/dev/null || $(STAT) -f '%u:%g' Makefile)
endif

# Recursive assignment with "=" so target-specific INTERACTIVE is expanded when the recipe runs:
DOCKER_RUN = $(DOCKER) run $(INTERACTIVE) --user $(DOCKER_USER) -q --rm --volume "./..:/opt/code" --workdir /opt/code/src "$(BUILDER_IMAGE)"

# "ci" target matches the behavior implemented in the GitHub Actions workflow.
# Keep in sync with `.github/workflows/build.yml`.
ci: docs-check  docker-debug  docker-release  xemviewdata  ibmcon  sshlib  tests  package

# docs/DCTelnet.readme and docs/DCTelnet.guide are generated by tools/sync_docs.py.
docs-check:
	$(info =========================== make docs-check ==================================)
	python3 ../tools/sync_docs.py --check

docker-debug:
	$(DOCKER_RUN) make TOOLCHAIN=$(TOOLCHAIN) BUILD_HASH=$(BUILD_HASH) DEBUG=yes 68000

debug:
	$(MAKE) DEBUG=yes all

docker-release:
	$(DOCKER_RUN) make TOOLCHAIN=$(TOOLCHAIN) BUILD_HASH=$(BUILD_HASH) all

release:
	$(MAKE) all

xemviewdata:
	$(info =========================== make xemviewdata ==================================)
ifeq ($(OS),Darwin)
	$(MAKE) CROSS=m68k-elf- -C third_party/xemviewdata
else
	$(MAKE) -C third_party/xemviewdata
endif

ibmcon:
	$(info =========================== make ibmcon ==================================)
	$(DOCKER_RUN) make -C third_party/ibmcon

# Where the builder keeps vbcc and the SDKs: the Docker image paths by default.
# "make host-ci" points them at a host copy of the same toolchain.
CI_VBCC := /opt/vbcc
CI_SDK  := /opt/sdk

# ssh.library for every CPU. The builder's vbcc and NDK replace the sshlib/Makefile defaults.
sshlib:
	$(info =========================== make sshlib ==================================)
	$(DOCKER_RUN) make -C sshlib all VBCC=$(CI_VBCC) NDK32_INC=$(CI_SDK)/NDK3.2/Include_H

tests:
	$(info =========================== make tests ==================================)
	$(DOCKER_RUN) make -C ../tests
	$(DOCKER_RUN) make -C third_party/xemviewdata  test
	$(DOCKER_RUN) make -C sshlib test

package:
	$(info =========================== make package ==================================)
	$(DOCKER_RUN) env TOOLCHAIN=$(TOOLCHAIN) sh ../build/package.sh

# "make ci" without Docker: the same steps, run on the host with a copy of the
# builder's toolchain (vbcc 0.9hP3, vasm 2.0f, vlink 0.18a, NDK 3.2, Roadshow
# netinclude) that ../build/host-toolchain.sh installs in HOST_TOOLCHAIN.
# The Docker "make ci" stays the reference build (AGENTS.md).
ifeq ($(shell uname -s),Darwin)
HOST_TOOLCHAIN ?= $(HOME)/Library/Caches/dctelnet-toolchain
else
HOST_TOOLCHAIN ?= $(HOME)/.cache/dctelnet-toolchain
endif
host-ci: CI_VBCC := $(HOST_TOOLCHAIN)/opt/vbcc
host-ci: CI_SDK  := $(HOST_TOOLCHAIN)/opt/sdk
host-ci: DOCKER_RUN = env VBCC=$(CI_VBCC) PATH="$(CI_VBCC)/bin:$$PATH" NDK32_INC=$(CI_SDK)/NDK3.2/Include_H NET_INC=$(CI_SDK)/Roadshow-SDK/netinclude
host-ci: host-toolchain-check ci

host-toolchain-check:
	@test -x $(HOST_TOOLCHAIN)/opt/vbcc/bin/vbccm68k || { echo "No host toolchain in $(HOST_TOOLCHAIN): run sh ../build/host-toolchain.sh"; exit 1; }
	@command -v volamos >/dev/null || { echo "Volamos not found in PATH. Install it: https://sidick.github.io/volamos/latest/Installation/" >&2; exit 1; }

# for debugging builder container
enter-builder: INTERACTIVE := --interactive --tty
enter-builder:
	$(DOCKER_RUN) bash

# Add "show_env" to target "build:" prerequisites for debugging runners and containers
show_env:
ifeq ($(OS),Windows_NT)
	-@echo Windows_NT
	-@whoami
else
	-@grep PRETTY_NAME= /etc/*release
	-@id
	-@env | sort
	-pwd
	-ls -ln       | head
	-ls -ln ..    | head
	-ls -ln ../.. | head
endif
	@echo ---

.PHONY: check-submodules
all 68000 68020 docker-debug docker-release package build tests install ibmcon xemviewdata: | check-submodules
check-submodules:
	$(eval OUTPUT := $(shell git submodule status --recursive))
	$(eval OUTDATED := $(filter +% -% U%, $(OUTPUT)))
	$(if $(OUTDATED), \
		$(error Submodules are not up to date, run: "git submodule update --init --recursive"), \
		$(info  OK: all submodules are up to date) \
	)

LIBS := -lamiga     # needed for NewObject() in guis.c. It is a varargs stub for NewObjectA().

$(TARGET_EXE): $(OBJS)
	@echo "------------- Link $@ --------------------"
# $^   -> all dependants files (= all OBJ .o files)
	$(CC) $(CFLAGS) -o $@  $^ $(LIBS)


$(OBJDIR)/%.o: %.c $(DEPS) | $(OBJDIR)
	@echo "------------- $@ --------------------"
# '|' makes $(OBJDIR) an order-only prerequisite: ensures exists but ignores its timestamp.
# $<   -> first dependant file (=%c)
	$(CC) $(CFLAGS) -o $@  -c $<


$(OBJDIR)/%.o: %.s | $(OBJDIR)
	@echo "------------- $@ --------------------"
	$(CC) $(CFLAGS) -o $@  -c $<


$(OBJDIR):
	@echo "------------- mkdir $@ --------------------"
	$(MKDIR) $@

# vtcon's engine (third_party/vtcon) builds into its source layout.
$(OBJS): | $(OBJDIR)/third_party/vtcon/engine $(OBJDIR)/third_party/vtcon/render

ifeq ($(TOOLCHAIN),vbcc)
# vtcon's portable C lays structs out for readability (warning 306: padding).
$(patsubst %.c,$(OBJDIR)/%.o,$(filter third_party/vtcon/%,$(SRCS))): CFLAGS += -dontwarn=306
endif

$(OBJDIR)/third_party/vtcon/engine $(OBJDIR)/third_party/vtcon/render: | $(OBJDIR)
	$(MKDIR) $@

$(INSTALLDIR):
	@echo "------------- mkdir $@ --------------------"
	$(MKDIR) $@

# This target builds only the 68000 release binaries:
.PHONY: install
install: $(TARGET_EXE) install-libs | $(INSTALLDIR)
	@echo "------------- $@ $^ --------------------"
	$(CP) $(TARGET_EXE) $(INSTALLDIR)/$(TARGET)

.PHONY: install-libs
install-libs: xemviewdata ibmcon sshlib | $(INSTALLDIR)
	@echo "------------- $@ $^ --------------------"
	$(MKDIR) $(INSTALLDIR)/Libs $(INSTALLDIR)/Devs
	$(CP) sshlib/build/$(CPU)/ssh.library                   $(INSTALLDIR)/Libs
	$(CP) third_party/xemviewdata/build/xemviewdata.library $(INSTALLDIR)/Libs
	$(CP) third_party/ibmcon/ibmcon.device                  $(INSTALLDIR)/Devs

# Faster target for repeated DCTelnet development builds (only 68000 debug binaries):
.PHONY: install-debug
install-debug: override CPU := 68000
install-debug: docker-debug install-libs
	$(CP) ../build/$(TOOLCHAIN)-68000-debug/$(TARGET).68000 $(INSTALLDIR)/$(TARGET)


clean: 68000_clean 68020_clean

allclean:
	-rm -r -f                        ../build/*cc-680?0-*/
	$(MAKE) -C third_party/ibmcon       clean
	$(MAKE) -C sshlib                   clean
	$(MAKE) -C third_party/xemviewdata  clean

68000_clean:
	$(MAKE) CPU=68000 clean_cpu

68020_clean:
	$(MAKE) CPU=68020 clean_cpu

clean_cpu:
	@echo "----------------- $@ $(CPU) ------------------------"
#	"-" sign -> make will ignore errors of the commands
	-$(RM) $(TARGET_EXE) $(OBJS) $(MAKEFILE_UPTODATE)

# Force clean when Makefile is updated :
$(MAKEFILE_UPTODATE): Makefile | $(OBJDIR)
	make clean
	$(TOUCH) $@
