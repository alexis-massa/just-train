import Toybox.Lang;
import Toybox.Time;

// The result to send back: docs/FORMAT.md, "Result".
module Result {

    function build(steps as Array<Dictionary>, log as Dictionary, startedAt as Time.Moment,
                   endedAt as Time.Moment, rpe as Number?) as Dictionary {
        var done = [] as Array<Dictionary>;
        for (var i = 0; i < steps.size(); i++) {
            var ref = steps[i]["ref"] as String?;
            if (!"work".equals(steps[i]["kind"] as Object?) || !log.hasKey(ref)) {
                continue;
            }
            var entry = log[ref] as Dictionary;
            var key = entry.hasKey("reps") ? "reps" : "seconds";
            done.add({ "ref" => ref, key => entry[key] });
        }
        var result = {
            "format" => 1,
            "started_at" => isoUtc(startedAt),
            "ended_at" => isoUtc(endedAt),
            "steps" => done
        } as Dictionary;
        if (rpe != null) {
            result["rpe"] = rpe;
        }
        return result;
    }

    function isoUtc(m as Time.Moment) as String {
        var t = Time.Gregorian.utcInfo(m, Time.FORMAT_SHORT);
        return Lang.format("$1$-$2$-$3$T$4$:$5$:$6$Z", [t.year, (t.month as Number).format("%02d"),
            t.day.format("%02d"), t.hour.format("%02d"), t.min.format("%02d"), t.sec.format("%02d")]);
    }

    // Percent-encodes everything but the URL's unreserved characters.
    function encodeSegment(s as String) as String {
        var bytes = s.toUtf8Array();
        var out = "";
        for (var i = 0; i < bytes.size(); i++) {
            var b = bytes[i];
            var keep = (b >= 65 && b <= 90) || (b >= 97 && b <= 122) || (b >= 48 && b <= 57)
                || b == 45 || b == 46 || b == 95 || b == 126;
            out += keep ? b.toChar().toString() : "%" + b.format("%02X");
        }
        return out;
    }
}
