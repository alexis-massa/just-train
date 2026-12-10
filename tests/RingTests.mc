import Toybox.Lang;
import Toybox.Test;

module RingTests {
    (:test)
    function hitsEachSlot(logger as Logger) as Boolean {
        for (var slot = 0; slot < 12; slot++) {
            var c = Ring.slotCenter(slot, 195, 195, 195);
            var hit = Ring.hit(c[0], c[1], 195, 195, 195);
            Test.assert(slot == 11 ? hit == null : hit == slot);
        }
        Test.assertEqual(Ring.hit(195, 195, 195, 195, 195) as Number, 11);
        Test.assert(Ring.hit(195, 195 - 88, 195, 195, 195) == null); // 0.45 r
        Test.assert(Ring.hit(0, 0, 195, 195, 195) == null);
        return true;
    }

    (:test)
    function typesAndErases(logger as Logger) as Boolean {
        var input = new RingInput(12);
        Test.assertEqual(input.value(), 12);
        input.press(8);
        Test.assertEqual(input.value(), 8);
        input.press(5);
        Test.assertEqual(input.value(), 85);
        input.press(0);
        input.press(1);
        Test.assertEqual(input.value(), 850);
        input.backspace();
        input.backspace();
        Test.assertEqual(input.value(), 8);
        input.backspace();
        Test.assertEqual(input.value(), 0);
        return true;
    }
}
