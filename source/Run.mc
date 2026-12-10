import Toybox.Activity;
import Toybox.ActivityRecording;
import Toybox.Application;
import Toybox.Attention;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.Timer;
import Toybox.WatchUi;

// Global so the app can save it on exit.
var session as ActivityRecording.Session?;
// The workout being run, or the last one run.
var run as RunState?;

function endSession(save as Boolean) as Void {
    var s = $.session;
    if (s != null) {
        if (s.isRecording()) {
            s.stop();
        }
        if (save) {
            s.save();
        } else {
            s.discard();
        }
        $.session = null;
    }
}

// The activity type recorded for Workout.sportOf().
function activitySport(sport as String) as [Activity.Sport, Activity.SubSport] {
    if (sport.equals("strength")) {
        return [Activity.SPORT_TRAINING, Activity.SUB_SPORT_STRENGTH_TRAINING];
    }
    if (sport.equals("cardio")) {
        return [Activity.SPORT_TRAINING, Activity.SUB_SPORT_CARDIO_TRAINING];
    }
    return [Activity.SPORT_GENERIC, Activity.SUB_SPORT_GENERIC];
}

function vibrate(strength as Number, ms as Number) as Void {
    if (Attention has :vibrate) {
        Attention.vibrate([new Attention.VibeProfile(strength, ms)]);
    }
}

function startWorkout(workout as Dictionary) as Void {
    var name = workout["name"] as String;
    if (name.length() > 15) {
        name = name.substring(0, 15) as String;
    }
    var type = activitySport(Workout.sportOf(workout));
    var s = ActivityRecording.createSession({ :name => name, :sport => type[0], :subSport => type[1] });
    $.session = s;
    s.start();
    var r = new RunState(workout);
    $.run = r;
    r.timer.start(r.method(:tick), 1000, true);
    var view = new RunView();
    WatchUi.pushView(view, new RunDelegate(), WatchUi.SLIDE_LEFT);
}

// Call with RunView on top. Nothing is saved yet: BACK on the summary returns to the run.
function finishWorkout() as Void {
    var r = $.run as RunState;
    r.pause();
    r.finishing = true;
    WatchUi.pushView(new SummaryView(), new SummaryDelegate(), WatchUi.SLIDE_LEFT);
}

class RunState {

    var workout as Dictionary;
    var runner as Runner;
    var startedAt as Time.Moment;
    // Here and not in a view: it keeps running under the ring editor.
    var timer as Timer.Timer = new Timer.Timer();
    var ringOpen as Boolean = false;
    // The summary is up.
    var finishing as Boolean = false;
    // Saved or discarded.
    var done as Boolean = false;

    private var _startTimer as Number;
    private var _pausedAt as Number? = null;
    private var _pausedMs as Number = 0;
    private var _warned as Boolean = false;

    function initialize(w as Dictionary) {
        workout = w;
        startedAt = Time.now();
        _startTimer = System.getTimer();
        runner = new Runner(w["steps"] as Array<Dictionary>);
        runner.start(_startTimer);
    }

    function step(i as Number) as Dictionary {
        return (workout["steps"] as Array<Dictionary>)[i];
    }

    // Recorded time: pauses excluded.
    function elapsedMs() as Number {
        var at = _pausedAt;
        return (at != null ? at : System.getTimer()) - _startTimer - _pausedMs;
    }

    function tick() as Void {
        if (finishing || done) {
            return;
        }
        var now = System.getTimer();
        if (runner.tick(now)) {
            vibrate(75, 400);
            lap();
            if (Attention has :backlight) {
                try {
                    Attention.backlight(true);
                } catch (e) {
                    // Refused when the screen was lit too long (AMOLED protection).
                }
            }
            if (runner.finished() && !ringOpen) {
                finishWorkout();
                return;
            }
        }
        var left = runner.remainingMs(now);
        if (left > 3000) {
            _warned = false;
        } else if (left > 0 && !_warned) {
            _warned = true;
            vibrate(50, 150);
        }
        WatchUi.requestUpdate();
    }

    // START on the run screen.
    function finishStep() as Void {
        var i = runner.index();
        var s = step(i);
        var max = "work".equals(s["kind"] as Object?) && s["reps"] == null && s["seconds"] == null;
        runner.finishStep(System.getTimer());
        lap();
        if (max) {
            openRing(i);
        } else if (runner.finished()) {
            finishWorkout();
            return;
        }
        WatchUi.requestUpdate();
    }

    // The editor for the reps logged at step i.
    function openRing(i as Number) as Void {
        var n = runner.reps(i);
        if (n == null) {
            return;
        }
        ringOpen = true;
        var input = new RingInput(n);
        WatchUi.pushView(new RingView(i, input), new RingDelegate(i, input), WatchUi.SLIDE_UP);
    }

    function closeRing() as Void {
        ringOpen = false;
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        if (runner.finished() && !finishing) {
            finishWorkout();
        }
    }

    function pause() as Void {
        if (_pausedAt != null) {
            return;
        }
        var now = System.getTimer();
        _pausedAt = now;
        runner.pause(now);
        var s = $.session;
        if (s != null) {
            s.stop();
        }
    }

    function resume() as Void {
        var at = _pausedAt;
        if (at == null || finishing || done) {
            return;
        }
        var now = System.getTimer();
        _pausedMs += now - at;
        _pausedAt = null;
        runner.resume(now);
        var s = $.session;
        if (s != null) {
            s.start();
        }
    }

    // Saves the activity and queues the result: nothing done is lost if it can't be sent now.
    function save(rpe as Number?) as Void {
        done = true;
        timer.stop();
        $.endSession(true);
        Pending.add(workout["id"] as String, Result.build(workout["steps"] as Array<Dictionary>,
            runner.log(), startedAt, Time.now(), rpe));
        Application.Storage.deleteValue(Keys.WORKOUT);
    }

    function discard() as Void {
        done = true;
        timer.stop();
        $.endSession(false);
        // Popping inside a Confirmation's response is unreliable: leave once it has closed.
        timer.start(method(:leave), 100, false);
    }

    function leave() as Void {
        $.run = null;
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }

    // No empty lap after the last step.
    private function lap() as Void {
        var s = $.session;
        if (s != null && !runner.finished()) {
            s.addLap();
        }
    }
}
