import Toybox.Lang;
import Toybox.Test;
import Toybox.Time;

module ResultTests {
    (:test)
    function buildsInWorkoutOrder(logger as Logger) as Boolean {
        var steps = [
            { "kind" => "work", "ref" => "a" },
            { "kind" => "rest", "seconds" => 1 },
            { "kind" => "work", "ref" => "b" },
            { "kind" => "work", "ref" => "c" }
        ];
        var log = { "c" => { "seconds" => 30 }, "a" => { "reps" => 12 } };
        var result = Result.build(steps, log, new Time.Moment(0), new Time.Moment(90061), null);
        Test.assertEqual(result["format"] as Number, 1);
        Test.assertEqual(result["started_at"] as String, "1970-01-01T00:00:00Z");
        Test.assertEqual(result["ended_at"] as String, "1970-01-02T01:01:01Z");
        Test.assert(!result.hasKey("rpe"));
        var done = result["steps"] as Array<Dictionary>;
        Test.assertEqual(done.size(), 2);
        Test.assertEqual(done[0]["ref"] as String, "a");
        Test.assertEqual(done[0]["reps"] as Number, 12);
        Test.assertEqual(done[1]["ref"] as String, "c");
        Test.assertEqual(done[1]["seconds"] as Number, 30);
        Test.assertEqual(Result.build(steps, {}, new Time.Moment(0), new Time.Moment(0), 7)["rpe"] as Number, 7);
        return true;
    }

    (:test)
    function encodesSegment(logger as Logger) as Boolean {
        Test.assertEqual(Result.encodeSegment("a b/é"), "a%20b%2F%C3%A9");
        Test.assertEqual(Result.encodeSegment("AZaz09-._~"), "AZaz09-._~");
        return true;
    }
}
