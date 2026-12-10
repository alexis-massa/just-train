import Toybox.Lang;

// The clock and log of a running workout (steps of a parsed workout). Time is injected: now = System.getTimer() ms.
// Times are only ever subtracted, so the timer wrapping around is harmless.
class Runner {
    private var _steps as Array<Dictionary>;
    private var _log as Dictionary = {};
    private var _started as Boolean = false;
    private var _paused as Boolean = false;
    private var _index as Number = 0;
    private var _endAt as Number = 0;      // timed step, while running
    private var _remaining as Number = 0;  // timed step, while paused
    private var _lastWork as Number? = null;

    function initialize(steps as Array<Dictionary>) {
        _steps = steps;
    }

    function start(now as Number) as Void {
        _started = true;
        enter(now);
    }

    // Each step that ran out starts the next at its own end, so a late tick catches up exactly.
    function tick(now as Number) as Boolean {
        var moved = false;
        while (running() && !_paused && duration() > 0 && now - _endAt >= 0) {
            var seconds = duration() / 1000;
            if (Workout.isWork(_steps[_index])) {
                _log[ref(_index)] = { "seconds" => seconds };
            }
            _index++;
            enter(_endAt);
            moved = true;
        }
        return moved;
    }

    // True when that was a max step: its reps are still to be asked.
    function finishStep(now as Number) as Boolean {
        if (!running()) {
            return false;
        }
        var max = false;
        if (Workout.isWork(_steps[_index])) {
            if (duration() > 0) {
                _log[ref(_index)] = { "seconds" => (duration() - remainingMs(now)) / 1000 };
            } else {
                var value = reps(_index);
                if (value == null) {
                    var target = _steps[_index]["reps"] as Number or Long or Null;
                    max = target == null;
                    value = target == null ? 0 : target.toNumber();
                }
                _log[ref(_index)] = { "reps" => value };
                _lastWork = _index;
            }
        }
        _index++;
        enter(now);
        return max;
    }

    function skip(now as Number) as Void {
        if (!running()) {
            return;
        }
        if (Workout.isWork(_steps[_index])) {
            _log.remove(ref(_index));
            if (_lastWork == _index) {
                _lastWork = null;
            }
        }
        _index++;
        enter(now);
    }

    function previous(now as Number) as Void {
        if (!_started) {
            return;
        }
        if (_index > 0) {
            _index--;
        }
        enter(now);
    }

    function pause(now as Number) as Void {
        if (running() && !_paused) {
            _remaining = remainingMs(now);
            _paused = true;
        }
    }

    function resume(now as Number) as Void {
        if (_paused) {
            _endAt = now + _remaining;
            _paused = false;
        }
    }

    function index() as Number {
        return _index;
    }

    function finished() as Boolean {
        return _index >= _steps.size();
    }

    function paused() as Boolean {
        return _paused;
    }

    function remainingMs(now as Number) as Number {
        if (!running() || duration() == 0) {
            return 0;
        }
        if (_paused) {
            return _remaining;
        }
        var left = _endAt - now;
        return left > 0 ? left : 0;
    }

    function lastWork() as Number? {
        return _lastWork;
    }

    function reps(i as Number) as Number? {
        if (!Workout.isWork(_steps[i])) {
            return null;
        }
        var entry = _log[ref(i)] as Dictionary?;
        return entry == null ? null : entry["reps"] as Number?;
    }

    // Only changes a logged value: a skipped step stays skipped.
    function setReps(i as Number, n as Number) as Void {
        if (reps(i) != null) {
            _log[ref(i)] = { "reps" => n < 0 ? 0 : (n > 999 ? 999 : n) };
        }
    }

    function log() as Dictionary {
        return _log;
    }

    private function running() as Boolean {
        return _started && !finished();
    }

    // A step entered while paused (menu skip or previous) stays paused, with its full time left.
    private function enter(at as Number) as Void {
        if (finished()) {
            _paused = false;
            return;
        }
        _remaining = duration();
        _endAt = at + _remaining;
    }

    // Of the current step, in ms; 0 for reps and max steps.
    private function duration() as Number {
        var seconds = _steps[_index]["seconds"] as Number or Long or Null;
        return seconds == null ? 0 : seconds.toNumber() * 1000;
    }

    private function ref(i as Number) as String {
        return _steps[i]["ref"] as String;
    }
}
