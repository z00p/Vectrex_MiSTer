/* SPDX-License-Identifier: GPL-2.0-or-later
   VecDrive: Gator Highway XII, the edition's own scenery. Included by vecdrive.c in -DVD_EDITION_GATOR builds only,
   ahead of sky_theme(): it uses that file's line, sline, box, ridge and glints.

   SUNSET CAUSEWAY: a big striped sun on the horizon, a far bridge and a palm key, railings along the road, and
   palms, lamps, pelicans on pilings and sailing boats beside it.
   EVERGLADES: cypress hummocks, reeds, mangroves, a gator by the road and airboats.
   NEON STRIP: night, a crescent moon, art-deco hotels, motel signs and a neon flamingo.
   OVERSEAS HIGHWAY: a long bridge over open sea, railed like the causeway, the old bridge on its piers alongside (a
   span missing here and there), channel markers, pelicans, mile markers counting down, low keys and a reef light.
   SPACE COAST: an assembly building and launch towers on the horizon, a rocket that lifts off now and then, display
   rockets, tracking dishes, scrub and a ROCKET XING sign.
   COASTER PARK: dusk under the moon, a coaster on the horizon with a train running it now and then, a drop tower,
   a loop of track and a turning Ferris wheel by the road, palms and HANDS UP! signs; the road rolls like the ride.
   KEYS FINISH: a lighthouse with a sweeping beam and a schooner, palms, stilt houses, boats, mile markers counting
   down to the southernmost buoy on the last straight.
   HURRICANE RUN: a storm, no sun: a low cloud base, lightning, driving rain, palms bent over by the wind, boarded-up
   shacks and EVAC ROUTE signs.
   SKYLINE NIGHT: downtown under the moon, towers and a mast with a blinking beacon, street lamps, office towers, palms,
   billboards with their own gags, and the underpass.
   CASINO MILE (the finale): casino towers, a fake volcano that erupts and searchlights in the sky; casino hotels with
   pulsing neon, a club sign with a kicking neon showgirl, sleazy kerb boards, palms, and a JACKPOT! marquee over the
   finish. */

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
/* No cart-only override yet: the cart uses the settings below (see the Gator brief). */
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

/* the old bridge beside OVERSEAS HIGHWAY: its deck at the road's height, piers down to the water, one span in every
   G_OLD_EVERY segments missing (both multiples of the pier step, so a gap runs pier to pier) */
#define G_OLD_X        5.2f       /* road half widths out, left of the road: clear of the scenery (3.6 at most) */
#define G_OLD_FOOT  -900.0f       /* the water, world units below the road */
#define G_OLD_STEP       6        /* a pier every 6 segments */
#define G_OLD_EVERY     90
#define G_OLD_GAP       12
#define G_OLD_PIER_FAR  18        /* the cart: piers out to 30 took its checkpoint stretch to 30,485 (gate 30,300) */
#define G_OLD_FAR       40

/* a comb down one side (-1 / 1), xo road half widths out from the centre: ONE path, outwards, along its top (`top`
   world units above the road) and down to `foot` and back up at every `step`th segment closer than post_far, out to
   `far` segments. Points are kept to the track's segments so the posts travel with the road, except the near end,
   which is held at a fixed depth (G_RAIL_Z segments ahead) so it doesn't jump. ok(i) says whether segment i has
   it; it also stops where the road is hidden or splits. One path on purpose: the cartridge re-centres the beam at
   jumps, and separate posts and ripples broke its frame. */
static void g_comb(int base, int side, float xo, float top, float foot, int step, int post_far, int far,
                   int (*ok)(int), int b_near, int b_far, int b_post)
{
	float px = 0, py = 0, xw = side * xo * ROAD_W;
	int have = 0;
	if (proj[G_RAIL_Z - 1].vis && proj[G_RAIL_Z].vis && ok(base + G_RAIL_Z)) {
		const proj_t *a = &proj[G_RAIL_Z - 1], *c = &proj[G_RAIL_Z];
		float s = FOV / (G_RAIL_Z * SEG_LEN), t = (a->scale - s) / (a->scale - c->scale);   /* straight on screen */
		px = a->x + (c->x - a->x) * t + xw * s;
		py = a->sy + (c->sy - a->sy) * t + top * s;
		have = 1;
	}
	for (int n = G_RAIL_Z; n < far; n++) {
		if (!proj[n].vis || !ok(base + n)) { have = 0; continue; }
		int post = (base + n) % step == 0;
		if (have && !post && n != far - 1) continue;
		float s = proj[n].scale, x = proj[n].x + xw * s, y = proj[n].sy + top * s, fy = proj[n].sy + foot * s;
		if (have) line(px, py, x, y, n < 18 ? b_near : b_far);
		if (post && n < post_far) {
			line(x, y, x, fy, b_post);
			line(x, fy, x, y, b_post);
		}
		px = x; py = y; have = 1;
	}
}

static int g_rail_ok(int i)
{
	const seg_t *sg = get_seg(i);
	return sg->fork <= 0 && (LOOK(sg->theme) == LK_CAUSEWAY || LOOK(sg->theme) == LK_OVERSEAS);
}

static int g_old_ok(int i)
{
	const seg_t *sg = get_seg(i);
	return sg->fork <= 0 && LOOK(sg->theme) == LK_OVERSEAS && i % G_OLD_EVERY >= G_OLD_GAP;
}

