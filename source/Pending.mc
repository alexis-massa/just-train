import Toybox.Application;
import Toybox.Lang;

// Results not yet on the server, oldest first: [{ "id" => String, "result" => Dictionary }].
module Pending {

    // Called when the flush ends; not null while one is running.
    var done as (Method() as Void)? = null;

    function list() as Array<Dictionary> {
        var q = Application.Storage.getValue(Keys.PENDING) as Array<Dictionary>?;
        return q == null ? [] as Array<Dictionary> : q;
    }

    function holds(id as String) as Boolean {
        var q = list();
        for (var i = 0; i < q.size(); i++) {
            if (id.equals(q[i]["id"] as String)) {
                return true;
            }
        }
        return false;
    }

    function add(id as String, result as Dictionary) as Void {
        var q = list();
        q.add({ "id" => id, "result" => result });
        while (q.size() > 0) {
            try {
                store(q);
                return;
            } catch (e) {
                // A stored value is capped (8 KB): the oldest make room for the newest.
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
        var q = list();
        if (what == :keep || q.size() == 0) {
            return false;
        }
        if (what == :dropped) {
            Application.Storage.setValue(Keys.DROPPED, true);
        }
        store(q.slice(1, null));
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
        var q = list();
        var settings = Api.settings();
        if (q.size() == 0 || settings == null) {
            finish();
            return;
        }
        Api.postResult(settings, q[0]["id"] as String, q[0]["result"] as Dictionary, new ResultRequest());
    }

    function finish() as Void {
        var callback = done;
        done = null;
        if (callback != null) {
            callback.invoke();
        }
    }

    function store(q as Array<Dictionary>) as Void {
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
