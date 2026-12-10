import Toybox.Lang;

// The workout from the server, checked against docs/FORMAT.md. Only use a dictionary that parse() accepted.
module Workout {

    // Ok: { :ok => true, :workout => Dictionary }   Error: { :ok => false, :error => String }
    function parse(data as Dictionary?) as Dictionary {
        var error = check(data);
        return error == null ? { :ok => true, :workout => data } : { :ok => false, :error => error };
    }

    function sportOf(w as Dictionary) as String {
        var sport = w["sport"] as String?;
        if (sport == null) {
            return "strength";
        }
        return sport.equals("strength") || sport.equals("cardio") ? sport : "other";
    }

    function workSteps(w as Dictionary) as Number {
        var steps = w["steps"] as Array<Dictionary>;
        var count = 0;
        for (var i = 0; i < steps.size(); i++) {
            if ("work".equals(steps[i]["kind"] as Object?)) {
                count++;
            }
        }
        return count;
    }

    // Rest and timed seconds, plus 40 for each reps or max step.
    function estimateSeconds(w as Dictionary) as Number {
        var steps = w["steps"] as Array<Dictionary>;
        var total = 0;
        for (var i = 0; i < steps.size(); i++) {
            var seconds = steps[i]["seconds"] as Number or Long or Null;
            total += seconds == null ? 40 : seconds.toNumber();
        }
        return total;
    }

    // The first problem, or null when the workout is valid.
    function check(data as Dictionary?) as String? {
        if (data == null) {
            return "no data";
        }
        var format = data["format"] as Object?;
        if (!isInt(format, 1, 2147483647)) {
            return "format";
        }
        if ((format as Number) != 1) {
            return "format " + format + ": update just-train";
        }
        if (!isText(data["id"] as Object?, 64)) {
            return "id";
        }
        var name = data["name"] as Object?;
        if (!(name instanceof String)) {
            return "name";
        }
        var sport = data["sport"] as Object?;
        if (sport != null && !(sport instanceof String)) {
            return "sport";
        }
        var steps = data["steps"] as Object?;
        if (!(steps instanceof Array) || steps.size() == 0) {
            return "no steps";
        }
        if (steps.size() > 150) {
            return "over 150 steps";
        }
        var refs = {} as Dictionary<String, Boolean>;
        for (var i = 0; i < steps.size(); i++) {
            var error = checkStep(steps[i] as Object?, refs);
            if (error != null) {
                return "step " + (i + 1) + ": " + error;
            }
        }
        return null;
    }

    // Adds a work step's ref to refs.
    function checkStep(step as Object?, refs as Dictionary<String, Boolean>) as String? {
        if (!(step instanceof Dictionary)) {
            return "not an object";
        }
        var kind = step["kind"] as Object?;
        var seconds = step["seconds"] as Object?;
        if ("rest".equals(kind)) {
            return isInt(seconds, 1, 3600) ? null : "seconds";
        }
        if (!"work".equals(kind)) {
            return "kind";
        }
        var ref = step["ref"] as Object?;
        if (!isText(ref, 16)) {
            return "ref";
        }
        if (refs.hasKey(ref as String)) {
            return "duplicate ref";
        }
        refs[ref as String] = true;
        var name = step["name"] as Object?;
        if (!(name instanceof String)) {
            return "name";
        }
        var reps = step["reps"] as Object?;
        if (reps != null && seconds != null) {
            return "reps and seconds";
        }
        if (reps != null && !isInt(reps, 1, 999)) {
            return "reps";
        }
        if (seconds != null && !isInt(seconds, 1, 3600)) {
            return "seconds";
        }
        // Optional fields: the screens rely on their types.
        var texts = ["detail", "section", "note"];
        for (var i = 0; i < texts.size(); i++) {
            var text = step[texts[i]];
            if (text != null && !(text instanceof String)) {
                return texts[i];
            }
        }
        var note = step["note"] as String?;
        if (note != null && note.length() > 80) {
            return "note too long";
        }
        var counts = ["set", "sets"];
        for (var i = 0; i < counts.size(); i++) {
            var count = step[counts[i]];
            if (count != null && !isInt(count as Object?, 0, 2147483647)) {
                return counts[i];
            }
        }
        return null;
    }

    // JSON integers arrive as Number or Long; Float is rejected.
    function isInt(value as Object?, min as Number, max as Number) as Boolean {
        return (value instanceof Number || value instanceof Long) && value >= min && value <= max;
    }

    function isText(value as Object?, max as Number) as Boolean {
        return value instanceof String && value.length() >= 1 && value.length() <= max;
    }
}
