import Toybox.Application;
import Toybox.Communications;
import Toybox.Lang;

module Api {

    // { "server", "token" }; null when server is empty.
    function settings() as Dictionary? {
        var server = Application.Properties.getValue("server") as String;
        var token = Application.Properties.getValue("token") as String;
        if (server.length() > 0 && (server.substring(server.length() - 1, server.length()) as String).equals("/")) {
            server = server.substring(0, server.length() - 1) as String;
        }
        return server.length() == 0 ? null : { "server" => server, "token" => token };
    }

    // Does nothing when settings() is null.
    function fetchWorkout(callback as Method(code as Number, data as Dictionary?) as Void) as Void {
        var s = settings();
        if (s == null) {
            return;
        }
        var request = new WorkoutRequest(callback);
        Communications.makeWebRequest((s["server"] as String) + "/workout", null, {
            :method => Communications.HTTP_REQUEST_METHOD_GET,
            :headers => { "Authorization" => "Bearer " + (s["token"] as String), "Accept" => "application/json" },
            :responseType => Communications.HTTP_RESPONSE_CONTENT_TYPE_JSON
        }, request.method(:onResponse));
    }

    function postResult(s as Dictionary, id as String, result as Dictionary, request as ResultRequest) as Void {
        Communications.makeWebRequest((s["server"] as String) + "/workout/" + Result.encodeSegment(id) + "/result",
            result as Dictionary<Object, Object>, {
                :method => Communications.HTTP_REQUEST_METHOD_POST,
                :headers => { "Authorization" => "Bearer " + (s["token"] as String), "Accept" => "application/json",
                              "Content-Type" => Communications.REQUEST_CONTENT_TYPE_JSON },
                // Only the status matters, and a 2xx or 409 may have no JSON body: asking for
                // JSON would turn it into an error and resend the result forever.
                :responseType => Communications.HTTP_RESPONSE_CONTENT_TYPE_TEXT_PLAIN
            }, request.method(:onResponse));
    }
}

// makeWebRequest needs a method of an object, not of a module.
class WorkoutRequest {

    private var _callback as Method(code as Number, data as Dictionary?) as Void;

    function initialize(callback as Method(code as Number, data as Dictionary?) as Void) {
        _callback = callback;
    }

    function onResponse(code as Number, data as Dictionary or String or Null) as Void {
        _callback.invoke(code, data instanceof Dictionary ? data : null);
    }
}
