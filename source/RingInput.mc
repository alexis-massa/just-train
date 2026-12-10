import Toybox.Lang;
import Toybox.Math;

// The number being typed in the ring-of-digits editor.
class RingInput {
    private var _value as Number;
    private var _typed as Boolean = false;

    function initialize(value as Number) {
        _value = value;
    }

    // The first digit replaces the value shown, the next ones append, up to 999.
    function press(digit as Number) as Void {
        if (!_typed) {
            _value = digit;
        } else if (_value < 100) {
            _value = _value * 10 + digit;
        }
        _typed = true;
    }

    function backspace() as Void {
        _value /= 10;
        _typed = true;
    }

    function value() as Number {
        return _value;
    }
}

// Slots sit at the clock hours: 0-9 digits, 10 backspace, 11 empty.
module Ring {

    // 0-9 a digit, 10 backspace, 11 confirm (centre), null nothing.
    function hit(x as Number, y as Number, cx as Number, cy as Number, r as Number) as Number? {
        var dx = (x - cx).toFloat();
        var dy = (y - cy).toFloat();
        var distance = Math.sqrt(dx * dx + dy * dy);
        if (distance < 0.35 * r) {
            return 11;
        }
        if (distance < 0.55 * r || distance > r) {
            return null;
        }
        var angle = Math.atan2(dx, -dy);
        if (angle < 0) {
            angle += 2 * Math.PI;
        }
        var slot = (angle / (Math.PI / 6) + 0.5).toNumber() % 12;
        return slot == 11 ? null : slot;
    }

    function slotCenter(slot as Number, cx as Number, cy as Number, r as Number) as [Number, Number] {
        var angle = slot * Math.PI / 6;
        return [
            Math.round(cx + 0.78 * r * Math.sin(angle)).toNumber(),
            Math.round(cy - 0.78 * r * Math.cos(angle)).toNumber()
        ];
    }
}
