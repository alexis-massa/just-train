import Toybox.Application;
import Toybox.Lang;

// What the ready screen shows: { :message => String } or { :workout => Dictionary, :offline => Boolean }.
module Ready {

    // The saved copy, if it is still valid.
    function copy() as Dictionary? {
        var data = Application.Storage.getValue(Keys.WORKOUT) as Dictionary?;
        return Workout.problem(data) == null ? data : null;
    }

    // The screen for a server answer; keeps the saved copy up to date.
    function answer(code as Number, data as Dictionary?) as Dictionary {
        if (code == 200) {
            var problem = Workout.problem(data);
            if (problem != null) {
                return { :message => problem };
            }
            try {
                Application.Storage.setValue(Keys.WORKOUT, data as Dictionary<Application.Storage.KeyType, Application.Storage.ValueType>);
            } catch (e) {
                // Too big to save: no copy is better than an outdated one.
                Application.Storage.deleteValue(Keys.WORKOUT);
            }
            return { :workout => data, :offline => false };
        }
        if (code == 204) {
            Application.Storage.deleteValue(Keys.WORKOUT);
            return { :message => "No workout. Send one from your app." };
        }
        if (code == 401) {
            return { :message => "Token refused: check the settings" };
        }
        var saved = copy();
        if (saved != null) {
            return { :workout => saved, :offline => true };
        }
        return { :message => "Can't reach the server (code " + code + ")" };
    }

    // Distinct name + detail among the work steps.
    function exercises(w as Dictionary) as Number {
        var steps = Workout.steps(w);
        var seen = {} as Dictionary<String, Boolean>;
        for (var i = 0; i < steps.size(); i++) {
            if (Workout.isWork(steps[i])) {
                seen[(steps[i]["name"] as String) + "\n" + (steps[i]["detail"] as String?)] = true;
            }
        }
        return seen.size();
    }

    function summary(w as Dictionary) as String {
        var minutes = (Workout.estimateSeconds(w) + 59) / 60;
        return exercises(w) + " exercises · " + Workout.workSteps(w) + " sets · ~" + minutes + " min";
    }

    // Empty when the workout is only rests.
    function firstExercise(w as Dictionary) as String {
        var steps = Workout.steps(w);
        for (var i = 0; i < steps.size(); i++) {
            if (Workout.isWork(steps[i])) {
                return steps[i]["name"] as String;
            }
        }
        return "";
    }
}
