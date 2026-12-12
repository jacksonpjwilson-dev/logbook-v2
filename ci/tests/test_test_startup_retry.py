import importlib.util
from pathlib import Path
import unittest

spec = importlib.util.spec_from_file_location("startup_retry", Path(__file__).resolve().parents[1] / "test-startup-retry.py")
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)
MISSING = "xcodebuild: error: Unable to find a device matching the provided destination specifier:\nNo available devices matched."


class StartupRetryTests(unittest.TestCase):
    def test_destination_failure_before_execution_can_fallback(self):
        self.assertTrue(module.destination_unavailable_before_tests(70, MISSING))

    def test_started_cases_are_never_replayed(self):
        self.assertFalse(module.destination_unavailable_before_tests(70, "Test Suite 'LogbookTests' started\n" + MISSING))

    def test_assertion_or_build_failure_is_never_replayed(self):
        self.assertFalse(module.destination_unavailable_before_tests(65, MISSING))

    def test_unrelated_infrastructure_error_is_not_retried(self):
        self.assertFalse(module.destination_unavailable_before_tests(70, "xcodebuild: error: network unavailable"))

    def test_success_is_never_replayed(self):
        self.assertFalse(module.destination_unavailable_before_tests(0, MISSING))
