// QA artifact renderer: supplied reference panels beside actual Simulator captures.
// Never used as an application asset or as a substitute for a real app capture.
import AppKit
import Foundation

struct Reference {
    let id: String
    let sheet: String
    let position: String
    let crop: CGRect // top-left image pixel coordinates, including reference phone
}
let refs: [Reference] = [
    .init(id:"ironworks",sheet:"01_Performance_Original.png",position:"row 1, column 1",crop:.init(x:65,y:2,width:257,height:466)),
    .init(id:"blueprint",sheet:"01_Performance_Original.png",position:"row 1, column 3",crop:.init(x:652,y:2,width:257,height:466)),
    .init(id:"olympian",sheet:"01_Performance_Original.png",position:"row 2, column 2",crop:.init(x:362,y:512,width:257,height:466)),
    .init(id:"pulse",sheet:"01_Performance_Original.png",position:"row 2, column 3",crop:.init(x:652,y:512,width:257,height:466)),
    .init(id:"titan",sheet:"01_Performance_Original.png",position:"row 2, column 4",crop:.init(x:946,y:512,width:257,height:466)),
    .init(id:"sandstorm",sheet:"02_Studio_Sandstorm.png",position:"row 2, column 2",crop:.init(x:448,y:663,width:337,height:600)),
    .init(id:"dune",sheet:"03_Sculpted_Collection.png",position:"row 1, column 1",crop:.init(x:39,y:9,width:296,height:548)),
    .init(id:"ember-clay",sheet:"03_Sculpted_Collection.png",position:"row 1, column 2",crop:.init(x:363,y:9,width:296,height:548)),
    .init(id:"olive-stone",sheet:"03_Sculpted_Collection.png",position:"row 1, column 3",crop:.init(x:688,y:9,width:296,height:548)),
    .init(id:"cocoa",sheet:"03_Sculpted_Collection.png",position:"row 1, column 4",crop:.init(x:1011,y:9,width:296,height:548)),
    .init(id:"glacial-drift",sheet:"03_Sculpted_Collection.png",position:"row 2, column 1",crop:.init(x:39,y:610,width:296,height:529)),
    .init(id:"indigo-veil",sheet:"03_Sculpted_Collection.png",position:"row 2, column 2",crop:.init(x:363,y:610,width:296,height:529)),
    .init(id:"copper-coast",sheet:"03_Sculpted_Collection.png",position:"row 2, column 3",crop:.init(x:688,y:610,width:296,height:529)),
    .init(id:"basalt",sheet:"03_Sculpted_Collection.png",position:"row 2, column 4",crop:.init(x:1011,y:610,width:296,height:529))
]
guard CommandLine.arguments.count == 4 else { fatalError("compare.swift labelled-captures reference-directory output-directory") }
let captures=URL(fileURLWithPath:CommandLine.arguments[1]), sources=URL(fileURLWithPath:CommandLine.arguments[2]), output=URL(fileURLWithPath:CommandLine.arguments[3])
try FileManager.default.createDirectory(at:output,withIntermediateDirectories:true)
for ref in refs {
    guard let source=NSImage(contentsOf:sources.appendingPathComponent(ref.sheet)),
          let actual=NSImage(contentsOf:captures.appendingPathComponent("Full-update-theme-Daily-\(ref.id).png")) else { fatalError("Missing actual screenshot/reference for \(ref.id)") }
    if let rep=source.representations.first { source.size=NSSize(width:rep.pixelsWide,height:rep.pixelsHigh) }
    let canvas=NSImage(size:NSSize(width:980,height:1030));canvas.lockFocus()
    NSColor(calibratedWhite:0.95,alpha:1).setFill();NSBezierPath(rect:NSRect(x:0,y:0,width:980,height:1030)).fill()
    let heading:[NSAttributedString.Key:Any]=[.font:NSFont.systemFont(ofSize:22,weight:.semibold),.foregroundColor:NSColor.black]
    let caption:[NSAttributedString.Key:Any]=[.font:NSFont.systemFont(ofSize:14),.foregroundColor:NSColor.darkGray]
    (ref.id as NSString).draw(at:NSPoint(x:24,y:993),withAttributes:heading)
    ("Reference · \(ref.position)" as NSString).draw(at:NSPoint(x:24,y:962),withAttributes:caption)
    ("Actual Simulator capture" as NSString).draw(at:NSPoint(x:516,y:962),withAttributes:caption)
    let crop=NSRect(x:ref.crop.minX,y:source.size.height-ref.crop.maxY,width:ref.crop.width,height:ref.crop.height)
    let h:CGFloat=890,w=h*crop.width/crop.height
    source.draw(in:NSRect(x:24+(450-w)/2,y:60,width:w,height:h),from:crop,operation:.sourceOver,fraction:1)
    let aw=h*actual.size.width/actual.size.height
    actual.draw(in:NSRect(x:516+(440-aw)/2,y:60,width:aw,height:h))
    ("Appearance comparison; approved native layout, real fixture values and semantic colours retained." as NSString).draw(at:NSPoint(x:24,y:24),withAttributes:caption)
    canvas.unlockFocus()
    let bitmap=NSBitmapImageRep(data:canvas.tiffRepresentation!)!
    try bitmap.representation(using:.jpeg,properties:[.compressionFactor:0.94])!.write(to:output.appendingPathComponent(ref.id+".jpg"))
}
