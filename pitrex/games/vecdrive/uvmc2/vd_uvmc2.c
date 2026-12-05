/* SPDX-License-Identifier: GPL-2.0-or-later */
/*
 * VecDrive on the UVMC2 cartridge: the two PiTrex library calls the UVMC2 SDK does not have.
 *
 * v_printString draws the PiTrex vector font with v_directDraw32, the way the PiTrex library's
 * pipeline path does (vectorFont.i): the pen starts at (x, y) * 128; each font entry
 * (pattern, dy, dx) moves it by the delta times textSize * 1.5, drawing when the pattern is
 * non-zero, until the end marker (a positive pattern). The font table itself is the PiTrex
 * library's, cut out of vectorFont.i into vd_font.h by the Makefile.
 */
#include <stdint.h>
#include <vectrex/vectrexInterface.h>
#include "vd_font.h"

void v_setName(char *name) { (void)name; }

void v_printString(int8_t x, int8_t y, char *s, uint8_t textSize, uint8_t brightness)
{
	float scale = textSize * 1.5f;
	int32_t px = x * 128, py = y * 128;
	for (; *s; s++) {
		int c = *s - 0x20;
		const int8_t *l = (c > 0 && c <= CHARACTERS) ? ABC[c] : ABC[0];
		do {
			int32_t nx = (int32_t)(l[2] * scale + px), ny = (int32_t)(l[1] * scale + py);
			if (l[0] != 0) v_directDraw32(px, py, nx, ny, brightness);
			px = nx; py = ny;
			l += 3;
		} while (l[0] <= 0);
	}
}
