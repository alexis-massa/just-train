import Toybox.Activity;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

class FreeView extends WatchUi.View {

    function initialize() {
        View.initialize();
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        var f = $.free;
        if (f == null) {
            return;
        }
        var info = Activity.getActivityInfo();
        var clock = System.getClockTime();
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        drawLine(dc, 13, f.started() && f.paused() ? "PAUSED" : clock.hour + ":" + clock.min.format("%02d"), Graphics.FONT_TINY, 50);
        drawLine(dc, 25, f.started() ? "Free session" : "Press START", Graphics.FONT_XTINY, 60);
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        var time = info != null && info.timerTime != null ? info.timerTime as Number : 0;
        drawLine(dc, 43, formatDuration(time), Graphics.FONT_NUMBER_HOT, 90);
        drawLine(dc, 63, "♥ " + orDashes(info != null ? info.currentHeartRate : null), Graphics.FONT_MEDIUM, 80);
        drawLine(dc, 76, "avg " + orDashes(info != null ? info.averageHeartRate : null)
            + " · max " + orDashes(info != null ? info.maxHeartRate : null), Graphics.FONT_TINY, 80);
        drawLine(dc, 88, orDashes(info != null ? info.calories : null) + " kcal", Graphics.FONT_TINY, 55);
    }

    private function orDashes(value as Number?) as String {
        return value != null ? value.toString() : "--";
    }
}

class FreeDelegate extends WatchUi.BehaviorDelegate {

    function initialize() {
        BehaviorDelegate.initialize();
    }

    function onKey(event as WatchUi.KeyEvent) as Boolean {
        var f = $.free;
        if (event.getKey() != WatchUi.KEY_ENTER || f == null) {
            return false;
        }
        f.togglePause();
        return true;
    }

    // Before START, BACK leaves; after, it never leaves a session being recorded.
    function onBack() as Boolean {
        var f = $.free;
        if (f != null && !f.started()) {
            f.end(false);
            $.free = null;
            return false;
        }
        var menu = new WatchUi.Menu2({ :title => "Free session" });
        menu.addItem(new WatchUi.MenuItem("Resume", null, :resume, null));
        menu.addItem(new WatchUi.MenuItem("Save", null, :save, null));
        menu.addItem(new WatchUi.MenuItem("Discard", null, :discard, null));
        WatchUi.pushView(menu, new FreeMenuDelegate(), WatchUi.SLIDE_UP);
        return true;
    }
}

class FreeMenuDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as MenuItem) as Void {
        var f = $.free as FreeSession;
        var id = item.getId();
        if (id == :discard) {
            WatchUi.switchToView(new WatchUi.Confirmation("Discard session?"), new DiscardFreeDelegate(), WatchUi.SLIDE_UP);
            return;
        }
        if (id == :save) {
            vibrate(75, 400);
            f.finish(true);
        }
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }
}

class DiscardFreeDelegate extends WatchUi.ConfirmationDelegate {

    function initialize() {
        ConfirmationDelegate.initialize();
    }

    function onResponse(response as WatchUi.Confirm) as Boolean {
        if (response == WatchUi.CONFIRM_YES) {
            ($.free as FreeSession).finish(false);
        }
        return true;
    }
}
