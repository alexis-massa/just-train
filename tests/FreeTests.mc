import Toybox.Lang;
import Toybox.Test;

module FreeTests {

    (:test)
    function waitsForStart(logger as Logger) as Boolean {
        var f = new FreeSession();
        Test.assert(!f.started());
        Test.assert(f.paused());
        f.end(false);
        Test.assert(f.done);
        return true;
    }

    (:test)
    function startRecordingAndPauses(logger as Logger) as Boolean {
        var f = new FreeSession();
        f.togglePause();
        Test.assert(f.started());
        Test.assert(!f.paused());
        f.togglePause();
        Test.assert(f.paused());
        f.togglePause();
        Test.assert(!f.paused());
        f.end(false);
        Test.assert(f.done);
        return true;
    }

    (:test)
    function ignoresStartOnceDone(logger as Logger) as Boolean {
        var f = new FreeSession();
        f.togglePause();
        f.togglePause();
        f.end(false);
        f.togglePause();
        Test.assert(f.paused());
        return true;
    }
}
