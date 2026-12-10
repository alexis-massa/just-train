import Toybox.Lang;

// 65000 -> "1:05", 3723000 -> "1:02:03"
function formatDuration(ms as Number) as String {
    var t = ms / 1000;
    var h = t / 3600;
    var m = (t / 60) % 60;
    var s = (t % 60).format("%02d");
    return h > 0 ? h + ":" + m.format("%02d") + ":" + s : m + ":" + s;
}
