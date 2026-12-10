import Toybox.Application;
import Toybox.Lang;

// Results not yet on the server. Each { "id" => String, "result" => Dictionary } has its own key, so the
// cap on one stored value (8 KB) never costs a result; Keys.PENDING lists their numbers, oldest first.
module Pending {

    // Called when the flush ends; not null while one is running.
    var done as (Method() as Void)? = null;

    function queue() as Array<Number> {
        var q = Application.Storage.getValue(Keys.PENDING) as Array<Number>?;
        return q == null ? [] as Array<Number> : q;
    }

    function entry(n as Number) as Dictionary {
        return Application.Storage.getValue(Keys.PENDING + n) as Dictionary;
    }

    function holds(id as String) as Boolean {
        var q = queue();
        for (var i = 0; i < q.size(); i++) {
            if (id.equals(entry(q[i])["id"] as String)) {
                return true;
            }
        }
        return false;
    }

    function add(id as String, result as Dictionary) as Void {
        var q = queue();
        var n = q.size() == 0 ? 0 : q[q.size() - 1] + 1;
        q.add(n);
        while (q.size() > 0) {
            try {
                Application.Storage.setValue(Keys.PENDING + n, { "id" => id, "result" => result }
                    as Dictionary<Application.Storage.KeyType, Application.Storage.ValueType>);
                store(q);
                return;
            } catch (e) {
                // The app's whole storage is full: the oldest makes room.
                Application.Storage.deleteValue(Keys.PENDING + q[0]);
                q = q.slice(1, null);
            }
        }
    }

    // What the server's answer means: FORMAT.md, "Result endpoint".
    function outcome(code as Number) as Symbol {
        if ((code >= 200 && code < 300) || code == 409) {
            return :done;
        }
        return code == 404 ? :dropped : :keep;
    }

    // Applies the answer for the oldest result; false stops the flush.
    function sent(code as Number) as Boolean {
        var what = outcome(code);
        var q = queue();
        if (what == :keep || q.size() == 0) {
            return false;
        }
        if (what == :dropped) {
            Application.Storage.setValue(Keys.DROPPED, true);
        }
        store(q.slice(1, null));
        Application.Storage.deleteValue(Keys.PENDING + q[0]);
        return true;
    }

    // One request at a time. A flush already running also sends what was added since.
    function flush(callback as Method() as Void) as Void {
        var busy = done != null;
        done = callback;
        if (!busy) {
            next();
        }
    }

    function next() as Void {
        var q = queue();
        var settings = Api.settings();
        if (q.size() == 0 || settings == null) {
            finish();
            return;
        }
        var first = entry(q[0]);
        Api.postResult(settings, first["id"] as String, first["result"] as Dictionary, new ResultRequest());
    }

    function finish() as Void {
        var callback = done;
        done = null;
        if (callback != null) {
            callback.invoke();
        }
    }

    function store(q as Array<Number>) as Void {
        Application.Storage.setValue(Keys.PENDING, q as Array<Application.Storage.ValueType>);
    }
}

// makeWebRequest needs a method of an object, not of a module.
class ResultRequest {

    function initialize() {
    }

    function onResponse(code as Number, data as Dictionary or String or Null) as Void {
        if (Pending.sent(code)) {
            Pending.next();
        } else {
            Pending.finish();
        }
    }
}
