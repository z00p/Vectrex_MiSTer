/* SPDX-License-Identifier: GPL-2.0-or-later
   VecDrive: Gator Highway XII, the edition's own scenery. Included by vecdrive.c in -DVD_EDITION_GATOR builds only,
   ahead of sky_theme(): it uses that file's line, sline, box, ridge and glints.

   SUNSET CAUSEWAY: a big striped sun on the horizon, a far bridge and a palm key, railings along the road, and
   palms, lamps, pelicans on pilings and sailing boats beside it.
   EVERGLADES: cypress hummocks, reeds, mangroves, a gator by the road and airboats.
   NEON STRIP: night, a crescent moon, art-deco hotels, motel signs and a neon flamingo. */

#define G_SUN_R     5600.0f       /* sun radius */
#define G_SUN_UP     900.0f       /* its centre above the horizon */
#define G_RAIL_X      1.22f       /* railing, road half widths out from the centre */
#define G_RAIL_H     850.0f       /* its height, world units */
#define G_RAIL_Z         3        /* segments ahead where it starts */
#define G_RAIL_STEP      5        /* a post every 5 track segments */

/* The UVMC2 cartridge re-centres the beam at every jump, so the same picture costs it more than PiTrex: with the
   settings below its 3-frame gate still fails by about 1% (30,663 against 30,300) when a lorry, the near palm and a
   boat meet, and in the phase-2 cross-fade. Knobs measured so far (worst 3-frame average on the cart):
     posts within 18 segments, rail 26 ahead, 5 stripes  31,301
     posts within 12, rail 20, 4 stripes (now)           30,663
     (an earlier, heavier build: dropping the posts took it from 31,805 to 30,739)
   Other choices: a lighter boat (hull and sail, 4 lines), no key palm on the horizon (saved only about 50), or
   accept a rare dropped frame. Whatever is chosen here applies to the cart only; PiTrex has room to spare. */
#ifdef VD_UVMC2
/* TODO(human) */
#endif
#ifndef G_POST_FAR
#define G_POST_FAR      12        /* posts only this close */
#endif
#ifndef G_RAIL_FAR
#define G_RAIL_FAR      20        /* segments ahead that get railings */
#endif

/* how much of the sky is look lk's, 0..1, while two themes cross-fade */
static float g_look_w(int lk)
{
	float w = LOOK(ph_theme) == lk ? sky_w : 0;
	if (sky_w < 1.0f && prev_theme >= 0 && LOOK(prev_theme) == lk) w += 1.0f - sky_w;
	return w;
}

static unsigned g_tick;         /* frames drawn: neon flashes and chases by it (brightness only, no extra lines) */

/* the sun: the rim in one path from left to right, then the stripes from the bottom up, back and forth.
   They crowd together towards the water. k 0..1 grows it from the ordinary sun's size. */
static void g_sun(float cx, float k)
{
	static const float stripe[4] = { 0.10f, 0.24f, 0.42f, 0.64f };   /* of the height above the horizon */
	float r = 3200 + (G_SUN_R - 3200) * k, cy = hz + G_SUN_UP;
	float a = PI + asinf(G_SUN_UP / r), span = 2 * a - PI, top = cy + r - hz;
	float px = cx + r * cosf(a), py = cy + r * sinf(a);
	for (int i = 1; i <= 10; i++) {
		float t = a - span * i / 10, x = cx + r * cosf(t), y = cy + r * sinf(t);
		sline(px, py, x, y, 85);
		px = x; py = y;
	}
	for (int i = 0; i < 4; i++) {
		float y = hz + top * stripe[i], w = sqrtf(r * r - (y - cy) * (y - cy)), d = i & 1 ? -w : w;
		sline(cx + d, y, cx - d, y, 70 - i * 6);
	}
}

