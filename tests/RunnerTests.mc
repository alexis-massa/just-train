import Toybox.Lang;
import Toybox.Test;

module RunnerTests {
    function rest(seconds as Number) as Dictionary {
        return { "kind" => "rest", "seconds" => seconds };
    }

    function timed(ref as String, seconds as Number) as Dictionary {
        return { "kind" => "work", "ref" => ref, "name" => "A", "seconds" => seconds };
    }

    function reps(ref as String, target as Number?) as Dictionary {
        var step = { "kind" => "work", "ref" => ref, "name" => "A" } as Dictionary;
        if (target != null) {
            step["reps"] = target;
        }
        return step;
    }

    function started(steps as Array<Dictionary>) as Runner {
        var runner = new Runner(steps);
        runner.start(1000);
        return runner;
    }

    function logged(runner as Runner, ref as String, key as String) as Number? {
        var entry = runner.log()[ref] as Dictionary?;
        return entry == null ? null : entry[key] as Number?;
    }

    (:test)
    function lateTickCatchesUp(logger as Logger) as Boolean {
        var runner = started([timed("a", 10), rest(30), timed("b", 45)]);
        Test.assert(!runner.tick(10999));
        Test.assert(runner.tick(1000 + 10000 + 30000 + 2000));
        Test.assertEqual(runner.index(), 2);
        Test.assertEqual(runner.remainingMs(43000), 43000);
        Test.assertEqual(logged(runner, "a", "seconds") as Number, 10);
        Test.assert(runner.tick(100000));
        Test.assert(runner.finished());
        Test.assertEqual(runner.index(), 3);
        Test.assertEqual(runner.remainingMs(100000), 0);
        Test.assertEqual(logged(runner, "b", "seconds") as Number, 45);
        return true;
    }

    (:test)
    function stoppingEarlyLogsTimeHeld(logger as Logger) as Boolean {
        var runner = started([timed("a", 45), rest(30), reps("b", 5)]);
        runner.finishStep(31500); // 14.5 s left count as 15
        Test.assertEqual(logged(runner, "a", "seconds") as Number, 30);
        runner.finishStep(32000); // skips the rest of the rest
        Test.assertEqual(runner.index(), 2);
        Test.assert(runner.lastWork() == null);
        return true;
    }

    (:test)
    function prefillsReps(logger as Logger) as Boolean {
        var runner = started([reps("a", 12), reps("b", null)]);
        Test.assertEqual(runner.remainingMs(2000), 0);
        Test.assert(!runner.tick(999999));
        Test.assert(!runner.finishStep(2000));
        Test.assertEqual(runner.reps(0) as Number, 12);
        Test.assertEqual(runner.lastWork() as Number, 0);
        runner.setReps(0, 10);
        runner.setReps(1, 10); // not done yet: ignored
        Test.assert(runner.reps(1) == null);
        Test.assert(runner.finishStep(3000)); // max: ask the reps
        Test.assertEqual(runner.reps(1) as Number, 0);
        Test.assertEqual(runner.lastWork() as Number, 1);
        runner.setReps(1, 1000);
        Test.assertEqual(runner.reps(1) as Number, 999);
        runner.setReps(1, -1);
        Test.assertEqual(runner.reps(1) as Number, 0);
        runner.previous(4000);
        runner.previous(4000);
        runner.finishStep(5000);
        Test.assertEqual(runner.reps(0) as Number, 10);
        return true;
    }

    (:test)
    function skipRemovesLog(logger as Logger) as Boolean {
        var runner = started([reps("a", 12), rest(30)]);
        runner.finishStep(2000);
        runner.previous(3000);
        runner.skip(4000);
        Test.assertEqual(runner.index(), 1);
        Test.assert(!runner.log().hasKey("a"));
        Test.assert(runner.lastWork() == null);
        return true;
    }

    (:test)
    function pauseKeepsRemainingTime(logger as Logger) as Boolean {
        var runner = started([rest(30), rest(20)]);
        runner.pause(11000);
        Test.assert(runner.paused());
        Test.assert(!runner.tick(500000));
        Test.assertEqual(runner.remainingMs(500000), 20000);
        runner.resume(500000);
        Test.assert(!runner.paused());
        Test.assertEqual(runner.remainingMs(505000), 15000);
        runner.pause(505000);
        runner.skip(600000);
        Test.assert(runner.paused());
        Test.assertEqual(runner.remainingMs(700000), 20000);
        return true;
    }

    (:test)
    function previousRestartsTimedStep(logger as Logger) as Boolean {
        var runner = started([timed("a", 45), rest(30)]);
        runner.tick(46000);
        runner.previous(50000);
        Test.assertEqual(runner.index(), 0);
        Test.assertEqual(runner.remainingMs(50000), 45000);
        runner.finishStep(60000);
        Test.assertEqual(logged(runner, "a", "seconds") as Number, 10);
        return true;
    }

    (:test)
    function survivesTimerWrap(logger as Logger) as Boolean {
        var runner = new Runner([rest(30), rest(30)]);
        runner.start(2147480000);
        Test.assert(!runner.tick(2147481000));
        Test.assert(runner.tick(2147480000 + 31000));
        Test.assertEqual(runner.index(), 1);
        return true;
    }
}
