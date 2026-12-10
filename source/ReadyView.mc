import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Shown instead of the workout when the view comes back.
var readyMessage as String?;

class ReadyView extends WatchUi.View {

    private var _screen as Dictionary = {};
    private var _fetching as Boolean = false;

    function initialize() {
        View.initialize();
        fetch();
    }

    // Shows the saved copy (or "Fetching") until the server answers.
    function fetch() as Void {
        if (_fetching) {
            return;
        }
        if (Api.settings() == null) {
            _screen = { :message => "Set server and token in the app settings on your phone" };
        } else {
            var saved = Ready.copy();
            _screen = saved != null ? { :workout => saved, :offline => false } : { :message => "Fetching workout…" };
            _fetching = true;
            Api.fetchWorkout(method(:onWorkout));
        }
        WatchUi.requestUpdate();
    }

    function onWorkout(code as Number, data as Dictionary?) as Void {
        _fetching = false;
        _screen = Ready.answer(code, data);
        WatchUi.requestUpdate();
    }

    function onShow() as Void {
        var message = $.readyMessage;
        if (message != null) {
            _screen = { :message => message };
            $.readyMessage = null;
        }
    }

    // The workout on screen, null when a message is shown.
    function workout() as Dictionary? {
        return _screen[:workout] as Dictionary?;
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        var w = workout();
        if (w == null) {
            drawFitted(dc, 50, _screen[:message] as String, Graphics.FONT_SMALL, 200);
            return;
        }
        drawFitted(dc, 30, w["name"] as String, Graphics.FONT_MEDIUM, 60);
        drawFitted(dc, 47, Ready.summary(w), Graphics.FONT_SMALL, 80);
        drawFitted(dc, 64, Ready.firstExercise(w), Graphics.FONT_SMALL, 40);
        drawFitted(dc, 83, "Press START", Graphics.FONT_SMALL, 40);
        if (_screen[:offline] as Boolean) {
            dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
            drawFitted(dc, 14, "Offline · saved copy", Graphics.FONT_XTINY, 40);
        }
    }

    // Centred at percentY of the screen height, wrapped and cut to stay inside the round screen.
    private function drawFitted(dc as Dc, percentY as Number, text as String, font as Graphics.FontDefinition, height as Number) as Void {
        var width = dc.getWidth() * (percentY < 20 || percentY > 75 ? 60 : 80) / 100;
        var fitted = Graphics.fitTextToArea(text, font, width, height, true);
        if (fitted != null) {
            dc.drawText(dc.getWidth() / 2, dc.getHeight() * percentY / 100, font, fitted, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        }
    }
}

class ReadyDelegate extends WatchUi.BehaviorDelegate {

    private var _view as ReadyView;

    function initialize(view as ReadyView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onKey(event as WatchUi.KeyEvent) as Boolean {
        var w = _view.workout();
        if (event.getKey() != WatchUi.KEY_ENTER || w == null) {
            return false;
        }
        startWorkout(w);
        return true;
    }

    function onTap(event as WatchUi.ClickEvent) as Boolean {
        _view.fetch();
        return true;
    }
}
