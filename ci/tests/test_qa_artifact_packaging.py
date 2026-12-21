import hashlib
import importlib.util
import json
from pathlib import Path
import tempfile
import unittest

spec = importlib.util.spec_from_file_location("qa_packaging", Path(__file__).resolve().parents[1] / "package-qa-artifacts.py")
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)


class ArtifactPackagingTests(unittest.TestCase):
    def package_capture_sizes(self, sizes):
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            run = root / "daily-home-20261221T000000Z"
            images = run / "screenshots"
            images.mkdir(parents=True)
            attachments = []
            originals = {}
            for index, size in enumerate(sizes):
                name = f"capture-{index}.png"
                originals[name] = bytes([index + 1]) * size
                (images / name).write_bytes(originals[name])
                attachments.append({"exportedFileName": name, "suggestedHumanReadableName": f"theme-populated-{index}"})
            (run / "summary.json").write_text(json.dumps({"testFailures": []}))
            (images / "manifest.json").write_text(json.dumps([{
                "testIdentifier": "RefinementUITests/testEveryThemeKeepsSharedDailyWidgetsAndSelectionPersists()",
                "attachments": attachments,
            }]))
            module.package(root, bundle_limit=16)
            output = root / "review-bundles"
            inventory = json.loads((output / "summary/inventory.json").read_text())
            self.assertEqual(len(inventory["retained"]), len(originals))
            for item in inventory["retained"]:
                filename = Path(item["file"]).name
                if "chunks" in item:
                    restored = b"".join((output / chunk["group"] / chunk["file"]).read_bytes() for chunk in item["chunks"])
                    self.assertEqual(hashlib.sha256(restored).hexdigest(), item["sha256"])
                    self.assertEqual(item["original_group"], "themes-populated")
                else:
                    restored = (output / item["group"] / item["file"]).read_bytes()
                self.assertEqual(restored, originals[filename])
                self.assertEqual((images / filename).read_bytes(), originals[filename], "Raw evidence must remain intact")
            for group in output.iterdir():
                if group.is_dir() and group.name != "summary":
                    self.assertLessEqual(sum(p.stat().st_size for p in group.rglob("*") if p.is_file()), 16)

    def test_category_overflow_retains_every_capture(self):
        self.package_capture_sizes([10, 10, 10])

    def test_oversized_capture_reassembles_without_loss(self):
        self.package_capture_sizes([35])

    def test_exact_limit_remains_in_original_category(self):
        self.package_capture_sizes([16])