/* horizon: the far bridge with its hump and piers, a key with one palm, shimmer on the water */
static void g_sky_causeway(float f)
{
	/* each a single path (the cartridge re-centres the beam at every jump): the deck goes down and back up each pier,
	   the key's outline goes up the palm, round its four fronds and back down. Units of 160. */
	static const short deck_x[] = { 2, 12, 12, 12, 16, 22, 22, 22, 24, 28, 32, 34, 34, 34, 40, 46, 46, 46, 54 };
	static const short deck_h[] = { 420, 490, 0, 490, 520, 910, 0, 910, 1050, 1200, 1050, 910, 0, 910, 520, 470, 0, 470, 420 };
	static const short key_x[] = { 106, 112, 120, 121, 123, 116, 123, 119, 123, 121, 123, 127, 123, 130, 123, 121, 120, 130, 138 };
	static const short key_h[] = { 0, 380, 520, 1200, 1850, 1500, 1850, 2100, 1850, 2400, 1850, 2100, 1850, 1500, 1850, 1200, 520, 300, 0 };

	ridge(deck_x, deck_h, 19, 160, 42, f);
	ridge(key_x, key_h, 19, 160, 48, f);
	glints(6, 6100.0f, 900, 40, f);
}

/* pelican on a piling, beak towards the road */
static void draw_pelican(float x, float y, float s, int side)
{
	static const float bird[][2] = {    /* from the feet: tail, back, neck, head, long bill, pouch, breast */
		{ 0, 0 }, { 0.5f, 0.12f }, { 0.9f, -0.1f }, { 0.65f, 0.4f }, { 0.1f, 0.6f }, { 0.15f, 1.05f },
		{ -0.15f, 1.15f }, { -1.05f, 0.62f }, { -0.55f, 0.6f }, { -0.15f, 0.85f }, { -0.3f, 0.35f }, { 0, 0 } };
	float h = 1500 * s, b = 1000 * s, w = 180 * s, d = side < 0 ? -b : b;
	if (h < 150) { line(x, y, x, y + h, 55); return; }
	box(x - b, y, x + b, y + h + b);
	if (h < 450) {                                              /* far: post, bird and bill as one stroke chain */
		line(x, y, x, y + h, 55);
		line(x, y + h, x - d * 0.1f, y + h + b, 80);
		line(x - d * 0.1f, y + h + b, x - d, y + h + b * 0.5f, 80);
		return;
	}
	line(x - w, y, x - w, y + h, 60);
	line(x - w, y + h, x + w, y + h, 60);
	line(x + w, y + h, x + w, y, 60);
	for (unsigned i = 1; i < sizeof bird / sizeof bird[0]; i++)
		line(x + bird[i - 1][0] * d, y + h + bird[i - 1][1] * b, x + bird[i][0] * d, y + h + bird[i][1] * b, 85);
}

/* sailing boat out on the water: mast and sail in one path, hull, a wake when near */
static void draw_boat(float x, float y, float s)
{
	float h = 2900 * s, w = 1200 * s, deck = y + h * 0.16f;
	if (h < 150) { line(x, y, x, y + h, 55); return; }
	box(x - w, y, x + w, deck);
	box(x - w * 0.1f, deck, x + w * 0.8f, y + h);
	line(x - w, deck, x + w, deck, 75);                         /* hull */
	line(x + w, deck, x + w * 0.65f, y, 75);
	line(x + w * 0.65f, y, x - w * 0.7f, y, 75);
	line(x - w * 0.7f, y, x - w, deck, 75);
	line(x, deck, x, y + h, 80);                                /* mast, sail */
	line(x, y + h, x + w * 0.8f, y + h * 0.3f, 80);
	line(x + w * 0.8f, y + h * 0.3f, x, y + h * 0.3f, 80);
	if (h > 900) line(x - w * 1.1f, y - h * 0.05f, x + w * 0.4f, y - h * 0.05f, 40);
}

/* railing down one side (-1 / 1): a comb in ONE path, outwards: along the rail, down and up each near post. Points
   are kept to the track's segments so the posts travel with the road, except the rail's near end, which is held at
   a fixed depth (G_RAIL_Z segments ahead) so it doesn't jump. It stops where the road is hidden or splits.
   One path on purpose: the cartridge re-centres the beam at jumps, and separate posts and ripples broke its frame. */
