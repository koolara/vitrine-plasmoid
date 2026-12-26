.pragma library

// Number formatting follows ftop (Sources/FtopCore/Format.swift).

function clamp(v, lo, hi) {
    return Math.max(lo, Math.min(hi, v));
}

function percent(v) {
    if (v === undefined || v === null || isNaN(v))
        return "—";
    return String(Math.round(clamp(v, 0, 100)));
}

// GiB, like ftop: "21.5", "0.01", "36".
function gigabytes(bytes) {
    if (!bytes || isNaN(bytes))
        return "0.0";
    var g = bytes / 1073741824;
    if (g >= 100)
        return String(Math.round(g));
    if (g < 0.1 && g > 0)
        return g.toFixed(2);
    return g.toFixed(1);
}

function gigabytesTotal(bytes) {
    if (!bytes || isNaN(bytes))
        return "0";
    var g = bytes / 1073741824;
    // Whole numbers stay whole ("8 GB"), big totals are rounded ("63 GB"),
    // and small fractional ones keep a decimal.
    if (Math.abs(g - Math.round(g)) < 0.05 || g >= 10)
        return String(Math.round(g));
    return g.toFixed(1);
}

// GHz from MHz: "1.56", "0.30".
function gigahertz(mhz) {
    if (!mhz || isNaN(mhz))
        return "—";
    return (mhz / 1000).toFixed(2);
}

// Watts: "3.1", "18.6", "112".
function watts(w, compact) {
    if (w === undefined || w === null || isNaN(w))
        return "—";
    if (compact && w >= 10)
        return String(Math.round(w));
    if (w >= 100)
        return String(Math.round(w));
    return w.toFixed(1);
}

function degrees(c) {
    if (!c || isNaN(c))
        return "—";
    return Math.round(c) + " °C";
}
