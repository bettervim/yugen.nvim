import unittest

from scripts.generate import MODES, load_palette


def luminance(color):
    def linear(channel):
        value = channel / 255
        if value <= 0.04045:
            return value / 12.92
        return ((value + 0.055) / 1.055) ** 2.4

    red, green, blue = map(linear, bytes.fromhex(color[1:]))
    return 0.2126 * red + 0.7152 * green + 0.0722 * blue


def contrast(first, second):
    low, high = sorted((luminance(first), luminance(second)))
    return (high + 0.05) / (low + 0.05)


# Preserve the original Dark editor's dim text only on its existing backgrounds.
LEGACY_DARK = {
    "text.comment": "#505050",
    "syntax.constructor": "#505050",
    "text.dim": "#696969",
    "syntax.keyword": "#696969",
}


class TestContrast(unittest.TestCase):
    def test_editor(self):
        for mode in MODES:
            roles, _ = load_palette(mode)
            for name, color in roles.items():
                if not name.startswith(("text.", "syntax.", "diagnostic.", "accent.text")):
                    continue
                for surface in ("surface.canvas", "surface.panel", "surface.inset", "surface.raised"):
                    background = roles[surface]
                    with self.subTest(mode=mode, text=name, surface=surface):
                        if (mode == "dark" and LEGACY_DARK.get(name) == color
                                and background in ("#000000", "#151515", "#303030")):
                            continue
                        self.assertGreaterEqual(contrast(color, background), 4.5)

    def test_controls(self):
        for mode in MODES:
            roles, _ = load_palette(mode)
            for text, surface in (
                ("selection.foreground", "selection.background"),
                ("cursor.foreground", "cursor.background"),
                ("cursor.background", "surface.canvas"),
                ("accent.on_fill", "accent.fill"),
            ):
                with self.subTest(mode=mode, text=text, surface=surface):
                    self.assertGreaterEqual(contrast(roles[text], roles[surface]), 4.5)

    def test_ansi(self):
        for mode in MODES:
            roles, ansi = load_palette(mode)
            # The black and white endpoints can match a terminal's background.
            for index in (1, 2, 3, 4, 5, 6, 8, 9, 10, 11, 12, 13, 14):
                with self.subTest(mode=mode, index=index):
                    self.assertGreaterEqual(contrast(ansi[index], roles["surface.canvas"]), 4.5)
            with self.subTest(mode=mode):
                self.assertEqual(len(set(ansi[1:7])), 6)
                self.assertEqual(len(set(ansi[9:15])), 6)