static void g_rail(int base, int side)
{
	float px = 0, py = 0;
	int have = 0;
	if (proj[G_RAIL_Z - 1].vis && proj[G_RAIL_Z].vis && get_seg(base + G_RAIL_Z)->fork <= 0 &&
	    LOOK(get_seg(base + G_RAIL_Z)->theme) == LK_CAUSEWAY) {
		const proj_t *a = &proj[G_RAIL_Z - 1], *c = &proj[G_RAIL_Z];
		float s = FOV / (G_RAIL_Z * SEG_LEN), t = (a->scale - s) / (a->scale - c->scale);   /* straight on screen */
		px = a->x + (c->x - a->x) * t + side * G_RAIL_X * ROAD_W * s;
		py = a->sy + (c->sy - a->sy) * t + G_RAIL_H * s;
		have = 1;
	}
	for (int n = G_RAIL_Z; n < G_RAIL_FAR; n++) {
		const seg_t *sg = get_seg(base + n);
		if (!proj[n].vis || sg->fork > 0 || LOOK(sg->theme) != LK_CAUSEWAY) { have = 0; continue; }
		int post = (base + n) % G_RAIL_STEP == 0;
		if (have && !post && n != G_RAIL_FAR - 1) continue;
		float s = proj[n].scale, x = proj[n].x + side * G_RAIL_X * ROAD_W * s, y = proj[n].sy + G_RAIL_H * s;
		if (have) line(px, py, x, y, n < 18 ? 70 : 50);
		if (post && n < G_POST_FAR) {
			line(x, y, x, proj[n].sy, 55);
			line(x, proj[n].sy, x, y, 55);
		}
		px = x; py = y; have = 1;
	}
}

/* ---- EVERGLADES: a swamp road at dusk. Cypress hummocks on the horizon, reeds, mangroves on their arching roots,
   a gator sunning itself by the road and airboats out on the water. Each shape is one path. ---- */

/* horizon: one path of hummocks, a tall cypress here and there, and a water tower; shimmer on the swamp */
static void g_sky_glades(float f)
{
	static const short tree_x[] = { 0, 6, 12, 16, 17, 19, 20, 24, 34, 40, 46, 52, 53, 55, 56, 62, 70, 78, 86, 92, 98,
		104, 104, 102, 108, 106, 106, 112, 120, 130, 136, 137, 139, 140, 150, 160 };   /* units of 160 */
	static const short tree_h[] = { 300, 650, 520, 700, 1500, 1500, 700, 600, 800, 560, 760, 640, 1700, 1700, 680, 820,
		540, 760, 600, 720, 580, 600, 1500, 1500, 1500, 1500, 600, 680, 520, 780, 640, 1300, 1300, 620, 500, 300 };
	ridge(tree_x, tree_h, 36, 160, 42, f);
	glints(5, 7300.0f, 1300, 40, f);
}

/* mangrove: two arching roots, the trunk, a wide low canopy of lobes and back down to the other root */
static void draw_mangrove(float x, float y, float s)
{
	float h = 2600 * s, w = 1300 * s, ty = y + h * 0.44f, px, py;
	if (h < 150) { line(x, y, x, y + h, 55); return; }
	box(x - w * 1.25f, y, x + w * 1.25f, y + h);       /* the crown is the widest part */
	if (h < 600) {                                              /* far: trunk and a flat crown */
		line(x, y, x, ty, 60);
		line(x - w * 0.8f, ty + h * 0.15f, x + w * 0.8f, ty + h * 0.15f, 75);
		return;
	}
	static const float root[5][2] = { { 0.62f, 0 }, { 0.47f, 0.26f }, { 0.32f, 0 }, { 0.16f, 0.3f }, { 0, 0.36f } };
	px = x - w * root[0][0]; py = y;
	for (int k = 1; k < 5; k++) {                               /* prop roots, arching in from the left */
		line(px, py, x - w * root[k][0], y + h * root[k][1], 62);
		px = x - w * root[k][0]; py = y + h * root[k][1];
	}
	line(px, py, x, ty, 65);                                    /* trunk */
	int n = h > 1500 ? 16 : 8;
	float cy = ty + h * 0.22f, rx = w * 1.25f, ry = h * 0.27f;
	px = x; py = ty;
	for (int k = 1; k <= n; k++) {                              /* a bumpy crown, round from the trunk top */
		float a = -PI / 2 + 2 * PI * k / n, r = (k & 1) ? 0.86f : 1.0f;
		float qx = x + rx * r * cosf(a), qy = cy + ry * r * sinf(a);
		if (k == n) { qx = x; qy = ty; }
		line(px, py, qx, qy, 78);
		px = qx; py = qy;
	}
	line(x, ty, x, y + h * root[4][1], 65);                     /* down the trunk, roots out to the right */
	px = x; py = y + h * root[4][1];
	for (int k = 3; k >= 0; k--) {
		line(px, py, x + w * root[k][0], y + h * root[k][1], 62);
		px = x + w * root[k][0]; py = y + h * root[k][1];
	}
}

