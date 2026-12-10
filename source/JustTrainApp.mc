import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class JustTrainApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        return [new ReadyView()];
    }
}
