import Toybox.Graphics;
import Toybox.Lang;

// 65000 -> "1:05", 3723000 -> "1:02:03"
function formatDuration(ms as Number) as String {
    var t = ms / 1000;
    var h = t / 3600;
    var m = (t / 60) % 60;
    var s = (t % 60).format("%02d");
    return h > 0 ? h + ":" + m.format("%02d") + ":" + s : m + ":" + s;
}

// "set 2/3", null unless the step has both.
function setText(step as Dictionary) as String? {
    var set = step["set"];
    var sets = step["sets"];
    if (set == null || sets == null) {
        return null;
    }
    return Lang.format("set $1$/$2$", [set, sets]);
}

// The text, ending in "…" when it is wider than maxWidth pixels.
function cut(dc as Graphics.Dc, text as String, font as Graphics.FontDefinition, maxWidth as Number) as String {
    if (dc.getTextWidthInPixels(text, font) <= maxWidth) {
        return text;
    }
    var length = text.length();
    var out = "…";
    while (length > 0) {
        length--;
        out = text.substring(0, length) + "…";
        if (dc.getTextWidthInPixels(out, font) <= maxWidth) {
            break;
        }
    }
    return out;
}

// One line centred at percentY of the height, cut to percentWidth of the width.
function drawLine(dc as Graphics.Dc, percentY as Number, text as String, font as Graphics.FontDefinition, percentWidth as Number) as Void {
    dc.drawText(dc.getWidth() / 2, dc.getHeight() * percentY / 100, font,
        cut(dc, text, font, dc.getWidth() * percentWidth / 100),
        Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
}