/* gator on the bank, side on, snout towards the road: one path from the tail tip along the ridged back, round the
   head and jaw, back along the belly; two legs when near */
static void draw_gator(float x, float y, float s, int side)
{
	static const float body[][2] = {    /* u: along the body (towards the road), v: up; tail tip first */
		{ -1.0f, 0.05f }, { -0.55f, 0.22f }, { -0.42f, 0.34f }, { -0.3f, 0.26f }, { -0.18f, 0.4f }, { -0.05f, 0.3f },
		{ 0.08f, 0.42f }, { 0.25f, 0.33f }, { 0.42f, 0.4f }, { 0.5f, 0.34f }, { 0.9f, 0.2f }, { 0.55f, 0.12f },
		{ 0.4f, 0.0f }, { -0.2f, 0.0f }, { -1.0f, 0.05f } };
	float l = 1700 * s, hgt = 900 * s, d = side < 0 ? l : -l;     /* left of the road: it faces right */
	if (l < 150) { line(x - l, y, x + l, y, 55); return; }
	box(x - l, y, x + l, y + hgt * 0.45f);
	int step = l < 600 ? 2 : 1;                                   /* far: every other point */
	float px = x + body[0][0] * d, py = y + body[0][1] * hgt;
	for (unsigned i = step; i < sizeof body / sizeof body[0]; i += step) {
		float qx = x + body[i][0] * d, qy = y + body[i][1] * hgt;
		line(px, py, qx, qy, 80);
		px = qx; py = qy;
	}
	if (step == 1) {                                              /* legs: down and back up, no jump */
		float lx = x + 0.25f * d;
		line(x - 0.2f * d, y, x - 0.3f * d, y - hgt * 0.12f, 70);
		line(x - 0.3f * d, y - hgt * 0.12f, lx, y, 70);
		line(lx, y, lx + 0.1f * d, y - hgt * 0.12f, 70);
	}
}

/* airboat out on the water: flat hull, the seat, and the big caged fan at the back, in one path */
static void draw_airboat(float x, float y, float s)
{
	float w = 1500 * s, hh = 300 * s, fr = 700 * s, fx = x - w * 0.55f, fy = y + hh + fr * 1.1f;
	if (w < 150) { line(x - w, y, x + w, y, 55); return; }
	box(x - w, y, x + w, fy + fr);
	line(x + w * 0.1f, y + hh, x + w, y + hh, 75);                /* hull: from the seat's foot forward along the */
	line(x + w, y + hh, x + w * 0.8f, y, 75);                     /* deck, round the bow, keel and stern, and back */
	line(x + w * 0.8f, y, x - w, y, 75);                          /* to the seat's foot, so the seat follows on */
	line(x - w, y, x - w, y + hh, 75);
	line(x - w, y + hh, x + w * 0.1f, y + hh, 75);
	if (w < 500) return;
	line(x + w * 0.1f, y + hh, x + w * 0.1f, y + hh + fr * 0.6f, 70);   /* the seat */
	line(x + w * 0.1f, y + hh + fr * 0.6f, fx + fr, fy, 70);      /* its strut up to the cage */
	int n = w > 1200 ? 8 : 6;
	float px = fx + fr, py = fy;
	for (int k = 1; k <= n; k++) {                                /* the cage */
		float a = 2 * PI * k / n, qx = fx + fr * cosf(a), qy = fy + fr * sinf(a);
		line(px, py, qx, qy, 85);
		px = qx; py = qy;
	}
	line(fx - fr * 0.6f, fy - fr * 0.6f, fx + fr * 0.6f, fy + fr * 0.6f, 60);   /* fan blade */
}

/* ---- NEON STRIP: the beach-front strip at night. Art-deco hotels against the sky under a crescent moon, palms,
   kerbside motel signs and a pink neon flamingo. Neon flashes and chases by brightness only: no extra lines. ---- */

