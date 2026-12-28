"""Regression models for half-speed Amiga OCS motion."""
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TABLES = (ROOT / "src/motion-data.i").read_text()


def deltas(label):
    body = TABLES.split(label + ":")[1]
    result = []
    for line in body.splitlines():
        if line.strip().startswith("dc.b"):
            for value in re.findall(r"\$([0-9a-f]{2})", line):
                v = int(value, 16)
                if v == 0xaa:
                    return result
                result.append(v if v < 128 else v - 256)
    raise AssertionError("Missing terminator")


def pan_deltas(count):
    schedule = re.findall(r"dc.l\s+(PanCurve[A-F]),(PanCurve[A-F])", TABLES)
    repeats = [deltas("PanCurveA"), deltas("PanCurveC")]
    current = [repeats[0], deltas("PanInitialX")]
    cursors = [0, 0]
    for i in range(count):
        steps = []
        for axis in range(2):
            if cursors[axis] == len(current[axis]):
                current[axis] = repeats[axis]
                cursors[axis] = 0
            steps.append(current[axis][cursors[axis]])
            cursors[axis] += 1
        yield tuple(steps)
        if (i + 1) % 100 == 0:
            repeats = [deltas(label) for label in schedule[(i // 100) % 8]]


def clamp(value, limit):
    return min(limit, max(0, value))


class DirectorMotionTests(unittest.TestCase):
    def test_pan_retains_schedule_and_clamped_positions(self):
        before = [0, 0]
        after = [0, 0]
        peak = [0, 0]
        extrema = [set(), set()]
        for step in pan_deltas(2400):
            before = [clamp(p + d, lim) for p, d, lim in zip(before, step, (256, 320))]
            first = [d // 2 for d in step]
            second = [d - a for d, a in zip(step, first)]
            for half in (first, second):
                old = after
                after = [clamp(p + d, lim) for p, d, lim in zip(after, half, (256, 320))]
                peak = [max(v, abs(a-b)) for v, a, b in zip(peak, old, after)]
                for axis, pos in enumerate(after):
                    extrema[axis].add(pos)
            self.assertEqual(after, before)
        self.assertEqual(peak, [6, 7])
        self.assertTrue({0, 256} <= extrema[0])
        self.assertTrue({0, 320} <= extrema[1])

    def test_sprite_midpoints_preserve_history_and_full_x_precision(self):
        sequence = deltas("SpriteMotion")
        self.assertEqual(sum(sequence), 0)
        right = deltas("SpriteMotionRightStart")
        self.assertEqual(sequence[len(sequence)-len(right):], right)
        peak = 0
        odd_positions = 0
        for start, offset in ((0x40, 0), (0xcc, len(sequence)-len(right))):
            state = [start] * 14
            for i in range(3 * len(sequence)):
                top = state[0] + sequence[(i + offset) % len(sequence)]
                self.assertTrue(0 <= top <= 255)
                new = [top] + state[:-1]
                midway = [a + b for a, b in zip(state, new)]
                exact = [2*b for b in new]
                for a, mid, b in zip(state, midway, exact):
                    peak = max(peak, abs(mid-2*a), abs(b-mid))
                    odd_positions += mid & 1
                    self.assertEqual(((mid >> 1) << 1) | (mid & 1), mid)
                state = new
        self.assertEqual(peak, 6)
        self.assertGreater(odd_positions, 0)

    def test_render_uses_half_phase_and_ninth_bit(self):
        main = (ROOT / "src/main.s").read_text()
        motion = (ROOT / "src/motion.s").read_text()
        self.assertIn("eori.b  #1,MotionHalf", main)
        for channel in ("a0", "a1"):
            self.assertIn(f"andi.b  #$fe,3({channel})", motion)
            self.assertIn(f"or.b    d2,3({channel})", motion)


if __name__ == "__main__":
    unittest.main()
