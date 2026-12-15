#!/usr/bin/env python3
"""Run the five pure Phase 4 migration/calendar/widget XCTest cases without a simulator."""
from pathlib import Path
import subprocess,tempfile
root=Path(__file__).resolve().parents[3]; dev=Path(subprocess.check_output(['xcode-select','-p'],text=True).strip())/'Platforms/MacOSX.platform/Developer';f=dev/'Library/Frameworks';l=dev/'usr/lib'
s=(root/'native-ios/Tests/LogbookTests/PhaseFourTests.swift').read_text().replace('@testable import Logbook','');s=s[:s.index('    @MainActor')]+'}\n'
with tempfile.TemporaryDirectory() as t:
 p=Path(t);(p/'Tests.swift').write_text(s);(p/'main.swift').write_text('import XCTest\nlet suite = XCTestSuite(forTestCaseClass: PhaseFourTests.self)\nsuite.run()\nguard let run = suite.testRun, run.executionCount == 5, run.totalFailureCount == 0 else { exit(1) }\n')
 cmd=['xcrun','swiftc','-module-cache-path',str(p/'Modules'),'-F',str(f),'-L',str(l),'-I',str(l),'-framework','XCTest','-lXCTestSwiftSupport','-Xlinker','-rpath','-Xlinker',str(f),'-Xlinker','-rpath','-Xlinker',str(l)]
 cmd += [str(root/'native-ios/Shared'/n) for n in ['LogbookModels.swift','SharedStateFile.swift','DayTracking.swift']]+[str(p/'Tests.swift'),str(p/'main.swift'),'-o',str(p/'tests')]
 subprocess.run(cmd,check=True);subprocess.run([str(p/'tests')],check=True)
