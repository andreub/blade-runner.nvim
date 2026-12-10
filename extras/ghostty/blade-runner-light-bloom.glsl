// Blade Runner Light — neon "ink glow" for Ghostty (single pass, light theme only).
// Saturated syntax inks cast a soft tinted halo onto the paper around them, like neon
// light falling on a pale wall; glyphs themselves stay crisp and untouched.
// Theme-scoped: does nothing unless the Blade Runner Light background is on screen.
// Can be listed together with the dark two-pass bloom: each shader passes the other theme through.
// Works on both blending pipelines: native sRGB (macOS default) and Ghostty's linear-corrected
// sRGB framebuffer (Linux; macOS with alpha-blending = linear). The pipeline is detected from
// the canvas colour itself; on the native path the output is bit-for-bit what it always was.

#define BLOOM_SCALE 1.0         // 0.5 on non-Retina (1x) displays
const float GLOW_RADIUS = 9.0;     // halo radius in px at BLOOM_SCALE 1.0
const float GLOW_GAIN = 2.6;       // how quickly the halo saturates near dense ink
const float GLOW_STRENGTH = 0.42;  // max tint applied to the paper (0 disables)
const int   GLOW_TAPS = 48;

// BEGIN GENERATED PALETTE — do not edit by hand; run scripts/build.lua
const vec3 BG0 = vec3(0.95294, 0.94510, 0.92549); // #F3F1EC bg
const vec3 BG1 = vec3(0.91765, 0.90588, 0.88235); // #EAE7E1 bg_highlight
const vec3 BG_DARK = vec3(0.91373, 0.90196, 0.87451); // #E9E6DF bg_dark
// END GENERATED PALETTE

bool nearColor(vec3 a, vec3 b, float tol) {
    vec3 d = abs(a - b);
    return max(d.r, max(d.g, d.b)) < tol;
}

bool isLightCanvas(vec3 c) {
    return nearColor(c, BG0, 0.004) || nearColor(c, BG1, 0.004) || nearColor(c, BG_DARK, 0.004);
}

// Zero-pow IEC 61966-2-1 sRGB <-> linear (0/255 quantized byte error across all 256 levels)
vec3 linearToSrgb(vec3 c) {
    vec3 cl = clamp(c, 0.0, 1.0);
    vec3 s1 = sqrt(cl);
    vec3 s2 = sqrt(s1);
    vec3 s3 = sqrt(s2);
    vec3 hi = -0.0012559 + 0.6480199 * s1 + 0.7027361 * s2 - 0.3303434 * s3 - 0.0191994 * cl;
    return mix(cl * 12.92, hi, step(vec3(0.0031308), cl));
}

vec3 srgbToLinear(vec3 c) {
    vec3 cs = clamp(c, 0.0, 1.0);
    vec3 c2 = cs * cs;
    vec3 hi = 0.0007323 + 0.0411910 * cs + 0.3112810 * c2 + 0.6576056 * c2 * sqrt(cs) - 0.0107855 * c2 * cs;
    return mix(cs / 12.92, hi, step(vec3(0.04045), cs));
}

// Canvas as seen through a linear sRGB framebuffer: compared in the sRGB domain (half-byte
// tolerance). Strictly disjoint from isLightCanvas for the three canvas colours.
bool isLightCanvasLin(vec3 c) {
    vec3 s = linearToSrgb(c);
    return nearColor(s, BG0, 0.002) || nearColor(s, BG1, 0.002) || nearColor(s, BG_DARK, 0.002);
}

float luma(vec3 c) { return dot(c, vec3(0.2126, 0.7152, 0.0722)); }

// How much a pixel counts as neon ink: saturated and clearly darker than the paper.
// Neutral text (fg, comments, gutter) and pale tinted surfaces are excluded.
float inkWeight(vec3 c) {
    float mx = max(c.r, max(c.g, c.b));
    float mn = min(c.r, min(c.g, c.b));
    return smoothstep(0.16, 0.30, mx - mn) * (1.0 - smoothstep(0.50, 0.66, luma(c)));
}

