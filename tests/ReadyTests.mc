import Toybox.Application;
import Toybox.Lang;
import Toybox.Test;

(:test)
function readyKeepsAndForgetsTheCopy(logger as Logger) as Boolean {
    Application.Storage.deleteValue(Keys.WORKOUT);
    Test.assertEqual("Can't reach the server (code -104)", Ready.answer(-104, null)[:message] as String);

    var w = { "format" => 1, "id" => "1", "name" => "Push", "steps" => [
        { "kind" => "work", "ref" => "a", "name" => "Push-up", "reps" => 8 },
        { "kind" => "rest", "seconds" => 61 },
        { "kind" => "work", "ref" => "b", "name" => "Push-up", "reps" => 8 },
        { "kind" => "work", "ref" => "c", "name" => "Push-up", "detail" => "Diamond" }
    ] };
    Test.assert(!(Ready.answer(200, w)[:offline] as Boolean));
    Test.assert(Ready.answer(-104, null)[:offline] as Boolean);
    Test.assertEqual("2 exercises · 3 sets · ~4 min", Ready.summary(w));
    Test.assertEqual("Push-up", Ready.firstExercise(w));

    // A refused token or a bad answer keeps the copy; 204 forgets it.
    Test.assert((Ready.answer(401, null)[:message] as String?) != null);
    Test.assertEqual("Invalid workout: no data", Ready.answer(200, null)[:message] as String);
    Test.assert(Ready.copy() != null);
    Test.assert((Ready.answer(204, null)[:message] as String?) != null);
    Test.assert(Ready.copy() == null);
    return true;
}
