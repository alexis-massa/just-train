import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class JustTrainApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    // Save rather than lose a workout if the app is closed mid-run.
    function onStop(state as Dictionary?) as Void {
        $.endSession(true);
    }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        var view = new ReadyView();
        return [view, new ReadyDelegate(view)];
    }
}