// Fully saturated hue of an ink pixel (what the "neon" would emit).
vec3 neonHue(vec3 c) {
    float mx = max(c.r, max(c.g, c.b));
    float mn = min(c.r, min(c.g, c.b));
    return (c - mn) / max(mx - mn, 1e-4);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 px = 1.0 / iResolution.xy;
    vec2 uv = fragCoord * px;
    vec4 base = texture(iChannel0, uv);

    // Screen-uniform theme lock: corners + centre must show the light canvas, either as native
    // sRGB or through a linear sRGB framebuffer. Native wins whenever any anchor matches it, so a
    // native frame can never be mistaken for a linear one.
    vec3 a0 = texture(iChannel0, vec2(4.0, 4.0) * px).rgb;
    vec3 a1 = texture(iChannel0, vec2(iResolution.x - 4.0, 4.0) * px).rgb;
    vec3 a2 = texture(iChannel0, vec2(4.0, iResolution.y - 4.0) * px).rgb;
    vec3 a3 = texture(iChannel0, (iResolution.xy - 4.0) * px).rgb;
    vec3 a4 = texture(iChannel0, vec2(0.5)).rgb;
    bool isSrgb = isLightCanvas(a0) || isLightCanvas(a1) || isLightCanvas(a2)
        || isLightCanvas(a3) || isLightCanvas(a4);
    bool isLinear = !isSrgb && (isLightCanvasLin(a0) || isLightCanvasLin(a1)
        || isLightCanvasLin(a2) || isLightCanvasLin(a3) || isLightCanvasLin(a4));
    if (!(isSrgb || isLinear) || GLOW_STRENGTH <= 0.0) {
        fragColor = base;
        return;
    }

    // All colour maths below runs on sRGB values (the palette thresholds are sRGB).
    vec3 baseS = isLinear ? linearToSrgb(base.rgb) : base.rgb;

    // Gaussian-weighted golden-angle spiral gather of neon ink around this pixel. Under a linear
    // sRGB framebuffer the hardware bilinear filter averages in linear light, so the halo differs
    // slightly (a few percent) from the native-sRGB halo; it is smooth either way.
    float radius = GLOW_RADIUS * BLOOM_SCALE;
    float sigma2 = 2.0 * (0.5 * radius) * (0.5 * radius);
    vec3 acc = vec3(0.0);
    float wsum = 0.0;
    for (int i = 0; i < GLOW_TAPS; i++) {
        float fi = float(i) + 0.5;
        float r = radius * sqrt(fi / float(GLOW_TAPS));
        float a = fi * 2.39996323;
        vec2 o = vec2(cos(a), sin(a)) * r;
        float w = exp(-(r * r) / sigma2);
        vec3 c = texture(iChannel0, uv + o * px).rgb;
        if (isLinear) c = linearToSrgb(c);
        acc += w * inkWeight(c) * neonHue(c);
        wsum += w;
    }
    vec3 halo = acc / wsum;
    float amount = max(halo.r, max(halo.g, halo.b));
    vec3 hue = halo / max(amount, 1e-4);

    // Tint only the paper (light pixels); ink and dark text stay crisp.
    float paper = smoothstep(0.62, 0.78, luma(baseS));
    float k = GLOW_STRENGTH * paper * (1.0 - exp(-GLOW_GAIN * amount));
    vec3 tinted = baseS * mix(vec3(1.0), hue, 0.85);
    vec3 outS = mix(baseS, tinted, k);
    if (isLinear) {
        // Re-encode only the change, so pixels the glow does not touch stay bit-exact.
        fragColor = vec4(base.rgb + (srgbToLinear(outS) - srgbToLinear(baseS)), base.a);
    } else {
        fragColor = vec4(outS, base.a);
    }
}
