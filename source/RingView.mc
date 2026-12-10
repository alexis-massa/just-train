import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

// Ring-of-digits editor for the reps of step `index`.
class RingView extends WatchUi.View {

    private var _index as Number;
    private var _input as RingInput;

    function initialize(index as Number, input as RingInput) {
        View.initialize();
        _index = index;
        _input = input;
    }

    function onUpdate(dc as Dc) as Void {
        var cx = dc.getWidth() / 2;
        var cy = dc.getHeight() / 2;
        var r = cx;
        var center = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        for (var slot = 0; slot <= 10; slot++) {
            var p = Ring.slotCenter(slot, cx, cy, r);
            // "<": the fonts may lack the backspace glyph.
            dc.drawText(p[0], p[1], Graphics.FONT_MEDIUM, slot < 10 ? slot.toString() : "<", center);
        }
        dc.setColor(Graphics.COLOR_DK_GREEN, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx, cy, r * 35 / 100);
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, cy - r * 7 / 100, Graphics.FONT_NUMBER_HOT, _input.value().toString(), center);
        dc.drawText(cx, cy + r * 26 / 100, Graphics.FONT_TINY, "✓", center);

        var run = $.run;
        if (run == null) {
            return;
        }
        var step = run.step(_index);
        var set = setText(step);
        var suffix = set != null ? " · " + set : "";
        var width = dc.getWidth() * 55 / 100;
        var name = cut(dc, step["name"] as String, Graphics.FONT_XTINY, width - dc.getTextWidthInPixels(suffix, Graphics.FONT_XTINY));
        dc.drawText(cx, dc.getHeight() * 22 / 100, Graphics.FONT_XTINY, name + suffix, center);
        var runner = run.runner;
        if (!runner.paused() && !runner.finished() && "rest".equals(run.step(runner.index())["kind"] as Object?)) {
            dc.drawText(cx, dc.getHeight() * 29 / 100, Graphics.FONT_XTINY,
                "Rest " + formatDuration(runner.remainingMs(System.getTimer()) + 999), center);
        }
    }
}

class RingDelegate extends WatchUi.BehaviorDelegate {

    private var _index as Number;
    private var _input as RingInput;

    function initialize(index as Number, input as RingInput) {
        BehaviorDelegate.initialize();
        _index = index;
        _input = input;
    }

    function onTap(event as WatchUi.ClickEvent) as Boolean {
        var settings = System.getDeviceSettings();
        var cx = settings.screenWidth / 2;
        var at = event.getCoordinates();
        var hit = Ring.hit(at[0], at[1], cx, settings.screenHeight / 2, cx);
        if (hit == 11) {
            confirm();
        } else if (hit != null) {
            if (hit == 10) {
                _input.backspace();
            } else {
                _input.press(hit);
            }
            WatchUi.requestUpdate();
        }
        return true;
    }

    // START confirms too (gloves, wet screen).
    function onKey(event as WatchUi.KeyEvent) as Boolean {
        if (event.getKey() != WatchUi.KEY_ENTER) {
            return false;
        }
        confirm();
        return true;
    }

    // BACK keeps the logged value.
    function onBack() as Boolean {
        ($.run as RunState).closeRing();
        return true;
    }

    private function confirm() as Void {
        var run = $.run as RunState;
        run.runner.setReps(_index, _input.value());
        run.closeRing();
    }
}