/* the railing down one side (SUNSET CAUSEWAY, OVERSEAS HIGHWAY); on the left the old bridge goes first (one more
   beam jump, back to the rail's near end) */
static void g_rail(int base, int side)
{
	if (side < 0) g_comb(base, side, G_OLD_X, 0, G_OLD_FOOT, G_OLD_STEP, G_OLD_PIER_FAR, G_OLD_FAR, g_old_ok, 50, 40, 45);
	g_comb(base, side, G_RAIL_X, G_RAIL_H, 0, G_RAIL_STEP, G_POST_FAR, G_RAIL_FAR, g_rail_ok, 70, 50, 55);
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
	if (g_look_w(LK_NEONST) + g_look_w(LK_COASTER) + g_look_w(LK_SKYLINE) + g_look_w(LK_CASINO) > 0.5f) { g_moon(cx); return 1; }   /* the neon route: night */
	if (g_look_w(LK_STORM) > 0.5f) return 1;                    /* the storm hides the sun */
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

/* ---- OVERSEAS HIGHWAY: the long bridge over open sea. The old bridge runs alongside on the left (g_rail), channel
   markers and pelicans stand in the water, mile markers count down at the kerb. Kept sparse on purpose: open water,
   and the railings already cost what the causeway's do. ---- */

/* horizon: one path of low keys, a lattice reef light on its platform, and a key with a palm; shimmer on the sea */
static void g_sky_overseas(float f)
{
	static const short sea_x[] = { 8, 12, 20, 26, 58, 60, 63, 64, 64, 66, 66, 67, 70, 72,
		108, 112, 116, 117, 114, 117, 121, 117, 118, 122, 128 };   /* units of 160 */
	static const short sea_h[] = { 0, 240, 290, 0, 0, 180, 180, 2100, 2450, 2450, 2100, 180, 180, 0,
		0, 230, 260, 1050, 850, 1050, 900, 1050, 260, 240, 0 };
	ridge(sea_x, sea_h, 25, 160, 45, f);
	glints(6, 6100.0f, 900, 40, f);
}

/* channel marker on its piling out in the water: a red triangle or a green square board, the piling and board in
   one path from the water up and round */
static void draw_marker(float x, float y, float s, int square)
{
	float h = 2400 * s, b = 520 * s, by = y + h * 0.72f;
	if (h < 150) { line(x, y, x, y + h, 55); return; }
	box(x - b, y, x + b, by + 2 * b);
	line(x, y, x, by, 60);                                      /* piling */
	if (h < 600) { line(x - b, by, x + b, by, 75); return; }    /* far: the board edge on */
	if (square) {
		line(x, by, x + b, by, 75);
		line(x + b, by, x + b, by + 2 * b, 75);
		line(x + b, by + 2 * b, x - b, by + 2 * b, 75);
		line(x - b, by + 2 * b, x - b, by, 75);
		line(x - b, by, x, by, 75);
	} else {
		line(x, by, x + b, by, 75);
		line(x + b, by, x, by + 1.8f * b, 75);
		line(x, by + 1.8f * b, x - b, by, 75);
		line(x - b, by, x, by, 75);
	}
}

/* mile marker at the kerb: a post and a small board, its number on it when near. They count down towards the end of
   the run, as they do on the real road; mm is worked out from the segment */
static void draw_milepost(float x, float y, float s, int mm)
{
	float h = 1500 * s, bw = 420 * s, bh = 560 * s, by = y + h - bh;
	if (h < 150) { line(x, y, x, y + h, 50); return; }
	box(x - bw, y, x + bw, y + h);
	line(x, y, x, by, 55);                                      /* post, then round the board */
	if (h < 500) { line(x, by, x, y + h, 75); return; }
	line(x, by, x + bw, by, 75);
	line(x + bw, by, x + bw, y + h, 75);
	line(x + bw, y + h, x - bw, y + h, 75);
	line(x - bw, y + h, x - bw, by, 75);
	line(x - bw, by, x, by, 75);
	char t[3] = { (char)('0' + mm / 10 % 10), (char)('0' + mm % 10), 0 };
	g_text(x, by + bh * 0.5f, mm < 10 ? t + 1 : t, (int)(1.9f * s), 100);
}

/* ---- SPACE COAST: flat scrub by the launch site. On the horizon an assembly building and two launch towers; the
   rocket on the near pad lifts off every G_LAUNCH_EVERY frames and climbs out of the sky. By the road: display
   rockets, tracking dishes, scrub, palms and a ROCKET XING sign. ---- */
#define G_LAUNCH_EVERY 900        /* frames: 18 s at 50 Hz */
#define G_LAUNCH_LEN   300        /* of which the climb, off the top of the screen */
#define G_PAD_X        71         /* the pad, in the skyline's units of 160 */

/* the rocket on the pad, or climbing (alt world units up, drift sideways as it pitches over): fins, body and nose
   in one path; in flight a flickering flame and its trail down to the pad */
static void g_rocket(float x, float y0, float alt, float drift, int b)
{
	static const short rk[][2] = { { -350, 0 }, { -180, 350 }, { -180, 2000 }, { 0, 2600 }, { 180, 2000 }, { 180, 350 },
		{ 350, 0 } };
	float rx = x + drift, ry = y0 + alt;
	if (alt > 0) {
		sline(x, y0, rx, ry - 300, b / 2);                      /* trail from the pad */
		int fb = g_tick & 2 ? b + 30 : b;                      /* flame flicker */
		sline(rx - 180, ry, rx, ry - 900, fb);
		sline(rx, ry - 900, rx + 180, ry, fb);
	}
	for (unsigned i = 1; i < sizeof rk / sizeof rk[0]; i++)
		sline(rx + rk[i - 1][0], ry + rk[i - 1][1], rx + rk[i][0], ry + rk[i][1], b);
}

/* horizon: scrub, the assembly building, the near tower with its swing arm towards the pad, a far tower; then the
   rocket on the pad, or climbing */
static void g_sky_space(float f)
{
	static const short ksc_x[] = { 0, 8, 14, 19, 19, 29, 29, 34, 42, 50, 58, 66, 67, 67, 69, 69, 70, 69, 69, 75, 84,
		96, 108, 116, 117, 117, 119, 119, 122, 132, 146, 160 };   /* units of 160 */
	static const short ksc_h[] = { 150, 250, 180, 200, 3400, 3400, 200, 260, 150, 240, 160, 200, 200, 3000, 3000, 2300,
		2300, 2300, 200, 200, 260, 160, 240, 180, 180, 2100, 2100, 180, 180, 240, 150, 150 };
	ridge(ksc_x, ksc_h, 32, 160, 42, f);
	int b = (int)(70 * f);
	if (b < 8) return;
	unsigned t = g_tick % G_LAUNCH_EVERY;
	float alt = 0, drift = 0;
	if (t >= G_LAUNCH_EVERY - G_LAUNCH_LEN) {
		float p = (float)(t - (G_LAUNCH_EVERY - G_LAUNCH_LEN)) / G_LAUNCH_LEN;
		alt = 22000 * p * p;
		drift = 3500 * p * p * p;
	}
	for (int rep = -1; rep <= 1; rep++) {
		float x = -SKY_SPAN / 2 - sky_off + rep * SKY_SPAN + G_PAD_X * (SKY_SPAN / 160);
		if (x + drift < SCR_L - 400 || x + drift > SCR_R + 400) continue;
		g_rocket(x, hz + 200, alt, drift, b);
	}
}

/* display rocket standing on its fins, set back: fins, body, nose and a band, one path */
static void draw_rocket(float x, float y, float s)
{
	static const float rk[][2] = { { -0.5f, 0 }, { -0.22f, 0.22f }, { -0.22f, 0.78f }, { 0, 1 }, { 0.22f, 0.78f },
		{ 0.22f, 0.22f }, { 0.5f, 0 }, { 0.22f, 0.12f }, { 0.22f, 0.22f }, { -0.22f, 0.22f } };
	float h = 5600 * s, w = 1200 * s;
	if (h < 150) { line(x, y, x, y + h, 55); return; }
	box(x - w * 0.5f, y, x + w * 0.5f, y + h);
	if (h < 700) { line(x, y, x, y + h, 70); return; }
	int n = h > 2000 ? 10 : 7;
	for (int i = 1; i < n; i++)
		line(x + rk[i - 1][0] * w, y + rk[i - 1][1] * h, x + rk[i][0] * w, y + rk[i][1] * h, 80);
}

/* tracking dish on a pylon: up the pylon, round half the bowl to its rim, out to the feed, back to the other rim and
   round to the hub, tilted up and away from the road */
static void draw_dish(float x, float y, float s, int side)
{
	static const float bowl[][2] = { { 0, 0 }, { -0.5f, 0.09f }, { -1, 0.35f }, { 0, 0.95f }, { 1, 0.35f }, { 0.5f, 0.09f },
		{ 0, 0 } };   /* u across the bowl, v along its axis */
	float h = 1700 * s, w = 1100 * s, hy = y + h, c = 0.82f, sn = side < 0 ? -0.57f : 0.57f;
	if (h < 150) { line(x, y, x, y + h, 55); return; }
	box(x - w * 1.2f, y, x + w * 1.2f, hy + w * 1.2f);
	line(x, y, x, hy, 60);                                      /* pylon */
	if (h < 500) { line(x - w * c, hy + w * 0.4f, x + w * c, hy + w * 0.4f, 75); return; }
	float px = x, py = hy;
	for (unsigned i = 1; i < sizeof bowl / sizeof bowl[0]; i++) {
		float u = bowl[i][0] * w, v = bowl[i][1] * w;
		float qx = x + u * c - v * sn, qy = hy + u * sn + v * c;    /* tilted: the axis leans away from the road */
		line(px, py, qx, qy, 75);
		px = qx; py = qy;
	}
}

/* warning diamond at the kerb: the post, the diamond, and ROCKET / XING on it when near */
static void draw_xing(float x, float y, float s)
{
	float h = 2600 * s, r = 750 * s, cy = y + h - r;
	if (h < 150) { line(x, y, x, y + h, 50); return; }
	box(x - r, y, x + r, y + h);
	line(x, y, x, cy - r, 55);                                  /* post, then round the diamond from its foot */
	if (h < 500) { line(x, cy - r, x, cy + r, 80); return; }
	line(x, cy - r, x + r, cy, 85);
	line(x + r, cy, x, cy + r, 85);
	line(x, cy + r, x - r, cy, 85);
	line(x - r, cy, x, cy - r, 85);
	int size = (int)(1.6f * s);
	g_text(x, cy + size * 90, "ROCKET", size, 100);
	g_text(x, cy - size * 110, "XING", size, 100);
}

/* ---- COASTER PARK: a theme park by the road at dusk, under the moon. On the horizon the coaster's lift hill, the
   drop, a camelback and a loop, with a drop tower beyond; a train runs the track now and then. By the road: a big
   loop of track on its legs, a Ferris wheel turning, palms, and HANDS UP! signs at the kerb. ---- */
#define G_TRAIN_EVERY 500         /* frames per run of the horizon train, waiting in the station included */

/* horizon, units of 320: the station, the lift hill, the drop, a camelback, the loop (it crosses its own track,
   like the real thing seen side on), the run back, then the drop tower; one path. Indices G_TRACK_A..G_TRACK_B are
   the track the train runs */
static const short cst_x[] = { 0, 10, 16, 22, 46, 50, 56, 64, 68, 72, 80, 85, 88, 89, 88, 85, 82, 79, 78, 79, 82, 86,
	96, 112, 120, 140, 141, 145, 146, 170, 200, 240, 280, 320 };
static const short cst_h[] = { 150, 220, 300, 300, 3400, 3300, 250, 1500, 1650, 1500, 250, 330, 800, 1300, 1800, 2100,
	2150, 1950, 1450, 900, 450, 320, 300, 300, 300, 200, 4200, 4200, 200, 260, 160, 240, 180, 150 };
#define G_TRACK_A  3              /* the station end, where the lift hill starts */
#define G_TRACK_B 23              /* back at the station */
/* frames the train spends on each stretch of track from G_TRACK_A: slow up the chain lift, quick after */
static const unsigned char trk_t[G_TRACK_B - G_TRACK_A] = { 150, 10, 12, 14, 8, 8, 12, 8, 6, 6, 6, 6, 6, 6, 6, 6, 6,
	8, 14, 24 };

static void g_sky_coaster(float f)
{
	ridge(cst_x, cst_h, (int)(sizeof cst_x / sizeof cst_x[0]), 320, 45, f);
	int b = (int)(110 * f);
	if (b < 8) return;
	unsigned t = g_tick % G_TRAIN_EVERY;
	int k = G_TRACK_A;
	for (; k < G_TRACK_B && t >= trk_t[k - G_TRACK_A]; k++) t -= trk_t[k - G_TRACK_A];
	if (k >= G_TRACK_B) return;                                  /* in the station */
	float p = (float)t / trk_t[k - G_TRACK_A], unit = SKY_SPAN / 320;
	float dx = (cst_x[k + 1] - cst_x[k]) * unit, dy = (float)(cst_h[k + 1] - cst_h[k]);
	float len = sqrtf(dx * dx + dy * dy), tl = len < 600 ? len : 600;   /* the train, world units along the track */
	for (int rep = -1; rep <= 1; rep++) {
		float x = -SKY_SPAN / 2 - sky_off + rep * SKY_SPAN + cst_x[k] * unit + p * dx, y = hz + cst_h[k] + p * dy;
		if (x < SCR_L - 600 || x > SCR_R + 600) continue;
		sline(x - dx / len * tl, y - dy / len * tl, x, y, b);
	}
}

/* a loop of coaster track on its legs, set back: up the far leg, down into the loop, round it and out over the near
   leg to the ground, one path */
static void draw_loop(float x, float y, float s, int side)
{
	static const float lp[][2] = { { -1, 0 }, { -1, 0.2f }, { -0.55f, 0.1f }, { -0.12f, 0.03f }, { 0.22f, 0.07f },
		{ 0.42f, 0.24f }, { 0.48f, 0.47f }, { 0.42f, 0.7f }, { 0.26f, 0.86f }, { 0.05f, 0.93f }, { -0.16f, 0.88f },
		{ -0.32f, 0.74f }, { -0.4f, 0.53f }, { -0.36f, 0.31f }, { -0.2f, 0.14f }, { 0.08f, 0.08f }, { 0.55f, 0.12f },
		{ 1, 0.24f }, { 1, 0 } };
	static const float lf[][2] = { { -1, 0 }, { -1, 0.2f }, { -0.1f, 0.03f }, { 0.45f, 0.4f }, { 0.1f, 0.92f },
		{ -0.38f, 0.55f }, { -0.1f, 0.1f }, { 1, 0.24f }, { 1, 0 } };   /* far: the same in nine points */
	float h = 4200 * s, w = 2400 * s * side;
	if (h < 150) { line(x, y, x, y + h, 50); return; }
	box(x - fabsf(w), y, x + fabsf(w), y + h);
	if (h < 1600) {
		for (unsigned i = 1; i < sizeof lf / sizeof lf[0]; i++)
			line(x + lf[i - 1][0] * w, y + lf[i - 1][1] * h, x + lf[i][0] * w, y + lf[i][1] * h, 70);
		return;
	}
	for (unsigned i = 1; i < sizeof lp / sizeof lp[0]; i++)
		line(x + lp[i - 1][0] * w, y + lp[i - 1][1] * h, x + lp[i][0] * w, y + lp[i][1] * h, 75);
}

/* Ferris wheel, set back: the A-frame legs up to the hub and down, the rim, and two spokes across it that turn */
static void draw_wheel(float x, float y, float s)
{
	float r = 1500 * s, hy = y + 1.15f * r;
	if (r < 100) { line(x, y, x, y + 2.3f * r, 50); return; }
	box(x - r, y, x + r, hy + r);
	line(x - 0.6f * r, y, x, hy, 60);                           /* legs */
	line(x, hy, x + 0.6f * r, y, 60);
	int n = r > 700 ? 12 : 6;
	float px = x + r, py = hy;
	for (int k = 1; k <= n; k++) {                              /* the rim, from its right */
		float a = 2 * PI * k / n, qx = x + r * cosf(a), qy = hy + r * sinf(a);
		line(px, py, qx, qy, 75);
		px = qx; py = qy;
	}
	if (r < 400) return;
	float a = (g_tick % 360) * (PI / 180), c = r * cosf(a), sn = r * sinf(a);
	line(x - c, hy - sn, x + c, hy + sn, 75);                   /* spokes, at the rim's brightness: one change less */
	line(x + sn, hy - c, x - sn, hy + c, 75);
}

/* a kerbside board on its post, two words on it when near (HANDS UP!, EVAC ROUTE) */
static void draw_board(float x, float y, float s, const char *w1, const char *w2)
{
	float h = 2300 * s, bw = 900 * s, bh = 700 * s, by = y + h - bh;
	if (h < 150) { line(x, y, x, y + h, 50); return; }
	box(x - bw, y, x + bw, y + h);
	line(x, y, x, by, 55);                                      /* post, then round the board */
	if (h < 500) { line(x - bw, by + bh * 0.5f, x + bw, by + bh * 0.5f, 80); return; }
	line(x, by, x + bw, by, 85);
	line(x + bw, by, x + bw, y + h, 85);
	line(x + bw, y + h, x - bw, y + h, 85);
	line(x - bw, y + h, x - bw, by, 85);
	line(x - bw, by, x, by, 85);
	int size = (int)(1.6f * s);
	g_text(x, by + bh * 0.68f, w1, size, 100);
	g_text(x, by + bh * 0.28f, w2, size, 100);
}

/* ---- KEYS FINISH: the last of the Keys in the afternoon sun. A key with a lighthouse whose beam sweeps round and a
   schooner on the horizon; palms, stilt houses and boats by the road, mile markers counting down to the big striped
   buoy at the southernmost point, standing by the road on the last straight. ---- */
#define G_BEAM_TURN   200         /* frames per turn of the lighthouse lamp: 4 s */
#define G_LIGHT_X     100         /* the lighthouse, in the skyline's units of 320 */

/* horizon, units of 320: the lighthouse key (tapering tower, lantern and cap) and the schooner (bowsprit, hull, two masts
   and their sails), one path each. No shimmer of its own: the cart's fade in from OVERSEAS HIGHWAY drew both skylines and
   both sets of glints, and with two more keys and six glints here it reached 31,852 (gate 30,300); now 30,159 */
static void g_sky_keys(float f)
{
	static const short keys_x[] = { 56, 66, 80, 96, 97, 99, 99, 100, 101, 101, 103, 110, 124, 132, 199, 201,
		204, 204, 208, 210, 210, 213, 215, 217 };
	static const short keys_h[] = { 0, 200, 260, 280, 280, 2400, 2650, 2850, 2650, 2400, 280, 240, 180, 0,
		0, 100, 100, 1100, 120, 100, 900, 120, 100, 0 };
	ridge(keys_x, keys_h, (int)(sizeof keys_x / sizeof keys_x[0]), 320, 45, f);
	float sw = sinf(2 * PI * (g_tick % G_BEAM_TURN) / G_BEAM_TURN);
	int b = (int)((30 + 60 * fabsf(sw)) * f);
	if (fabsf(sw) < 0.2f || b < 8) return;                     /* the beam end on: nothing to see */
	for (int rep = -1; rep <= 1; rep++) {
		float x = -SKY_SPAN / 2 - sky_off + rep * SKY_SPAN + G_LIGHT_X * (SKY_SPAN / 320), y = hz + 2650;
		float ex = x + 7000 * sw;
		if ((x < SCR_L && ex < SCR_L) || (x > SCR_R && ex > SCR_R)) continue;
		sline(x, y, ex, y - 250, b);
	}
}

/* the southernmost buoy: a squat striped buoy on its base, one path: across the foot, up the left, over the dome, down the
   right to the top stripe, across, back down the left, across the lower stripe and down the right; its name on it near */
static void draw_buoy(float x, float y, float s)
{
	static const float bu[][2] = { { 0.5f, 0 }, { -0.5f, 0 }, { -0.5f, 0.62f }, { -0.42f, 0.78f }, { -0.25f, 0.9f },
		{ 0, 0.95f }, { 0.25f, 0.9f }, { 0.42f, 0.78f }, { 0.5f, 0.62f }, { 0.5f, 0.42f }, { -0.5f, 0.42f },
		{ -0.5f, 0.22f }, { 0.5f, 0.22f }, { 0.5f, 0 } };
	float h = 3200 * s, w = 2200 * s;
	if (h < 150) { line(x, y, x, y + h, 60); return; }
	box(x - w * 0.5f, y, x + w * 0.5f, y + h);
	int n = h > 800 ? (int)(sizeof bu / sizeof bu[0]) : 9;      /* far: the outline only */
	for (int i = 1; i < n; i++)
		line(x + bu[i - 1][0] * w, y + bu[i - 1][1] * h, x + bu[i][0] * w, y + bu[i][1] * h, 85);
	g_text(x, y + 0.52f * h, "SOUTHERNMOST", (int)(1.2f * s), 100);
}

/* ---- HURRICANE RUN: a storm coming ashore. No sun: a low cloud base right across the sky, lightning now and then, rain
   streaks driven across the screen; palms bent over by the wind with their fronds streaming, boarded-up shacks, and
   EVAC ROUTE signs at the kerb. The wind blows from the right (off the sea), so everything leans left. ---- */
#define G_BOLT_EVERY  170         /* frames between lightning strikes (each strike picks its own place) */
#define G_BOLT_LEN      5         /* frames a strike shows */
#ifdef VD_UVMC2
#define G_RAIN          4         /* rain streaks: each is a beam jump, and the cart pays for every jump */
#else
#define G_RAIN         10
#endif

/* the gusts: 0..1, slow, shared by the palms, the rain and the grass */
static float g_gust(void) { return 0.5f + 0.5f * sinf(g_tick * 0.045f); }

/* horizon: the cloud base, one path across the sky (brighter during a strike), the bolt from it down to the sea, and
   the rain in screen space */
static void g_sky_storm(float f)
{
	static const short cl_x[] = { 0, 10, 18, 26, 36, 44, 54, 62, 72, 82, 90, 100, 110, 120, 130, 140, 150, 160 };
	static const short cl_h[] = { 4600, 4300, 4700, 4400, 4900, 4500, 4300, 4800, 4400, 4700, 4300, 4600, 5000, 4500,
		4800, 4400, 4700, 4600 };   /* units of 160 */
	unsigned t = g_tick % G_BOLT_EVERY, strike = t < G_BOLT_LEN;
	ridge(cl_x, cl_h, (int)(sizeof cl_x / sizeof cl_x[0]), 160, strike ? 80 : 40, f);
	int b = (int)(110 * f);
	if (strike && b >= 8) {                                     /* a jagged bolt in one path, placed by the strike's number */
		unsigned h = hsh(g_tick / G_BOLT_EVERY);
		float x = SCR_L + 2000 + (float)(h % 1000) / 1000 * (SCR_R - SCR_L - 4000), y = hz + 4500, step = 4500 / 6.0f;
		for (int k = 1; k <= 6; k++) {
			float nx = x + (float)((int)(hsh(h + k) % 1400) - 700), ny = y - step;
			sline(x, y, nx, ny, t < 2 ? b + 17 : b);
			x = nx; y = ny;
		}
	}
	int rb = (int)(45 * f);
	if (rb < 8) return;
	float gx = 500 + 500 * g_gust();                           /* the rain slants harder in a gust */
	for (int k = 0; k < G_RAIN; k++) {                          /* streaks fall fast and drift left with the wind */
		unsigned h = hsh(k * 7u + 3u), span = (unsigned)(SCR_R - SCR_L), rise = (unsigned)(SCR_T - hz);
		float x = SCR_L + (float)((h % span + span - g_tick * 160u % span) % span);   /* integers: no float drift */
		float y = SCR_T - (float)((h / 7u % rise + g_tick * 900u % rise) % rise);
		sline(x, y, x - gx, y - 1300, rb);
	}
}

/* a palm bent over by the wind: the trunk curving downwind to the crown, then each frond out downwind and back to the
   crown, one path; the fronds flap with the gusts */
static void draw_bentpalm(float x, float y, float s)
{
	float h = 3000 * s, g = g_gust(), lean = (0.25f + 0.1f * g) * h;
	if (h < 150) { line(x, y, x - lean * 0.3f, y + h, 55); return; }
	box(x - lean - 1400 * s, y, x + 300 * s, y + h * 1.1f);
	float px = x, py = y;
	for (int k = 1; k <= 3; k++) {                              /* trunk, bending more towards the top */
		float u = k / 3.0f, qx = x - lean * u * u, qy = y + h * u;
		line(px, py, qx, qy, 60);
		px = qx; py = qy;
	}
	if (h < 600) return;
	static const float fr[4][2] = { { -0.95f, 0.4f }, { -1.1f, 0.02f }, { -0.95f, -0.38f }, { -0.6f, -0.72f } };   /* a fan, drooping */
	for (int k = 0; k < 4; k++) {                              /* fronds streaming downwind */
		float fl = 1500 * s * (0.8f + 0.2f * g), flap = (g_tick / 3 + k) & 1 ? 0.08f : -0.08f;
		line(px, py, px + fr[k][0] * fl, py + (fr[k][1] + flap) * fl, 70);
		line(px + fr[k][0] * fl, py + (fr[k][1] + flap) * fl, px, py, 70);
	}
}

/* ---- SKYLINE NIGHT: downtown after dark under the moon. A skyline of towers, spires and a mast with a blinking red
   beacon; street lamps, office towers, palms and billboards with their own gags by the road; the underpass. ---- */
#define G_MAST_X      101         /* the mast, in the skyline's units of 160 */
#define G_BEACON       25         /* frames on, then off */

/* horizon, units of 160: towers with stepped, spired and slanted tops, the mast on the tallest; one path. Kept to 36
   points: on the cart the first version (46 points, two lines of gags up to 24 letters, objects every 4 segments)
   reached 32,052 (gate 30,300) all through the phase, whenever a billboard came near */
static void g_sky_skyline(float f)
{
	static const short sk_x[] = { 0, 6, 6, 12, 12, 16, 16, 22, 24, 26, 26, 34, 34, 40, 40, 58, 58, 64, 64, 86, 86, 96, 96, 100, 101, 102, 106, 106, 114, 114, 122, 126, 130, 148, 148, 160 };
	static const short sk_h[] = { 400, 400, 1800, 1800, 2600, 2600, 1600, 1600, 3400, 1600, 1200, 1200, 2900, 2900, 1100, 1100, 3200, 3700, 1400, 1400, 2800, 2800, 4000, 4000, 5600, 4000, 4000, 1900, 1900, 2700, 2700, 3300, 2700, 2700, 400, 400 };
	ridge(sk_x, sk_h, (int)(sizeof sk_x / sizeof sk_x[0]), 160, 50, f);
	int b = (int)(110 * f);
	if (b < 8 || (g_tick / G_BEACON & 1)) return;
	for (int rep = -1; rep <= 1; rep++) {                       /* the beacon: a small cross on the mast top */
		float x = -SKY_SPAN / 2 - sky_off + rep * SKY_SPAN + G_MAST_X * (SKY_SPAN / 160), y = hz + 5600;
		if (x < SCR_L || x > SCR_R) continue;
		sline(x - 180, y, x + 180, y, b);
	}
}

/* billboard set back from the road: up the left leg, along the foot of the board, round it, back along its foot to the
   right leg and down, one path; its gag on it when near, short: on the cart text costs by the letter */
static void draw_billboard(float x, float y, float s, unsigned which)
{
	static const char *gag[][2] = { { "GATOR LAW", "WE SUE" }, { "BAIL", "OPEN LATE" }, { "DIVORCE", "DRIVE IN" } };
	float w = 2600 * s, by = y + 1500 * s, bh = 1300 * s, lx = x - 0.6f * w, rx = x + 0.6f * w;
	if (bh < 120) { line(x - w, by, x + w, by, 55); return; }
	box(x - w, y, x + w, by + bh);
	line(lx, y, lx, by, 60);
	line(lx, by, x + w, by, 80);
	line(x + w, by, x + w, by + bh, 80);
	line(x + w, by + bh, x - w, by + bh, 80);
	line(x - w, by + bh, x - w, by, 80);
	line(x - w, by, rx, by, 80);
	line(rx, by, rx, y, 60);
	int size = (int)(1.3f * s);
	const char *const *g = gag[which % 3];
	g_text(x, by + bh * 0.7f, g[0], size, 100);
	g_text(x, by + bh * 0.3f, g[1], size, 100);
}

/* ---- CASINO MILE: the finale, the strip at night. Casino towers, a fake volcano that erupts now and then and two
   searchlights sweeping the sky; by the road casino hotels with pulsing neon bands and their names, a club sign with a
   neon showgirl kicking, sleazy boards at the kerb and palms; the finish gantry under a flashing JACKPOT! marquee.
   Neon moves by brightness and by moving a point, never by adding lines. Everything is our own: no real casino names,
   shapes or signs. ---- */
#define G_ERUPT_EVERY 600         /* frames: 12 s */
#define G_ERUPT_LEN    90
#define G_VOLC_X       47         /* the crater, in the skyline's units of 160 */

/* horizon, units of 160: casino towers (a curved top, a tiered one, a slab), the volcano with its crater, a sign pylon
   and more towers; one path. Then the searchlights and, now and then, the eruption */
static void g_sky_casino(float f)
{
	static const short cs_x[] = { 0, 8, 8, 10, 13, 16, 18, 18, 24, 24, 27, 27, 33, 33, 36, 46, 48, 58, 62, 62, 63, 63,
		66, 72, 72, 84, 84, 92, 92, 104, 104, 112, 118, 124, 124, 134, 134, 160 };
	static const short cs_h[] = { 300, 300, 3200, 3700, 3900, 3700, 3200, 900, 900, 2600, 2600, 3300, 3300, 600, 600,
		2200, 2200, 500, 500, 4600, 4600, 500, 500, 500, 2800, 2800, 1700, 1700, 3600, 3600, 1200, 1200, 2900, 1200,
		2000, 2000, 300, 300 };
	ridge(cs_x, cs_h, (int)(sizeof cs_x / sizeof cs_x[0]), 160, 50, f);
	int b = (int)(40 * f);
	if (b < 8) return;
	for (int k = 0; k < 2; k++) {                               /* searchlights from behind the towers, crossing */
		float a = 0.45f * sinf(g_tick * 0.021f + k * 2.2f), bx = (k ? 0.3f : -0.35f) * (SCR_R - SCR_L);
		sline(bx, hz + 400, bx + 16000 * sinf(a), hz + 400 + 16000 * cosf(a), b);
	}
	unsigned t = g_tick % G_ERUPT_EVERY;
	if (t >= G_ERUPT_LEN) return;
	float p = (float)t / G_ERUPT_LEN, up = 4000 * sinf(PI * p);   /* the fountain rises and falls back */
	int lb = (int)((g_tick & 2 ? 110 : 85) * f);
	static const float tip[4][2] = { { -0.8f, 0.6f }, { -0.25f, 1 }, { 0.3f, 0.9f }, { 0.85f, 0.55f } };
	for (int rep = -1; rep <= 1; rep++) {                       /* lava in one path: out to each tip and back */
		float x = -SKY_SPAN / 2 - sky_off + rep * SKY_SPAN + G_VOLC_X * (SKY_SPAN / 160), y = hz + 2200;
		if (x < SCR_L - 3000 || x > SCR_R + 3000) continue;
		for (int i = 0; i < 4; i++) {
			float tx = x + tip[i][0] * 2600 * p, ty = y + tip[i][1] * up;
			sline(x, y, tx, ty, lb);
			sline(tx, ty, x, y, lb);
		}
	}
}

/* casino hotel, set back: the slab with a rounded crown in one path, a neon band across its front pulsing, and its
   name on it when near (short: on the cart text costs by the letter) */
static void draw_casino(float x, float y, float s, unsigned v)
{
	static const char *name[] = { "LUCKY 7", "GOLD GATOR", "JACKPOT" };
	float h = 7600 * s * (0.85f + 0.1f * (float)(v % 3)), w = 1900 * s, c = h * 0.88f;
	if (h < 200) { line(x, y, x, y + h, 60); return; }
	box(x - w, y, x + w, y + h);
	line(x - w, y, x - w, y + c, 75);
	float px = x - w, py = y + c;
	for (int k = 1; k <= 6; k++) {                              /* the crown, a half dome */
		float a = PI - PI * k / 6, qx = x + w * cosf(a), qy = y + c + (h - c) * sinf(a);
		line(px, py, qx, qy, 75);
		px = qx; py = qy;
	}
	line(x + w, y + c, x + w, y, 75);
	if (h < 2500) return;
	int band = (g_tick / 10 + v) & 1 ? 120 : 70;                 /* one band, all of it at one level: one change */
	line(x + w, y + h * 0.3f, x - w, y + h * 0.3f, band);
	line(x - w, y + h * 0.3f, x - w, y + h * 0.36f, band);
	line(x - w, y + h * 0.36f, x + w, y + h * 0.36f, band);
	g_text(x, y + h * 0.6f, name[v % 3], (int)(1.4f * s), 100);
}

/* the club pole sign: the pole, the board, and on it a neon showgirl, her outline in one path: one arm up, a plume, and
   a high kick that comes and goes; one cheeky line under the board when near. Retro roadside neon, nothing explicit.
   On the cart she is 19 points and only on the nearer signs: the first outline (33 points, on every sign in view) took
   the finale to 32,838 (gate 30,300) */
static void draw_club(float x, float y, float s, unsigned v)
{
	static const char *line1[] = { "GENTS CLUB", "NUDE ISH" };
	float h = 4200 * s, bw = 1100 * s, bh = 1700 * s, by = y + h - bh;
	if (h < 150) { line(x, y, x, y + h, 55); return; }
	box(x - bw, y, x + bw, y + h);
	line(x, y, x, by, 55);                                      /* pole, then round the board */
	line(x, by, x + bw, by, 90);
	line(x + bw, by, x + bw, y + h, 90);
	line(x + bw, y + h, x - bw, y + h, 90);
	line(x - bw, y + h, x - bw, by, 90);
	line(x - bw, by, x, by, 90);
	if (h < 2000) return;                                       /* far: the board alone */
	int kick = (g_tick / 12) & 1;
	static const float up[3][2] = { { 0.36f, 0.76f }, { 0.41f, 0.82f }, { 0.16f, 0.65f } },
		down[3][2] = { { 0.07f, 0.02f }, { 0.13f, 0 }, { 0.09f, 0.26f } };
	const float (*l2)[2] = kick ? up : down;                        /* the same point count either way: same cost */
	const float g[][2] = { { -0.1f, 0 }, { -0.02f, 0 }, { -0.03f, 0.25f }, { 0.02f, 0.42f },   /* front of the standing leg */
		{ l2[0][0], l2[0][1] }, { l2[1][0], l2[1][1] }, { l2[2][0], l2[2][1] },        /* the other leg, kicking or down */
		{ 0.06f, 0.55f }, { 0.13f, 0.67f }, { 0.05f, 0.75f }, { 0.16f, 0.97f }, { 0.04f, 0.83f },   /* hip, bust, the raised arm */
		{ 0.07f, 0.9f }, { -0.07f, 1 }, { -0.04f, 0.86f },                            /* face, the plume */
		{ -0.07f, 0.74f }, { -0.12f, 0.48f }, { -0.08f, 0.25f }, { -0.1f, 0 } };      /* the back and down the leg */
	for (unsigned i = 1; i < sizeof g / sizeof g[0]; i++)
		line(x + g[i - 1][0] * 2 * bw, by + 0.08f * bh + g[i - 1][1] * 0.84f * bh,
		     x + g[i][0] * 2 * bw, by + 0.08f * bh + g[i][1] * 0.84f * bh, 110);
	g_text(x, by - 0.3f * bh, line1[v % 2], (int)(1.3f * s), 100);
}

/* sleazy boards at the kerb */
static void draw_sleaze(float x, float y, float s, unsigned v)
{
	static const char *gag[][2] = { { "NO TELL", "MOTEL" }, { "PAWN", "NO QUESTIONS" }, { "GATOR", "WRESTLING" },
		{ "BAIL", "BONDS" } };
	draw_board(x, y, s, gag[v % 4][0], gag[v % 4][1]);
}

/* the JACKPOT! marquee over the finish gantry: a board on the beam, flashing all at once, its word when near */
static void g_marquee(float cx, float sy, float s, float hw)
{
	float hh = 4200 * s, l = cx - hw * 1.15f, r = cx + hw * 1.15f, top = sy + hh * 1.45f;
	if (hh < 250 || s > 2.4f) return;
	int b = (g_tick / 6) & 1 ? 127 : 80;
	line(l, sy + hh, l, top, b);
	line(l, top, r, top, b);
	line(r, top, r, sy + hh, b);
	g_text(cx, sy + hh * 1.22f, "JACKPOT!", (int)(1.6f * s), 120);
}
