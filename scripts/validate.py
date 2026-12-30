"""Run all palette and port checks without touching generated files."""

import sys
import unittest
from pathlib import Path

if __name__ == "__main__":
    root = Path(__file__).resolve().parents[1]
    sys.path.insert(0, str(root))
    tests = root / "tests" / "ports"
    suite = unittest.defaultTestLoader.discover(str(tests))
    if not suite.countTestCases():
        raise SystemExit("No port tests found")
    result = unittest.TextTestRunner(verbosity=2).run(suite)
    raise SystemExit(not result.wasSuccessful())
