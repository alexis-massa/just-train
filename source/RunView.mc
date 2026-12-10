import Toybox.Activity;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

class RunView extends WatchUi.View {

    function initialize() {
        View.initialize();
    }

    // Back on top: the menu or the discard question was closed.
    function onShow() as Void {
        var r = $.run;
        if (r != null) {
            r.resume();
        }
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        var r = $.run;
        if (r == null || r.runner.finished()) {
            return;
        }
        var step = r.step(r.runner.index());
        var left = r.runner.remainingMs(System.getTimer());
        // Rounded up, so 0:00 is never shown while time is left.
        var countdown = formatDuration(left + 999);
        if ("rest".equals(step["kind"] as Object?)) {
            drawRest(dc, r, countdown);
            return;
        }

        var section = step["section"] as String?;
        var set = setText(step);
        var top = section != null && set != null ? section + " · " + set : (section != null ? section : set);
        if (top != null) {
            line(dc, 10, top, Graphics.FONT_XTINY, 55);
        }
        line(dc, 20, step["name"] as String, Graphics.FONT_MEDIUM, 75);
        var detail = step["detail"] as String?;
        if (detail != null) {
            line(dc, 29, detail, Graphics.FONT_TINY, 80);
        }
        var note = step["note"] as String?;
        if (note != null) {
            var fitted = Graphics.fitTextToArea(note, Graphics.FONT_XTINY, dc.getWidth() * 80 / 100, dc.getHeight() * 15 / 100, true);
            if (fitted != null) {
                line(dc, 39, fitted, Graphics.FONT_XTINY, 100);
            }
        }
        var reps = step["reps"] as Number or Long or Null;
        if (step["seconds"] != null) {
            line(dc, 59, countdown, Graphics.FONT_NUMBER_HOT, 90);
            line(dc, 75, "START = let go", Graphics.FONT_XTINY, 70);
        } else if (reps != null) {
            line(dc, 59, reps.toString(), Graphics.FONT_NUMBER_HOT, 90);
            line(dc, 75, "reps", Graphics.FONT_XTINY, 70);
        } else {
            // Number fonts have no letters.
            line(dc, 59, "MAX", Graphics.FONT_LARGE, 90);
        }
        var info = Activity.getActivityInfo();
        var hr = info != null ? info.currentHeartRate : null;
        line(dc, 87, "♥ " + (hr != null ? hr : "--") + " · " + formatDuration(r.elapsedMs()), Graphics.FONT_TINY, 62);
    }

    private function drawRest(dc as Dc, r as RunState, countdown as String) as Void {
        line(dc, 15, "REST", Graphics.FONT_MEDIUM, 60);
        line(dc, 40, countdown, Graphics.FONT_NUMBER_HOT, 90);
        var steps = r.workout["steps"] as Array<Dictionary>;
        for (var i = r.runner.index() + 1; i < steps.size(); i++) {
            if ("work".equals(steps[i]["kind"] as Object?)) {
                var set = setText(steps[i]);
                line(dc, 62, "Next: " + (steps[i]["name"] as String) + (set != null ? " · " + set : ""), Graphics.FONT_XTINY, 85);
                break;
            }
        }
        var last = r.runner.lastWork();
        if (last != null) {
            line(dc, 79, r.runner.reps(last) + " reps ✎", Graphics.FONT_MEDIUM, 65);
        }
    }

    // One line centred at percentY of the height, cut to percentWidth of the width.
    private function line(dc as Dc, percentY as Number, text as String, font as Graphics.FontDefinition, percentWidth as Number) as Void {
        dc.drawText(dc.getWidth() / 2, dc.getHeight() * percentY / 100, font,
            cut(dc, text, font, dc.getWidth() * percentWidth / 100),
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }
}

class RunDelegate extends WatchUi.BehaviorDelegate {

    function initialize() {
        BehaviorDelegate.initialize();
    }

    function onKey(event as WatchUi.KeyEvent) as Boolean {
        var r = $.run;
        if (event.getKey() != WatchUi.KEY_ENTER || r == null || r.runner.finished()) {
            return false;
        }
        r.finishStep();
        return true;
    }

    // Only the "reps ✎" line of a rest: sweaty hands.
    function onTap(event as WatchUi.ClickEvent) as Boolean {
        var r = $.run;
        if (r == null || r.runner.finished()) {
            return true;
        }
        var last = r.runner.lastWork();
        if (last != null && "rest".equals(r.step(r.runner.index())["kind"] as Object?)
                && event.getCoordinates()[1] >= System.getDeviceSettings().screenHeight * 2 / 3) {
            r.openRing(last);
        }
        return true;
    }

    // Always true: BACK never leaves a running workout.
    function onBack() as Boolean {
        var r = $.run;
        if (r != null) {
            r.pause();
            var menu = new WatchUi.Menu2({ :title => "Workout" });
            menu.addItem(new WatchUi.MenuItem("Resume", null, :resume, null));
            menu.addItem(new WatchUi.MenuItem("Skip step", null, :skip, null));
            menu.addItem(new WatchUi.MenuItem("Previous step", null, :previous, null));
            menu.addItem(new WatchUi.MenuItem("Finish now", null, :finish, null));
            menu.addItem(new WatchUi.MenuItem("Discard", null, :discard, null));
            WatchUi.pushView(menu, new RunMenuDelegate(), WatchUi.SLIDE_UP);
        }
        return true;
    }
}

// RunView.onShow resumes whenever the menu closes, BACK included.
class RunMenuDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as MenuItem) as Void {
        var r = $.run as RunState;
        var id = item.getId();
        if (id == :discard) {
            WatchUi.switchToView(new WatchUi.Confirmation("Discard workout?"), new DiscardDelegate(), WatchUi.SLIDE_UP);
            return;
        }
        if (id == :skip) {
            r.runner.skip(System.getTimer());
        } else if (id == :previous) {
            r.runner.previous(System.getTimer());
        }
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        if (id == :finish || r.runner.finished()) {
            finishWorkout();
        }
    }
}

class DiscardDelegate extends WatchUi.ConfirmationDelegate {

    function initialize() {
        ConfirmationDelegate.initialize();
    }

    function onResponse(response as WatchUi.Confirm) as Boolean {
        if (response == WatchUi.CONFIRM_YES) {
            ($.run as RunState).discard();
        }
        return true;
    }
}