/* the moon instead of the sun: a crescent in one path, round the lit edge and back along the inner curve */
static void g_moon(float sx)
{
	float cx = sx * 0.5f + 7000, cy = hz + 9000, r = 1500, px = cx, py = cy + r;
	for (int k = 1; k <= 8; k++) {                              /* lit edge, top to bottom round the right */
		float a = PI / 2 - PI * k / 8, x = cx + r * cosf(a), y = cy + r * sinf(a);
		sline(px, py, x, y, 85);
		px = x; py = y;
	}
	for (int k = 1; k <= 6; k++) {                              /* inner curve, back up */
		float a = -PI / 2 + PI * k / 6, x = cx + 0.35f * r * cosf(a), y = cy + r * sinf(a);
		sline(px, py, x, y, 70);
		px = x; py = y;
	}
}

/* the edition's own sun or moon, when its look holds most of the sky; 0 = draw the ordinary sun */
static int g_sky_light(float cx)
{
	g_tick++;
	float w = g_look_w(LK_CAUSEWAY);
	if (w > 0.5f) { g_sun(cx, 2 * w - 1); return 1; }
	if (g_look_w(LK_NEONST) > 0.5f) { g_moon(cx); return 1; }
	return 0;
}

/* horizon: one path along the beach front, stepped hotel tops, a streamline curve and a finned slab. Kept to about
   the EVERGLADES ridge's point count: the first build (51 points, spires and a low motel) took the cart's phase-2
   cross-fade from the causeway to 31,702 (gate 30,300). */
static void g_sky_strip(float f)
{
	static const short deco_x[] = { 0, 6, 6, 8, 8, 10, 10, 12, 12, 14, 14, 16, 16, 22, 22, 24, 27, 30, 32, 32,
		38, 38, 41, 41, 42, 42, 45, 45, 52, 52, 56, 56, 60, 60, 64, 64, 80 };   /* units of 80 */
	static const short deco_h[] = { 300, 300, 2000, 2000, 2800, 2800, 3600, 3600, 2800, 2800, 2000, 2000, 300,
		300, 2200, 2600, 2700, 2600, 2200, 300, 300, 3200, 3200, 4800, 4800, 3200, 3200, 300,
		300, 1800, 1800, 2800, 2800, 1800, 1800, 300, 300 };
	ridge(deco_x, deco_h, 37, 80, 50, f);
}

/* text on a sign, centred on (wx, wy) in screen units; skipped unless it fits on screen whole (the font takes 8-bit
   positions) and on the registering pass. Text costs beam time: short words, near signs only. */
static void g_text(float wx, float wy, const char *t, int size, int bright)
{
	if (obj_pass == 1 || size < 2) return;
	int n = (int)strlen(t);
	float px = wx / 128 - n * size * 0.55f, py = wy / 128 - size * 0.7f;
	if (px < -126 || px + n * size * 1.1f > 126 || py < -126 || py + size * 1.4f > 126) return;
	v_printString((int8_t)px, (int8_t)py, (char *)t, (uint8_t)size, (uint8_t)bright);
}

/* art-deco hotel, set back: the stepped parapet and centre fin in one path, then three neon eyebrow bands across the
   front, zigzagging up (each lit in turn) */
