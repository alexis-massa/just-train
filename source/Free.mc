import Toybox.Activity;
import Toybox.ActivityRecording;
import Toybox.Lang;
import Toybox.Timer;
import Toybox.WatchUi;

// The free session being recorded: no workout, nothing sent to the server.
var free as FreeSession?;

function startFree() as Void {
    var f = new FreeSession();
    $.free = f;
    WatchUi.pushView(new FreeView(), new FreeDelegate(), WatchUi.SLIDE_UP);
    f.timer.start(f.method(:tick), 1000, true);
}

class FreeSession {

    var session as ActivityRecording.Session;
    var timer as Timer.Timer = new Timer.Timer();
    // Saved or discarded.
    var done as Boolean = false;

    function initialize() {
        session = ActivityRecording.createSession({ :name => "Free session",
            :sport => Activity.SPORT_TRAINING, :subSport => Activity.SUB_SPORT_STRENGTH_TRAINING });
        session.start();
    }

    function tick() as Void {
        WatchUi.requestUpdate();
    }

    // A saved or discarded session can't be asked anymore, and the screen may redraw before it leaves.
    function paused() as Boolean {
        return done || !session.isRecording();
    }

    // START.
    function togglePause() as Void {
        if (done) {
            return;
        }
        if (session.isRecording()) {
            session.stop();
        } else {
            session.start();
        }
        vibrate(50, 150);
        WatchUi.requestUpdate();
    }

    // Saves or discards the Garmin recording, then leaves once the menu or question has closed.
    function finish(save as Boolean) as Void {
        end(save);
        // Popping inside a Confirmation's response is unreliable: leave once it has closed.
        timer.start(method(:leave), 100, false);
    }

    function end(save as Boolean) as Void {
        done = true;
        timer.stop();
        if (session.isRecording()) {
            session.stop();
        }
        if (save) {
            session.save();
        } else {
            session.discard();
        }
    }

    function leave() as Void {
        $.free = null;
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }
}
