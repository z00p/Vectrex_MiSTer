# VecDrive for the UVMC2 cartridge (.um2), from the same vecdrive.c as the PiTrex build.
#   make uvm2        build build_uvm2/vecdrive.um2 (needs the UVMC2 starter kit: UVMC2_KIT, default ~/uvk)
#   make -B uvm2 VD_FLAGS=-DVD_EDITION_GATOR     the same for Gator Highway XII
# The starter kit's README lists the tools (arm-none-eabi-gcc, CMake, Rust with thumbv8m.main-none-eabi).
# PITREX_FONT must point at the PiTrex library's vectrex/vectorFont.i (github.com/gtoal/pitrex).
UVMC2_KIT   ?= $(HOME)/uvk
HERE        := $(abspath $(dir $(lastword $(MAKEFILE_LIST))))
UVM2_SDK    ?= $(UVMC2_KIT)/sdk/uvm2-sdk
RP2350_SDK  ?= $(UVMC2_KIT)/sdk/rp2350-sdk
PITREX_INC  ?= $(UVMC2_KIT)/sdk/pitrex-sim/include
# the PiTrex library's vector font (only its table is used, see vd_uvmc2.c)
PITREX_FONT ?= $(HERE)/../../../upstream/pitrex/pitrex/vectrex/vectorFont.i

UVM2_NAME    = vecdrive
UVM2_SRCS    = $(HERE)/../vecdrive.c $(HERE)/vd_uvmc2.c
UVM2_CC      = arm-none-eabi-gcc
UVM2_CXX     = arm-none-eabi-gcc
UVM2_OBJCOPY = arm-none-eabi-objcopy

UVM2_CFLAGS  = -mthumb -mcpu=cortex-m33 -mfloat-abi=soft -ffreestanding -O2 -std=gnu11 \
               -ffunction-sections -fdata-sections -ffp-contract=off -DVD_UVMC2 $(UVM2_CFLAGS_SCALE) $(VD_FLAGS) \
               -I$(HERE)/build_font -I$(PITREX_INC)

UVM2_PIO_STREAM ?= 1
UVM2_HZ ?= 50
# Beam scale 127, the PiTrex library's: at the SDK's default 160 (vectrex-draw ramp.rs, set by eye on
# a console) the whole picture comes out 160/127 = 1.26 times the PiTrex build's. Shorter ramps too.
UVM2_CFLAGS_SCALE = -DUVM2_DRAW_SCALE=127

# the font table: everything in vectorFont.i before its first function
$(HERE)/build_font/vd_font.h: $(PITREX_FONT)
	mkdir -p $(HERE)/build_font
	sed -n '1,/^void v_Draw_VLp/p' $< | sed '$$d' > $@

uvm2: $(HERE)/build_font/vd_font.h

include $(UVM2_SDK)/uvm2.mk

clean:
	rm -rf build_uvm2 build_font

.PHONY: clean