static void draw_deco(float x, float y, float s)
{
	static const float deco[][2] = {
		{ -1, 0 }, { -1, 0.62f }, { -0.75f, 0.62f }, { -0.75f, 0.72f }, { -0.45f, 0.72f }, { -0.45f, 0.8f },
		{ -0.12f, 0.8f }, { -0.12f, 0.96f }, { 0, 1.0f }, { 0.12f, 0.96f }, { 0.12f, 0.8f }, { 0.45f, 0.8f },
		{ 0.45f, 0.72f }, { 0.75f, 0.72f }, { 0.75f, 0.62f }, { 1, 0.62f }, { 1, 0 },
		{ 1, 0.2f }, { -1, 0.2f }, { -1, 0.36f }, { 1, 0.36f }, { 1, 0.5f }, { -1, 0.5f } };
	float h = 5200 * s, w = 1900 * s;
	if (h < 150) { line(x, y, x, y + h, 50); return; }
	box(x - w, y, x + w, y + h);
	if (h < 900) {                                              /* far: a block with its fin */
		line(x - w, y, x - w, y + h * 0.7f, 60);
		line(x - w, y + h * 0.7f, x, y + h, 60);
		line(x, y + h, x + w, y + h * 0.7f, 60);
		line(x + w, y + h * 0.7f, x + w, y, 60);
		return;
	}
	/* the bands pulse together, wall steps included: every brightness change costs the cartridge time (a chase, each
	   band its own level, cost it about 350 E cycles a frame) */
	int n = h > 2200 ? 23 : 17, bands = g_tick / 15 & 1 ? 115 : 60;
	for (int i = 1; i < n; i++) {
		int b = i >= 7 && i <= 10 ? 100 : i > 16 ? bands : 70;   /* outline, the fin's neon, the bands */
		line(x + deco[i - 1][0] * w, y + deco[i - 1][1] * h, x + deco[i][0] * w, y + deco[i][1] * h, b);
	}
}

/* kerbside motel sign: a pole and an arrow board pointing at the road in one path; MOTEL on it and a blinking
   HOURLY under it when near */
static void draw_motel(float x, float y, float s, int side)
{
	float h = 4200 * s, bw = 1500 * s, bh = 450 * s, by = y + h * 0.78f, d = side < 0 ? bw : -bw;
	if (h < 150) { line(x, y, x, y + h, 50); return; }
	box(x - 60, y, x + 60, by - bh);
	box(x - bw, by - bh, x + bw, by + bh);
	if (h < 700) {                                              /* far: pole and board */
		line(x, y, x, by, 55);
		line(x - d, by, x + d, by, 95);
		return;
	}
	line(x, y, x, by - bh, 55);                                 /* pole, then round the board from its foot */
	line(x, by - bh, x - d, by - bh, 100);
	line(x - d, by - bh, x - d, by + bh, 100);
	line(x - d, by + bh, x + d * 0.7f, by + bh, 100);
	line(x + d * 0.7f, by + bh, x + d, by, 100);                /* the arrow's tip */
	line(x + d, by, x + d * 0.7f, by - bh, 100);
	line(x + d * 0.7f, by - bh, x, by - bh, 100);
	int size = (int)(2.8f * s);
	g_text(x - d * 0.15f, by, "MOTEL", size, 110);
	if (g_tick / 20 & 1) g_text(x - d * 0.15f, by - bh - size * 230, "HOURLY", size * 3 / 4, 120);
}

/* pink neon flamingo on one leg, facing the road: leg, body round to the wing line, S-neck, head and bent bill */
static void draw_flamingo(float x, float y, float s, int side)
{
	static const float bird[][2] = {
		{ 0, 0 }, { 0, 0.45f }, { 0.22f, 0.48f }, { 0.3f, 0.58f }, { 0.14f, 0.66f }, { -0.15f, 0.64f }, { -0.38f, 0.52f },
		{ 0, 0.45f }, { 0.14f, 0.66f }, { 0.06f, 0.78f }, { 0.2f, 0.9f }, { 0.16f, 1.0f }, { 0.26f, 1.04f },
		{ 0.34f, 0.96f }, { 0.3f, 0.9f } };
	float h = 2800 * s, w = 1800 * s, d = side < 0 ? w : -w;   /* a big roadside sign, not a lawn ornament */
	if (h < 150) { line(x, y, x, y + h, 55); return; }
	box(x - w * 0.45f, y, x + w * 0.45f, y + h * 1.04f);
	int b = g_tick / 30 & 1 ? 110 : 85;                         /* a slow neon pulse */
	if (h < 500) {                                              /* far: leg, body, neck */
		line(x, y, x, y + h * 0.45f, 60);
		line(x - d * 0.38f, y + h * 0.52f, x + d * 0.3f, y + h * 0.58f, b);
		line(x + d * 0.3f, y + h * 0.58f, x + d * 0.2f, y + h, b);
		return;
	}
	for (unsigned i = 1; i < sizeof bird / sizeof bird[0]; i++)
		line(x + bird[i - 1][0] * d, y + bird[i - 1][1] * h, x + bird[i][0] * d, y + bird[i][1] * h, i == 1 ? 60 : b);
}
