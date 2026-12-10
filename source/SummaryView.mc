import Toybox.Activity;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

// The end of a workout: START asks how hard it was and saves, BACK returns to the run menu.
class SummaryView extends WatchUi.View {

    function initialize() {
        View.initialize();
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        var r = $.run;
        if (r == null) {
            return;
        }
        var info = Activity.getActivityInfo();
        var hr = info != null ? info.averageHeartRate : null;
        drawLine(dc, 14, "Done", Graphics.FONT_MEDIUM, 55);
        drawLine(dc, 33, formatDuration(r.elapsedMs()), Graphics.FONT_NUMBER_HOT, 90);
        drawLine(dc, 51, "sets " + r.runner.log().size() + "/" + Workout.workSteps(r.workout), Graphics.FONT_SMALL, 80);
        drawLine(dc, 61, "avg ♥ " + (hr != null ? hr : "--"), Graphics.FONT_SMALL, 80);
        var last = r.runner.lastWork();
        if (last != null) {
            drawLine(dc, 74, r.runner.reps(last) + " reps ✎", Graphics.FONT_MEDIUM, 70);
        }
        drawLine(dc, 87, "START = next", Graphics.FONT_XTINY, 60);
    }
}

class SummaryDelegate extends WatchUi.BehaviorDelegate {

    function initialize() {
        BehaviorDelegate.initialize();
    }

    function onKey(event as WatchUi.KeyEvent) as Boolean {
        if (event.getKey() != WatchUi.KEY_ENTER) {
            return false;
        }
        var menu = new WatchUi.Menu2({ :title => "How hard?" });
        menu.addItem(new WatchUi.MenuItem("Skip", null, :skip, null));
        // Foster's session RPE labels.
        var labels = { 1 => "Very easy", 3 => "Moderate", 5 => "Hard", 7 => "Very hard", 10 => "Maximal" };
        for (var i = 1; i <= 10; i++) {
            menu.addItem(new WatchUi.MenuItem(i.toString(), labels[i] as String?, i, null));
        }
        WatchUi.pushView(menu, new RpeDelegate(), WatchUi.SLIDE_UP);
        return true;
    }

    // Only the "reps ✎" line.
    function onTap(event as WatchUi.ClickEvent) as Boolean {
        var r = $.run as RunState;
        var last = r.runner.lastWork();
        var y = event.getCoordinates()[1] * 100 / System.getDeviceSettings().screenHeight;
        if (last != null && y >= 67 && y <= 82) {
            r.openRing(last);
        }
        return true;
    }

    function onBack() as Boolean {
        var r = $.run as RunState;
        r.finishing = false;
        // Replaces the summary, so the run stays paused under the menu.
        WatchUi.switchToView(runMenu(), new RunMenuDelegate(), WatchUi.SLIDE_DOWN);
        return true;
    }
}

class RpeDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as MenuItem) as Void {
        var r = $.run as RunState;
        var id = item.getId();
        r.save(id instanceof Number ? id : null);
        $.savedId = r.workout["id"] as String;
        // Menu, summary, run: back to the ready screen.
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}
