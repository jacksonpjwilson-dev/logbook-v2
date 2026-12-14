#!/usr/bin/env python3
"""Run pure statistics/chart/widget-journal cases without a simulator or user data."""
from pathlib import Path
import subprocess
import tempfile
root = Path(__file__).resolve().parents[3]
developer = Path(subprocess.check_output(["xcode-select", "-p"], text=True).strip())
platform = developer / "Platforms/MacOSX.platform/Developer"
frameworks, libraries = platform / "Library/Frameworks", platform / "usr/lib"
source = (root / "native-ios/Tests/LogbookTests/UsabilityTests.swift").read_text().replace("@testable import Logbook", "")
source = source[:source.index("    @MainActor")] + "}\n"
with tempfile.TemporaryDirectory(prefix="logbook-usability-host-") as folder:
    temp = Path(folder)
    (temp / "HostTests.swift").write_text(source)
    (temp / "main.swift").write_text("""import XCTest
let suite = XCTestSuite(forTestCaseClass: UsabilityTests.self)
suite.run()
guard let result = suite.testRun, result.executionCount == 10, result.totalFailureCount == 0 else { exit(1) }
""")
    command = ["xcrun", "swiftc", "-module-cache-path", str(temp / "ModuleCache"), "-F", str(frameworks), "-L", str(libraries), "-I", str(libraries), "-framework", "XCTest", "-lXCTestSwiftSupport", "-Xlinker", "-rpath", "-Xlinker", str(frameworks), "-Xlinker", "-rpath", "-Xlinker", str(libraries)]
    command += [str(root / ("native-ios/Shared/" + name)) for name in ["LogbookModels.swift", "SharedStateFile.swift", "WidgetPresentation.swift", "WidgetWaterInbox.swift"]]
    command += [str(temp / "HostTests.swift"), str(temp / "main.swift"), "-o", str(temp / "tests")]
    subprocess.run(command, check=True)
    subprocess.run([str(temp / "tests")], check=True)
