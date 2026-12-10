import Toybox.Lang;
import Toybox.Test;

module WorkoutTests {
    function workout(steps as Array<Object>) as Dictionary {
        return { "format" => 1, "id" => "1", "name" => "W", "steps" => steps };
    }

    function with(w as Dictionary, key as String, value as Object?) as Dictionary {
        w[key] = value;
        return w;
    }

    function text(length as Number) as String {
        var s = "";
        for (var i = 0; i < length; i++) {
            s += "x";
        }
        return s;
    }

    function rests(count as Number) as Array<Object> {
        var steps = [] as Array<Object>;
        for (var i = 0; i < count; i++) {
            steps.add({ "kind" => "rest", "seconds" => 1 });
        }
        return steps;
    }

    function fails(data as Dictionary?, error as String) as Void {
        var result = Workout.parse(data);
        Test.assert(!(result[:ok] as Boolean));
        Test.assertEqual(result[:error] as String, error);
    }

    function passes(data as Dictionary) as Void {
        var result = Workout.parse(data);
        Test.assert(result[:ok] as Boolean);
        Test.assert((result[:workout] as Dictionary) == data);
    }

    (:test)
    function rejectsNoData(logger as Logger) as Boolean {
        fails(null, "no data");
        return true;
    }

    (:test)
    function rejectsBadFormat(logger as Logger) as Boolean {
        fails(with(workout([{ "kind" => "work", "ref" => "a", "name" => "A" }]), "format", null), "format");
        fails(with(workout([{ "kind" => "work", "ref" => "a", "name" => "A" }]), "format", 1.0), "format");
        fails(with(workout([{ "kind" => "work", "ref" => "a", "name" => "A" }]), "format", 0), "format");
        return true;
    }

    (:test)
    function asksForUpdate(logger as Logger) as Boolean {
        fails(with(workout([{ "kind" => "work", "ref" => "a", "name" => "A" }]), "format", 2), "format 2: update just-train");
        return true;
    }

    (:test)
    function rejectsBadId(logger as Logger) as Boolean {
        fails(with(workout([{ "kind" => "work", "ref" => "a", "name" => "A" }]), "id", null), "id");
        fails(with(workout([{ "kind" => "work", "ref" => "a", "name" => "A" }]), "id", ""), "id");
        fails(with(workout([{ "kind" => "work", "ref" => "a", "name" => "A" }]), "id", text(65)), "id");
        fails(with(workout([{ "kind" => "work", "ref" => "a", "name" => "A" }]), "id", 5), "id");
        return true;
    }

    (:test)
    function rejectsBadName(logger as Logger) as Boolean {
        fails(with(workout([{ "kind" => "work", "ref" => "a", "name" => "A" }]), "name", null), "name");
        fails(with(workout([{ "kind" => "work", "ref" => "a", "name" => "A" }]), "name", 5), "name");
        return true;
    }

    (:test)
    function rejectsBadSport(logger as Logger) as Boolean {
        fails(with(workout([{ "kind" => "work", "ref" => "a", "name" => "A" }]), "sport", 5), "sport");
        return true;
    }

    (:test)
    function rejectsNoSteps(logger as Logger) as Boolean {
        fails(with(workout([{ "kind" => "work", "ref" => "a", "name" => "A" }]), "steps", null), "no steps");
        fails(workout([]), "no steps");
        return true;
    }

    (:test)
    function rejectsTooManySteps(logger as Logger) as Boolean {
        fails(workout(rests(151)), "over 150 steps");
        return true;
    }

    (:test)
    function rejectsStepNotObject(logger as Logger) as Boolean {
        fails(workout([5]), "step 1: not an object");
        return true;
    }

    (:test)
    function rejectsBadKind(logger as Logger) as Boolean {
        fails(workout([{ "kind" => "pause" }]), "step 1: kind");
        fails(workout([{}]), "step 1: kind");
        return true;
    }

    (:test)
    function rejectsBadRestSeconds(logger as Logger) as Boolean {
        fails(workout([{ "kind" => "rest" }]), "step 1: seconds");
        fails(workout([{ "kind" => "rest", "seconds" => 0 }]), "step 1: seconds");
        fails(workout([{ "kind" => "rest", "seconds" => 3601 }]), "step 1: seconds");
        fails(workout([{ "kind" => "rest", "seconds" => 1.5 }]), "step 1: seconds");
        return true;
    }

    (:test)
    function rejectsBadRef(logger as Logger) as Boolean {
        fails(workout([{ "kind" => "work", "name" => "A" }]), "step 1: ref");
        fails(workout([{ "kind" => "work", "name" => "A", "ref" => "" }]), "step 1: ref");
        fails(workout([{ "kind" => "work", "name" => "A", "ref" => "12345678901234567" }]), "step 1: ref");
        return true;
    }

    (:test)
    function rejectsDuplicateRef(logger as Logger) as Boolean {
        fails(workout([{ "kind" => "work", "ref" => "a", "name" => "A" }, { "kind" => "work", "ref" => "a", "name" => "A" }]), "step 2: duplicate ref");
        return true;
    }

