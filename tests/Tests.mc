import Toybox.Lang;
import Toybox.Test;

(:test)
function formatsDuration(logger as Logger) as Boolean {
    Test.assert(formatDuration(0).equals("0:00"));
    Test.assert(formatDuration(65000).equals("1:05"));
    Test.assert(formatDuration(3723000).equals("1:02:03"));
    return true;
}
