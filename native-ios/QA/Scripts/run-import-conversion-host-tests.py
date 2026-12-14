#!/usr/bin/env python3
"""Run the thirteen pure importer XCTest cases on macOS without starting a Simulator.

Store transaction and UI tests still require iOS XCTest. Only synthetic data is used.
"""
from pathlib import Path
import os
import subprocess
import tempfile

root = Path(__file__).resolve().parents[3]
developer = Path(subprocess.check_output(["xcode-select", "-p"], text=True).strip())
platform = developer / "Platforms/MacOSX.platform/Developer"
frameworks = platform / "Library/Frameworks"
libraries = platform / "usr/lib"
source = (root / "native-ios/Tests/LogbookTests/BackupImportTests.swift").read_text()
source = source.replace("@testable import Logbook", "")
start = source.index("    private func repository()")
end = source.index("    func testMealNameReconciliation", start)
source = source[:start] + source[end:]
source = source[:source.index("    @MainActor\n    func testSafetyBackupPrecedes")] + "}\n"
with tempfile.TemporaryDirectory(prefix="logbook-import-host-") as folder:
    temp = Path(folder)
    (temp / "HostTests.swift").write_text(source)
    (temp / "main.swift").write_text("""import XCTest
let suite = XCTestSuite(forTestCaseClass: BackupImportTests.self)
suite.run()
guard let result = suite.testRun, result.executionCount == 13, result.totalFailureCount == 0 else { exit(1) }
""")
    command = ["xcrun", "swiftc", "-module-cache-path", str(temp / "ModuleCache"),
               "-F", str(frameworks), "-L", str(libraries), "-I", str(libraries),
               "-framework", "XCTest", "-lXCTestSwiftSupport",
               "-Xlinker", "-rpath", "-Xlinker", str(frameworks),
               "-Xlinker", "-rpath", "-Xlinker", str(libraries)]
    command += [str(root / p) for p in ["native-ios/Shared/LogbookModels.swift", "native-ios/Shared/SharedStateFile.swift", "native-ios/Sources/Logbook/BackupImport.swift"]]
    command += [str(temp / "HostTests.swift"), str(temp / "main.swift"), "-o", str(temp / "tests")]
    subprocess.run(command, check=True)
    subprocess.run([str(temp / "tests")], check=True)
