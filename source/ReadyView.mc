import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Placeholder until the fetch-and-ready screen (see the issues).
class ReadyView extends WatchUi.View {

    function initialize() {
        View.initialize();
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        var cx = dc.getWidth() / 2;
        var cy = dc.getHeight() / 2;
        dc.drawText(cx, cy, Graphics.FONT_MEDIUM, "just-train", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }
}
