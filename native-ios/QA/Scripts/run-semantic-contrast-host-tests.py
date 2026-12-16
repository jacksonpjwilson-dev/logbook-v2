#!/usr/bin/env python3
"""Exercise actual palette and semantic accent XCTest on macOS, without a simulator."""
from pathlib import Path
import subprocess,tempfile
root=Path(__file__).resolve().parents[3]
dev=Path(subprocess.check_output(['xcode-select','-p'],text=True).strip())/'Platforms/MacOSX.platform/Developer';f=dev/'Library/Frameworks';l=dev/'usr/lib'
with tempfile.TemporaryDirectory() as folder:
 p=Path(folder)
 design=(root/'native-ios/Sources/Logbook/LogbookDesignSystem.swift').read_text().split('struct LogbookPanel:')[0].replace('import UIKit','')
 (p/'Area.swift').write_text(design)
 (p/'Tests.swift').write_text((root/'native-ios/Tests/LogbookTests/PaletteContrastTests.swift').read_text().replace('@testable import Logbook',''))
 (p/'main.swift').write_text('import XCTest\nlet suite = XCTestSuite(forTestCaseClass: PaletteContrastTests.self)\nsuite.run()\nguard let run=suite.testRun, run.executionCount==2, run.totalFailureCount==0 else {exit(1)}\n')
 cmd=['xcrun','swiftc','-module-cache-path',str(p/'Modules'),'-F',str(f),'-L',str(l),'-I',str(l),'-framework','XCTest','-lXCTestSwiftSupport','-Xlinker','-rpath','-Xlinker',str(f),'-Xlinker','-rpath','-Xlinker',str(l),str(root/'native-ios/Shared/LogbookModels.swift'),str(p/'Area.swift'),str(p/'Tests.swift'),str(p/'main.swift'),'-o',str(p/'tests')]
 subprocess.run(cmd,check=True);subprocess.run([str(p/'tests')],check=True)
