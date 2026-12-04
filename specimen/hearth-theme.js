// Hearth personal colour theming, in the browser.
//
// The same maths as ColorTheme (rails/models/color_theme.rb): one person's
// colour becomes the accent tokens (their hue, lightness moved until it
// reads at 4.6:1 or better) and faintly tinted neutrals, for light and
// dark. Works in OKLCH, where lightness is perceptual, so moving only L
// keeps a colour recognisably theirs.
//
//   Hearth.hearthTheme("#ec4899")       // -> { light: {...}, dark: {...}, css }
//   Hearth.applyHearthTheme("#ec4899")  // writes <style id="theme-tokens">
//
// On a server-rendered app, do this on the server instead (ColorTheme) so
// the first paint is already in their colour.

const GREY = 0.03; // below this chroma a colour is a grey: keep the default cool tint
const DEFAULT_HUE = 262.0;
const MIN_CONTRAST = 4.6;

const linear = (c) => (c <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4);
const gamma = (c) => (c <= 0.0031308 ? c * 12.92 : 1.055 * c ** (1 / 2.4) - 0.055);

function fromHex(hex) {
  const [r, g, b] = hex.replace("#", "").match(/../g).map((p) => linear(parseInt(p, 16) / 255));
  const l = Math.cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
  const m = Math.cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
  const s = Math.cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
  const L = 0.2104542553 * l + 0.793617785 * m - 0.0040720468 * s;
  const A = 1.9779984951 * l - 2.428592205 * m + 0.4505937099 * s;
  const B = 0.0259040371 * l + 0.7827717662 * m - 0.808675766 * s;
  return [L, Math.hypot(A, B), ((Math.atan2(B, A) * 180) / Math.PI + 360) % 360];
}

function rgb(L, C, h) {
  const rad = (h * Math.PI) / 180;
  const a = C * Math.cos(rad), b = C * Math.sin(rad);
  const l = (L + 0.3963377774 * a + 0.2158037573 * b) ** 3;
  const m = (L - 0.1055613458 * a - 0.0638541728 * b) ** 3;
  const s = (L - 0.0894841775 * a - 1.291485548 * b) ** 3;
  return [
    4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
    -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
    -0.0041960863 * l - 0.7034186147 * m + 1.707614701 * s,
  ];
}
const inGamut = (c) => c.every((v) => v >= -0.0001 && v <= 1.0001);

// Out-of-gamut colours come back by lowering chroma, never by clipping
// channels (which would shift the hue).
function toHex(L, C, h) {
  L = Math.min(1, Math.max(0, L));
  let channels = rgb(L, C, h);
  if (!inGamut(channels)) {
    let low = 0, high = C;
    for (let i = 0; i < 12; i++) {
      const mid = (low + high) / 2;
      inGamut(rgb(L, mid, h)) ? (low = mid) : (high = mid);
    }
    channels = rgb(L, low, h);
  }
  return "#" + channels.map((c) => Math.round(gamma(Math.min(1, Math.max(0, c))) * 255).toString(16).padStart(2, "0")).join("");
}

function luminance(hex) {
  const [r, g, b] = hex.replace("#", "").match(/../g).map((p) => linear(parseInt(p, 16) / 255));
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}
function contrast(a, b) {
  const [lo, hi] = [luminance(a), luminance(b)].sort((x, y) => x - y);
  return (hi + 0.05) / (lo + 0.05);
}
function rgba(hex, alpha) {
  const [r, g, b] = hex.replace("#", "").match(/../g).map((p) => parseInt(p, 16));
  return `rgba(${r}, ${g}, ${b}, ${alpha})`;
}

function hearthTheme(hex) {
  const match = /^#?([0-9a-f]{6})$/i.exec(String(hex).trim());
  if (!match) return null;
  const [l, c, h] = fromHex(match[1].toLowerCase());
  const tintHue = c < GREY ? DEFAULT_HUE : h;
  const tint = (lightness, chroma) => toHex(lightness, chroma * (c < GREY ? 0.6 : 1), tintHue);
  const shade = (value, delta) => { const [L, C, H] = fromHex(value.slice(1)); return toHex(L + delta, C, H); };
  const readable = (on, from, step) => {
    let lightness = from, value = toHex(lightness, c, h);
    while (contrast(value, on) < MIN_CONTRAST && lightness >= 0.05 && lightness <= 0.98) {
      lightness += step;
      value = toHex(lightness, c, h);
    }
    return value;
  };

  const lightBg = tint(0.972, 0.010);
  const lightAccent = readable(lightBg, Math.min(l, 0.62), -0.01);
  const light = {
    "--bg": lightBg,
    "--surface-sunken": tint(0.983, 0.007),
    "--border": tint(0.926, 0.012),
    "--border-strong": tint(0.872, 0.016),
    "--accent": lightAccent,
    "--accent-hover": shade(lightAccent, -0.06),
    "--accent-soft": toHex(0.957, Math.min(c * 0.3, 0.035), h),
    "--accent-fg": "#ffffff",
  };

  const darkBg = tint(0.172, 0.012);
  const darkAccent = readable(darkBg, Math.max(l, 0.74), 0.01);
  const dark = {
    "--bg": darkBg,
    "--surface": tint(0.215, 0.015),
    "--surface-sunken": tint(0.245, 0.017),
    "--border": tint(0.298, 0.019),
    "--border-strong": tint(0.372, 0.022),
    "--accent": darkAccent,
    "--accent-hover": shade(darkAccent, 0.05),
    "--accent-soft": rgba(darkAccent, 0.16),
    "--accent-fg": darkBg,
  };

  const decl = (t) => Object.entries(t).map(([k, v]) => `${k}:${v}`).join(";");
  return { light, dark, css: `:root{${decl(light)}}@media (prefers-color-scheme: dark){:root{${decl(dark)}}}` };
}

function applyHearthTheme(hex) {
  const theme = hearthTheme(hex);
  if (!theme) return;
  let style = document.getElementById("theme-tokens");
  if (!style) {
    style = document.createElement("style");
    style.id = "theme-tokens";
    document.head.append(style);
  }
  style.textContent = theme.css;
  return theme;
}

// White or near-black text on a person's colour (their avatar, --user-fg).
function contrastColor(hex) {
  const [r, g, b] = hex.replace("#", "").match(/../g).map((p) => parseInt(p, 16));
  return (0.2126 * r + 0.7152 * g + 0.0722 * b) / 255 > 0.55 ? "#111827" : "#ffffff";
}

// The curated palette people pick from.
const PALETTE = [
  "#6366f1", "#8b5cf6", "#ec4899", "#f43f5e", "#ef4444", "#f97316", "#f59e0b", "#eab308",
  "#84cc16", "#22c55e", "#10b981", "#14b8a6", "#06b6d4", "#0ea5e9", "#3b82f6", "#64748b",
  "#a8a29e", "#d97706", "#9333ea", "#0f766e",
];

// A plain <script> (works from file:// too): everything on window.Hearth.
// In a bundled app, add `export` to the functions above instead.
window.Hearth = { hearthTheme, applyHearthTheme, contrastColor, PALETTE };
