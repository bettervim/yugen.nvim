import json
import tempfile
import tomllib
import unittest
from pathlib import Path

from scripts.generate import MODES, ROOT, generate, load_palette


class TestGenerator(unittest.TestCase):
    def test_generated_files(self):
        outputs = generate()
        self.assertEqual(outputs, generate(), "generation must be deterministic")
        expected = set()
        for mode in ("dark", "light"):
            expected.update({
                f"lua/yugen/palettes/{mode}.lua",
                f"ports/rex-rune/yugen-{mode}.toml",
                f"ports/ghostty/Yugen {mode.title()}",
                f"ports/omarchy/yugen-{mode}/colors.toml",
            })
        self.assertEqual(set(outputs), expected)
        for name, content in outputs.items():
            with self.subTest(file=name):
                path = ROOT / name
                self.assertTrue(path.is_file(), f"missing {name}")
                self.assertEqual(path.read_bytes(), content.encode(), "run scripts/generate.py")

    def test_reject_invalid_palettes(self):
        source = ROOT / "palette"
        with tempfile.TemporaryDirectory() as directory:
            folder = Path(directory)
            (folder / "schema.json").write_bytes((source / "schema.json").read_bytes())
            path = folder / "light.json"
            original = (source / "light.json").read_text()
            def unknown_ansi(data):
                data["ansi"][9] = "absent"

            for case, change in {
                "unknown role": lambda p: p["roles"].update(typo="ink"),
                "missing role": lambda p: p["roles"].pop("text.primary"),
                "missing reference": lambda p: p["roles"].update({"text.primary": "absent"}),
                "bad color": lambda p: p["colors"].update(ink="#xyz"),
                "short ANSI": lambda p: p["ansi"].pop(),
                "long ANSI": lambda p: p["ansi"].append("ink"),
                "unknown ANSI": unknown_ansi,
                "wrong mode": lambda p: p.update(mode="dark"),
            }.items():
                with self.subTest(case=case):
                    data = json.loads(original)
                    change(data)
                    path.write_text(json.dumps(data))
                    with self.assertRaises(ValueError):
                        load_palette("light", folder)
            path.write_text('{"mode": "dark",' + original[1:])
            with self.assertRaisesRegex(ValueError, "duplicate key"):
                load_palette("light", folder)


class TestPorts(unittest.TestCase):
    def test_terminal_colors(self):
        for mode in MODES:
            with self.subTest(mode=mode):
                roles, ansi = load_palette(mode)
                title = f"Yugen {mode.title()}"
                rune = tomllib.loads((ROOT / f"ports/rex-rune/yugen-{mode}.toml").read_text())
                self.assertEqual(rune["name"], title)
                self.assertEqual(rune["appearance"], mode)
                self.assertEqual(rune["ground"], roles["surface.canvas"])
                self.assertEqual(rune["ink"], roles["text.primary"])
                self.assertEqual(rune["accent"], roles["accent.text"])
                self.assertEqual(rune["danger"], roles["diagnostic.error"])
                self.assertEqual(rune["warning"], roles["diagnostic.warning"])
                self.assertEqual(rune["live"], roles["diagnostic.success"])
                self.assertEqual(rune["terminal"], {
                    "background": rune["ground"],
                    "foreground": rune["ink"],
                    "cursor": roles["cursor.background"],
                    "cursor_text": roles["cursor.foreground"],
                    "selection_background": roles["selection.background"],
                    "selection_foreground": roles["selection.foreground"],
                    "ansi": ansi,
                })

                lines = (ROOT / "ports/ghostty" / title).read_text().splitlines()
                options = [line for line in lines if line and not line.startswith("#")]
                self.assertCountEqual(options, [
                    f"background = {rune['ground']}",
                    f"foreground = {rune['ink']}",
                    f"cursor-color = {roles['cursor.background']}",
                    f"cursor-text = {roles['cursor.foreground']}",
                    f"selection-background = {roles['selection.background']}",
                    f"selection-foreground = {roles['selection.foreground']}",
                    *(f"palette = {i}={color}" for i, color in enumerate(ansi)),
                ])

    def test_omarchy_template(self):
        # Template keys in order from Omarchy's default/themed/ghostty.conf.tpl.
        keys = (
            "background red green yellow blue magenta cyan foreground muted "
            "bright_red bright_green bright_yellow bright_blue bright_magenta "
            "bright_cyan bright_foreground"
        ).split()
        for mode in MODES:
            with self.subTest(mode=mode):
                roles, ansi = load_palette(mode)
                path = ROOT / f"ports/omarchy/yugen-{mode}/colors.toml"
                theme = tomllib.loads(path.read_text())
                self.assertEqual(theme["mode"], mode)
                self.assertEqual(theme["accent"], roles["accent.text"])
                self.assertEqual(theme["selection"], roles["selection.background"])
                self.assertEqual(theme["selection_foreground"], roles["selection.foreground"])
                self.assertEqual(theme["red"], roles["diagnostic.error"])
                self.assertEqual(theme["green"], roles["diagnostic.success"])
                self.assertEqual(theme["yellow"], roles["diagnostic.warning"])
                expected = ansi.copy()
                expected[0] = roles["surface.canvas"]
                expected[7] = roles["text.primary"]
                expected[15] = roles["text.strong"]
                self.assertEqual([theme[key] for key in keys], expected)