    (:test)
    function rejectsNoStepName(logger as Logger) as Boolean {
        fails(workout([{ "kind" => "work", "ref" => "a" }]), "step 1: name");
        return true;
    }

    (:test)
    function rejectsRepsAndSeconds(logger as Logger) as Boolean {
        fails(workout([{ "kind" => "work", "ref" => "a", "name" => "A", "reps" => 1, "seconds" => 1 }]), "step 1: reps and seconds");
        return true;
    }

    (:test)
    function rejectsBadReps(logger as Logger) as Boolean {
        fails(workout([{ "kind" => "work", "ref" => "a", "name" => "A", "reps" => 0 }]), "step 1: reps");
        fails(workout([{ "kind" => "work", "ref" => "a", "name" => "A", "reps" => 1000 }]), "step 1: reps");
        fails(workout([{ "kind" => "work", "ref" => "a", "name" => "A", "reps" => 1.0 }]), "step 1: reps");
        fails(workout([{ "kind" => "work", "ref" => "a", "name" => "A", "reps" => "12" }]), "step 1: reps");
        return true;
    }

    (:test)
    function rejectsBadWorkSeconds(logger as Logger) as Boolean {
        fails(workout([{ "kind" => "work", "ref" => "a", "name" => "A", "seconds" => 0 }]), "step 1: seconds");
        fails(workout([{ "kind" => "work", "ref" => "a", "name" => "A", "seconds" => 3601 }]), "step 1: seconds");
        fails(workout([{ "kind" => "work", "ref" => "a", "name" => "A", "seconds" => 1.0 }]), "step 1: seconds");
        return true;
    }

    (:test)
    function rejectsBadDetail(logger as Logger) as Boolean {
        fails(workout([{ "kind" => "work", "ref" => "a", "name" => "A", "detail" => 5 }]), "step 1: detail");
        return true;
    }

    (:test)
    function rejectsLongNote(logger as Logger) as Boolean {
        fails(workout([{ "kind" => "work", "ref" => "a", "name" => "A", "note" => text(81) }]), "step 1: note too long");
        return true;
    }

    (:test)
    function rejectsBadSet(logger as Logger) as Boolean {
        fails(workout([{ "kind" => "work", "ref" => "a", "name" => "A", "set" => "1" }]), "step 1: set");
        return true;
    }

    (:test)
    function acceptsLimits(logger as Logger) as Boolean {
        passes(workout(rests(150)));
        passes(with(workout([{ "kind" => "work", "ref" => "a", "name" => "A" }]), "id", text(64)));
        passes(workout([{ "kind" => "work", "ref" => "a", "name" => "A", "reps" => 999, "note" => text(80) }]));
        passes(workout([{ "kind" => "work", "ref" => "a", "name" => "A", "seconds" => 3600 }]));
        passes(workout([{ "kind" => "rest", "seconds" => 3600l, "reps" => "ignored" }]));
        return true;
    }

    (:test)
    function readsSport(logger as Logger) as Boolean {
        Test.assertEqual(Workout.sportOf({}), "strength");
        Test.assertEqual(Workout.sportOf({ "sport" => "cardio" }), "cardio");
        Test.assertEqual(Workout.sportOf({ "sport" => "yoga" }), "other");
        return true;
    }

    // docs/example-workout.json
    (:test)
    function parsesExample(logger as Logger) as Boolean {
        var example = { "format" => 1, "id" => "example-1", "name" => "Example push", "sport" => "strength", "steps" => [
            { "kind" => "work", "ref" => "0:1", "section" => "Warmup", "name" => "Jumping jacks", "seconds" => 60 },
            { "kind" => "rest", "seconds" => 30 },
            { "kind" => "work", "ref" => "1:1", "section" => "Workout", "name" => "Push-up", "detail" => "Diamond", "set" => 1, "sets" => 3, "reps" => 12, "note" => "Elbows in" },
            { "kind" => "rest", "seconds" => 90 },
            { "kind" => "work", "ref" => "1:2", "section" => "Workout", "name" => "Push-up", "detail" => "Diamond", "set" => 2, "sets" => 3, "reps" => 12 },
            { "kind" => "rest", "seconds" => 90 },
            { "kind" => "work", "ref" => "1:3", "section" => "Workout", "name" => "Push-up", "detail" => "Diamond", "set" => 3, "sets" => 3 },
            { "kind" => "rest", "seconds" => 60 },
            { "kind" => "work", "ref" => "2:1", "section" => "Workout", "name" => "Plank", "set" => 1, "sets" => 2, "seconds" => 45 },
            { "kind" => "rest", "seconds" => 60 },
            { "kind" => "work", "ref" => "2:2", "section" => "Workout", "name" => "Plank", "set" => 2, "sets" => 2, "seconds" => 45 },
            { "kind" => "work", "ref" => "3:1", "section" => "Stretches", "name" => "Chest stretch", "seconds" => 30 }
        ] };
        passes(example);
        Test.assertEqual(Workout.workSteps(example), 7);
        Test.assertEqual(Workout.estimateSeconds(example), 630);
        return true;
    }
}
