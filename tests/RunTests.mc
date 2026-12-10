import Toybox.Activity;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Test;

(:test)
function mapsSportToActivity(logger as Logger) as Boolean {
    Test.assert(activitySport("strength")[0] == Activity.SPORT_TRAINING);
    Test.assert(activitySport("strength")[1] == Activity.SUB_SPORT_STRENGTH_TRAINING);
    Test.assert(activitySport("cardio")[1] == Activity.SUB_SPORT_CARDIO_TRAINING);
    Test.assert(activitySport("other")[0] == Activity.SPORT_GENERIC);
    return true;
}

(:test)
function writesSetOfSets(logger as Logger) as Boolean {
    Test.assertEqual("set 2/3", setText({ "set" => 2, "sets" => 3 }) as String);
    Test.assert(setText({ "set" => 2 }) == null);
    return true;
}

(:test)
function cutsLongText(logger as Logger) as Boolean {
    var options = { :width => 10, :height => 10 };
    var dc = (new Graphics.BufferedBitmap(options)).getDc();
    var font = Graphics.FONT_SMALL;
    var width = dc.getTextWidthInPixels("Push-up…", font);
    Test.assertEqual("Push-up", cut(dc, "Push-up", font, width));
    Test.assertEqual("Push-up…", cut(dc, "Push-up diamond with a pause", font, width));
    Test.assertEqual("…", cut(dc, "Push-up", font, 0));
    return true;
}
