import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Id of the workout just saved, for the view to send when it comes back.
var savedId as String?;

class ReadyView extends WatchUi.View {

    private var _screen as Dictionary = {};
    private var _syncing as Boolean = false;
    private var _again as Boolean = false;
    private var _saved as String? = null;
    private var _notice as String? = null;

    function initialize() {
        View.initialize();
        fetch();
    }

    // Sends what is waiting, then fetches. Shows the saved copy (or "Fetching") until the server answers.
    function fetch() as Void {
        if (_syncing) {
            return;
        }
        if (Api.settings() == null) {
            _screen = { :message => "Set server and token in the app settings on your phone" };
        } else {
            var saved = Ready.copy();
            _screen = saved != null ? { :workout => saved, :offline => false } : { :message => "Fetching workout…" };
            _syncing = true;
            Pending.flush(method(:onFlushed));
        }
        WatchUi.requestUpdate();
    }

    function onFlushed() as Void {
        var saved = _saved;
        if (saved != null) {
            _notice = Pending.holds(saved) ? "Saved · will send later" : "Saved · sent";
            _saved = null;
        }
        if (Application.Storage.getValue(Keys.DROPPED) != null) {
            Application.Storage.deleteValue(Keys.DROPPED);
            _notice = "A result was dropped: the workout was deleted";
        }
        Api.fetchWorkout(method(:onWorkout));
        WatchUi.requestUpdate();
    }

    function onWorkout(code as Number, data as Dictionary?) as Void {
        _syncing = false;
        if (_again) {
            // Asked before the run: it may bring back the workout just done.
            _again = false;
            fetch();
        } else {
            _screen = Ready.answer(code, data);
        }
        WatchUi.requestUpdate();
    }

    function onShow() as Void {
        var id = $.savedId;
        if (id == null) {
            return;
        }
        $.savedId = null;
        _saved = id;
        _notice = "Saved · sending…";
        // A fetch from before the run may still be out: sync again after it.
        _again = _syncing;
        fetch();
    }

    // A tap: the notice has been read.
    function refresh() as Void {
        _notice = null;
        fetch();
    }

    // The workout on screen, null when a message is shown.
    function workout() as Dictionary? {
        return _screen[:workout] as Dictionary?;
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        var w = workout();
        var offline = w != null && _screen[:offline] as Boolean;
        var top = _notice != null ? _notice : (offline ? "Offline · saved copy" : null);
        var waiting = Pending.queue().size();
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        if (top != null) {
            drawFitted(dc, 14, top, Graphics.FONT_XTINY, 60);
        }
        if (waiting > 0) {
            drawFitted(dc, 89, waiting + (waiting == 1 ? " result" : " results") + " waiting to send", Graphics.FONT_XTINY, 30);
        }
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        if (w == null) {
            drawFitted(dc, 47, _screen[:message] as String, Graphics.FONT_SMALL, 150);
            dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
            drawFitted(dc, 76, "START: free session", Graphics.FONT_XTINY, 30);
            return;
        }
        drawFitted(dc, 30, w["name"] as String, Graphics.FONT_MEDIUM, 60);
        drawFitted(dc, 47, Ready.summary(w), Graphics.FONT_SMALL, 80);
        drawFitted(dc, 64, Ready.firstExercise(w), Graphics.FONT_SMALL, 40);
        drawFitted(dc, 78, "Press START", Graphics.FONT_SMALL, 40);
        if (waiting == 0) {
            dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
            drawFitted(dc, 89, "Swipe up: free session", Graphics.FONT_XTINY, 30);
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

    // START: the workout on screen, or a free session when there is none.
    function onKey(event as WatchUi.KeyEvent) as Boolean {
        if (event.getKey() != WatchUi.KEY_ENTER) {
            return false;
        }
        var w = _view.workout();
        if (w != null) {
            startWorkout(w);
        } else {
            startFree();
        }
        return true;
    }

    // Swipe up: a free session, even with a workout on screen.
    function onNextPage() as Boolean {
        startFree();
        return true;
    }

    function onTap(event as WatchUi.ClickEvent) as Boolean {
        _view.refresh();
        return true;
    }
}
