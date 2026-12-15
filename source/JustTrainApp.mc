import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class JustTrainApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    // Save rather than lose a workout if the app is closed mid-run.
    function onStop(state as Dictionary?) as Void {
        var f = $.free;
        if (f != null && !f.done) {
            f.end(true);
        }
        var r = $.run;
        if (r == null || r.done) {
            return;
        }
        if (r.runner.log().size() > 0) {
            r.save(null);
        } else {
            // Nothing logged: no result, so the workout can still be done.
            r.endSession(true);
        }
    }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        var view = new ReadyView();
        return [view, new ReadyDelegate(view)];
    }
}
