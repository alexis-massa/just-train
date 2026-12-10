import Toybox.Lang;
import Toybox.System;

// The run screens issue fills this.
function startWorkout(workout as Dictionary) as Void {
    System.println("start " + (workout["id"] as String));
}
