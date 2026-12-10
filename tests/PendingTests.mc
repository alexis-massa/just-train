import Toybox.Application;
import Toybox.Lang;
import Toybox.System;
import Toybox.Test;

(:test)
function decidesByStatus(logger as Logger) as Boolean {
    var codes = [200, 201, 204, 409, 404, 401, 500, -104, -400];
    var expected = [:done, :done, :done, :done, :dropped, :keep, :keep, :keep, :keep];
    for (var i = 0; i < codes.size(); i++) {
        Test.assert(Pending.outcome(codes[i]) == expected[i]);
    }
    return true;
}

(:test)
function queuesOldestFirst(logger as Logger) as Boolean {
    Application.Storage.deleteValue(Keys.PENDING);
    Application.Storage.deleteValue(Keys.DROPPED);
    Pending.add("a", { "format" => 1 });
    Pending.add("b", { "format" => 1 });

    Test.assert(!Pending.sent(-104));
    Test.assertEqual(2, Pending.queue().size());
    Test.assert(Pending.sent(409));
    Test.assert(!Pending.holds("a"));
    Test.assert(Application.Storage.getValue(Keys.DROPPED) == null);
    Test.assert(Pending.sent(404));
    Test.assertEqual(0, Pending.queue().size());
    Test.assert(Application.Storage.getValue(Keys.DROPPED) != null);
    Application.Storage.deleteValue(Keys.DROPPED);
    return true;
}

(:test)
function midRunResultHasOnlyLoggedSteps(logger as Logger) as Boolean {
    Application.Storage.deleteValue(Keys.PENDING);
    var r = new RunState({ "id" => "9", "name" => "Push", "steps" => [
        { "kind" => "work", "ref" => "a", "name" => "Push-up", "reps" => 8 },
        { "kind" => "work", "ref" => "b", "name" => "Push-up", "reps" => 8 }
    ] });
    r.runner.finishStep(System.getTimer());
    r.save(null);

    var entry = Pending.entry(Pending.queue()[0]);
    Test.assertEqual("9", entry["id"] as String);
    var result = entry["result"] as Dictionary;
    Test.assert(!result.hasKey("rpe"));
    var steps = result["steps"] as Array<Dictionary>;
    Test.assertEqual(1, steps.size());
    Test.assertEqual("a", steps[0]["ref"] as String);
    Application.Storage.deleteValue(Keys.PENDING);
    return true;
}

// More than one stored value could hold (8 KB).
(:test)
function keepsEveryBigResult(logger as Logger) as Boolean {
    Application.Storage.deleteValue(Keys.PENDING);
    var steps = [] as Array<Dictionary>;
    for (var i = 0; i < 100; i++) {
        steps.add({ "ref" => "ref-" + i, "reps" => 10 });
    }
    for (var i = 0; i < 6; i++) {
        Pending.add("w" + i, { "format" => 1, "steps" => steps });
    }
    Test.assertEqual(6, Pending.queue().size());
    Test.assert(Pending.holds("w0"));
    while (Pending.sent(200)) {
    }
    Test.assertEqual(0, Pending.queue().size());
    return true;
}
