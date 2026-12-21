// Original Logbook material artwork. No concept-sheet pixels, UI, labels or numbers.
// Native 1440×3200; deterministic geometry and fine material texture, never upscaled.
import Foundation
import AppKit
import CoreGraphics

let width = 1440, height = 3200
let W = CGFloat(width), H = CGFloat(height)
let space = CGColorSpace(name: CGColorSpace.sRGB)!
func colour(_ hex: String, _ alpha: CGFloat = 1) -> CGColor {
    let value = UInt32(hex.replacingOccurrences(of: "#", with: ""), radix: 16)!
    return CGColor(colorSpace: space, components: [CGFloat((value >> 16)&255)/255, CGFloat((value >> 8)&255)/255, CGFloat(value&255)/255, alpha])!
}
func shade(_ hex: String, _ amount: CGFloat) -> CGColor {
    let c = colour(hex).components!
    return CGColor(colorSpace: space, components: [min(1,max(0,c[0]+amount)),min(1,max(0,c[1]+amount)),min(1,max(0,c[2]+amount)),1])!
}
struct Random {
    var value: UInt64
    mutating func next() -> CGFloat { value = value &* 6364136223846793005 &+ 1442695040888963407; return CGFloat(value >> 32)/CGFloat(UInt32.max) }
}
func path(_ points: [(CGFloat,CGFloat)]) -> CGPath {
    let p=CGMutablePath(); p.move(to: CGPoint(x:points[0].0,y:points[0].1));for q in points.dropFirst(){p.addLine(to:CGPoint(x:q.0,y:q.1))};p.closeSubpath();return p
}
func rounded(_ rect: CGRect, _ radius: CGFloat) -> CGPath { CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil) }
func line(_ ctx: CGContext, _ a: CGPoint, _ b: CGPoint, _ colour: CGColor, _ thickness: CGFloat) {
    ctx.setStrokeColor(colour);ctx.setLineWidth(thickness);ctx.move(to:a);ctx.addLine(to:b);ctx.strokePath()
}
func material(_ ctx: CGContext, _ shape: CGPath, _ hex: String, _ depth: CGFloat = 22, _ glint: CGFloat = 0.2) {
    ctx.saveGState();ctx.setShadow(offset:CGSize(width:0,height:depth*0.55),blur:depth,color:colour("#000000",0.30));ctx.addPath(shape);ctx.setFillColor(colour(hex));ctx.fillPath();ctx.restoreGState()
    ctx.saveGState();ctx.addPath(shape);ctx.clip()
    let gradient=CGGradient(colorsSpace:space,colors:[shade(hex,0.055),colour(hex),shade(hex,-0.05)] as CFArray,locations:[0,0.48,1])!
    ctx.drawLinearGradient(gradient,start:CGPoint(x:0,y:0),end:CGPoint(x:W,y:H*0.75),options:[.drawsBeforeStartLocation,.drawsAfterEndLocation]);ctx.restoreGState()
    ctx.addPath(shape);ctx.setStrokeColor(colour("#FFFFFF",glint));ctx.setLineWidth(1.8);ctx.strokePath()
}
func ribbon(_ y: CGFloat, _ bend: CGFloat, _ end: CGFloat) -> CGPath {
    let p=CGMutablePath();p.move(to:CGPoint(x:-120,y:y));p.addCurve(to:CGPoint(x:W+120,y:end),control1:CGPoint(x:W*0.32,y:y+bend),control2:CGPoint(x:W*0.65,y:end-bend));p.addLine(to:CGPoint(x:W+120,y:H+200));p.addLine(to:CGPoint(x:-120,y:H+200));p.closeSubpath();return p
}
func grain(_ ctx: CGContext, seed: UInt64, strength: CGFloat) {
    let count=width*height*4;var bytes=[UInt8](repeating:0,count:count);var rng=Random(value:seed)
    for y in 0..<height { for x in 0..<width {
        let i=(y*width+x)*4;let n=UInt8(rng.next()*255);bytes[i]=n;bytes[i+1]=n;bytes[i+2]=n;bytes[i+3]=255
    }}
    let data=Data(bytes) as CFData;let provider=CGDataProvider(data:data)!
    let image=CGImage(width:width,height:height,bitsPerComponent:8,bitsPerPixel:32,bytesPerRow:width*4,space:space,bitmapInfo:CGBitmapInfo(rawValue:CGImageAlphaInfo.premultipliedLast.rawValue),provider:provider,decode:nil,shouldInterpolate:false,intent:.defaultIntent)!
    ctx.saveGState();ctx.setBlendMode(.softLight);ctx.setAlpha(strength);ctx.draw(image,in:CGRect(x:0,y:0,width:W,height:H));ctx.restoreGState()
}
func relief(_ ctx: CGContext, kind: String, at centre: CGPoint, hex: String, scale: CGFloat = 1) {
    ctx.saveGState();ctx.translateBy(x:centre.x,y:centre.y);ctx.scaleBy(x:scale,y:scale)
    if kind == "plate" {
        material(ctx,CGPath(ellipseIn:CGRect(x:-82,y:-82,width:164,height:164),transform:nil),hex,13,0.42)
        ctx.setStrokeColor(shade(hex,-0.16));ctx.setLineWidth(5);ctx.strokeEllipse(in:CGRect(x:-64,y:-64,width:128,height:128));ctx.setStrokeColor(shade(hex,0.17));ctx.setLineWidth(2);ctx.strokeEllipse(in:CGRect(x:-62,y:-62,width:124,height:124))
        for angle in stride(from:CGFloat(0),to:CGFloat.pi*2,by:CGFloat.pi*2/3) {
            line(ctx,CGPoint(x:cos(angle)*31,y:sin(angle)*31),CGPoint(x:cos(angle)*59,y:sin(angle)*59),shade(hex,-0.15),8)
        }
        ctx.setFillColor(shade(hex,-0.18));ctx.fillEllipse(in:CGRect(x:-17,y:-17,width:34,height:34));ctx.setStrokeColor(shade(hex,0.22));ctx.setLineWidth(2);ctx.strokeEllipse(in:CGRect(x:-19,y:-19,width:38,height:38))
    } else if kind == "bell" {
        ctx.setStrokeColor(shade(hex,-0.16));ctx.setLineWidth(18);ctx.addPath(rounded(CGRect(x:-45,y:-86,width:90,height:88),25));ctx.strokePath()
        ctx.setStrokeColor(shade(hex,0.15));ctx.setLineWidth(10);ctx.addPath(rounded(CGRect(x:-44,y:-88,width:88,height:88),25));ctx.strokePath()
        material(ctx,CGPath(ellipseIn:CGRect(x:-65,y:-35,width:130,height:134),transform:nil),hex,18,0.4)
    } else {
        let p=CGMutablePath();p.addPath(rounded(CGRect(x:-95,y:-8,width:190,height:16),7))
        for sign:CGFloat in [-1,1] {p.addPath(rounded(CGRect(x:sign*77-9,y:-52,width:18,height:104),5));p.addPath(rounded(CGRect(x:sign*102-7,y:-39,width:14,height:78),4));p.addPath(rounded(CGRect(x:sign*120-5,y:-25,width:10,height:50),3))}
        material(ctx,p,hex,9,0.40)
    }
    ctx.restoreGState()
}
func sculpted(_ ctx: CGContext, id: String) {
    switch id {
    case "dune":
        ctx.setFillColor(colour("#EDD3AE"));ctx.fill(CGRect(x:0,y:0,width:W,height:H))
        material(ctx,ribbon(H*0.025,-120,H*0.14),"#D5AC7A",24)
        material(ctx,ribbon(H*0.13,-210,H*0.055),"#F0D9B5",24)
        material(ctx,ribbon(H*0.27,-400,H*0.15),"#BA8956",30)
        material(ctx,ribbon(H*0.41,-420,H*0.59),"#E2BF91",32)
        material(ctx,ribbon(H*0.80,-210,H*0.92),"#F0D7B5",26)
        relief(ctx,kind:"bar",at:CGPoint(x:1240,y:250),hex:"#BA8E5D",scale:0.85)
    case "ember-clay":
        ctx.setFillColor(colour("#CD8665"));ctx.fill(CGRect(x:0,y:0,width:W,height:H))
        material(ctx,path([(-50,60),(W*0.43,-100),(W*0.77,H*0.23),(-50,H*0.09)]),"#D59A7B",26)
        material(ctx,path([(-50,H*0.07),(W*0.80,H*0.20),(W+50,H*0.52),(-50,H*0.66)]),"#A95136",32)
        material(ctx,path([(W+50,H*0.15),(W+50,H+100),(-50,H+100),(-50,H*0.48)]),"#DCA686",26)
        material(ctx,path([(-50,H*0.74),(W+50,H*0.87),(W+50,H+100),(-50,H+100)]),"#B86D4F",25)
        relief(ctx,kind:"plate",at:CGPoint(x:1230,y:250),hex:"#C18B68",scale:0.95)
    case "olive-stone":
        ctx.setFillColor(colour("#777C5F"));ctx.fill(CGRect(x:0,y:0,width:W,height:H))
        material(ctx,ribbon(-120,430,H*0.27),"#B8B69B",28)
        material(ctx,ribbon(H*0.10,-100,H*0.34),"#E1DEC6",30)
        material(ctx,ribbon(H*0.52,-440,H*0.15),"#687153",34)
        material(ctx,ribbon(H*0.76,360,H*0.94),"#C2C3AA",32)
        relief(ctx,kind:"bell",at:CGPoint(x:1240,y:260),hex:"#A5AA88",scale:0.88)
    case "cocoa":
        ctx.setFillColor(colour("#5C3D30"));ctx.fill(CGRect(x:0,y:0,width:W,height:H))
        material(ctx,ribbon(-100,90,H*0.08),"#6F4938",28)
        material(ctx,ribbon(H*0.20,-270,H*0.30),"#4C3028",34)
        material(ctx,ribbon(H*0.46,370,H*0.38),"#A98467",30)
        material(ctx,ribbon(H*0.76,-310,H*0.94),"#6E4938",34)
        relief(ctx,kind:"bar",at:CGPoint(x:1240,y:245),hex:"#C5A584",scale:0.82)
    case "glacial-drift":
        ctx.setFillColor(colour("#D0DDE0"));ctx.fill(CGRect(x:0,y:0,width:W,height:H))
        material(ctx,ribbon(H*0.035,80,H*0.22),"#EDF0E9",27)
        material(ctx,ribbon(H*0.13,-200,H*0.34),"#91ADBC",30)
        material(ctx,ribbon(H*0.37,380,H*0.54),"#D4E0DF",30)
        material(ctx,ribbon(H*0.76,-370,H*0.50),"#678B9E",34)
        material(ctx,ribbon(H*0.90,-240,H*0.99),"#C9D8DC",28)
        relief(ctx,kind:"plate",at:CGPoint(x:1240,y:250),hex:"#A8BDC6",scale:0.93)
    case "indigo-veil":
        ctx.setFillColor(colour("#797895"));ctx.fill(CGRect(x:0,y:0,width:W,height:H))
        material(ctx,ribbon(-150,310,H*0.20),"#827D9D",26)
        material(ctx,ribbon(H*0.06,-110,H*0.41),"#77738F",32)
        material(ctx,ribbon(H*0.28,-330,H*0.53),"#414967",34)
        material(ctx,ribbon(H*0.61,-130,H*0.39),"#9996AE",32)
        material(ctx,ribbon(H*0.89,-270,H*0.98),"#CAC5D4",28)
        relief(ctx,kind:"bar",at:CGPoint(x:1235,y:240),hex:"#C0BCD1",scale:0.82)
    case "copper-coast":
        ctx.setFillColor(colour("#82958F"));ctx.fill(CGRect(x:0,y:0,width:W,height:H))
        material(ctx,ribbon(-200,210,H*0.34),"#C38460",30)
        material(ctx,ribbon(H*0.22,-300,H*0.62),"#9D5838",34)
        material(ctx,ribbon(H*0.57,-160,H*0.14),"#CBBEA3",32)
        material(ctx,ribbon(H*0.85,-250,H*0.45),"#5D7B79",33)
        material(ctx,ribbon(H*0.96,-390,H*0.88),"#DAB18C",26)
        relief(ctx,kind:"bell",at:CGPoint(x:1240,y:265),hex:"#C3AD89",scale:0.87)
    case "basalt":
        ctx.setFillColor(colour("#6C6C67"));ctx.fill(CGRect(x:0,y:0,width:W,height:H))
        material(ctx,ribbon(-90,180,H*0.21),"#686B66",28)
        material(ctx,ribbon(H*0.10,-160,H*0.35),"#4D4F4F",34)
        material(ctx,ribbon(H*0.37,-230,H*0.67),"#303438",34)
        material(ctx,ribbon(H*0.74,-240,H*0.48),"#A4A197",32)
        material(ctx,ribbon(H*0.92,-140,H*0.99),"#595C5B",30)
        relief(ctx,kind:"plate",at:CGPoint(x:1230,y:250),hex:"#737773",scale:0.94)
    default: // Sandstorm: cream limestone sweep over terracotta, not a Dune recolour.
        ctx.setFillColor(colour("#B66B48"));ctx.fill(CGRect(x:0,y:0,width:W,height:H))
        material(ctx,ribbon(-100,120,H*0.30),"#D69F77",30)
        material(ctx,ribbon(-230,460,H*0.42),"#EAD9BD",34)
        material(ctx,ribbon(H*0.47,-180,H*0.65),"#C58960",30)
        material(ctx,ribbon(H*0.82,-350,H*0.57),"#E8D8BC",30)
        relief(ctx,kind:"plate",at:CGPoint(x:1235,y:245),hex:"#C58C65",scale:0.94)
    }
}
func performance(_ ctx: CGContext, id: String) {
    let base = id == "blueprint" ? "#08263E" : id == "olympian" ? "#E9E8E0" : "#222529"
    ctx.setFillColor(colour(base));ctx.fill(CGRect(x:0,y:0,width:W,height:H))
    var rng=Random(value:7349)
    switch id {
    case "ironworks":
        for _ in 0..<1800 {
            let x=rng.next()*W,y=rng.next()*H,l=8+rng.next()*110
            line(ctx,CGPoint(x:x,y:y),CGPoint(x:x+l,y:y-l*0.12),colour(rng.next()>0.5 ? "#6D7377":"#08090A",0.09+rng.next()*0.16),0.4+rng.next()*1.4)
        }
        material(ctx,path([(W-590,-60),(W+50,-60),(W+50,530)]),"#151719",14,0.1)
        line(ctx,CGPoint(x:W-380,y:460),CGPoint(x:W+50,y:12),colour("#7F2628"),24)
        line(ctx,CGPoint(x:W-398,y:440),CGPoint(x:W+50,y:-28),colour("#C2534B"),4)
        line(ctx,CGPoint(x:W-350,y:490),CGPoint(x:W+70,y:40),colour("#4C4E4E"),5)
        for y:CGFloat in [180,1160,2360,3090] {
            ctx.setShadow(offset:CGSize(width:1,height:2),blur:4,color:colour("#000000",0.65));ctx.setFillColor(colour("#4E514D"));ctx.fillEllipse(in:CGRect(x:24,y:y,width:20,height:20));ctx.setShadow(offset:.zero,blur:0,color:nil);ctx.setStrokeColor(colour("#A4A18D",0.5));ctx.setLineWidth(1);ctx.strokeEllipse(in:CGRect(x:25,y:y+1,width:18,height:18));line(ctx,CGPoint(x:29,y:y+6),CGPoint(x:39,y:y+15),colour("#171819"),2)
        }
    case "blueprint":
        for x in stride(from:CGFloat(0),through:W,by:24){line(ctx,CGPoint(x:x,y:0),CGPoint(x:x,y:H),colour("#82C1E2",x.truncatingRemainder(dividingBy:120)==0 ? 0.18:0.065),0.8)}
        for y in stride(from:CGFloat(0),through:H,by:24){line(ctx,CGPoint(x:0,y:y),CGPoint(x:W,y:y),colour("#82C1E2",y.truncatingRemainder(dividingBy:120)==0 ? 0.18:0.065),0.8)}
        ctx.saveGState();ctx.translateBy(x:1170,y:120);ctx.setStrokeColor(colour("#98D6EE",0.33));ctx.setLineWidth(2)
        ctx.strokeEllipse(in:CGRect(x:-40,y:0,width:80,height:110))
        let outline=CGMutablePath();outline.move(to:CGPoint(x:-28,y:105));outline.addCurve(to:CGPoint(x:-150,y:210),control1:CGPoint(x:-28,y:145),control2:CGPoint(x:-142,y:137));outline.addCurve(to:CGPoint(x:-160,y:580),control1:CGPoint(x:-175,y:330),control2:CGPoint(x:-185,y:440));outline.move(to:CGPoint(x:28,y:105));outline.addCurve(to:CGPoint(x:150,y:210),control1:CGPoint(x:28,y:145),control2:CGPoint(x:142,y:137));outline.addCurve(to:CGPoint(x:160,y:580),control1:CGPoint(x:175,y:330),control2:CGPoint(x:185,y:440));ctx.addPath(outline);ctx.strokePath()
        for side:CGFloat in [-1,1] {let p=CGMutablePath();p.move(to:CGPoint(x:0,y:180));p.addCurve(to:CGPoint(x:side*116,y:214),control1:CGPoint(x:side*55,y:160),control2:CGPoint(x:side*115,y:177));p.addCurve(to:CGPoint(x:0,y:290),control1:CGPoint(x:side*126,y:274),control2:CGPoint(x:side*48,y:290));p.move(to:CGPoint(x:side*116,y:214));p.addCurve(to:CGPoint(x:side*70,y:500),control1:CGPoint(x:side*97,y:321),control2:CGPoint(x:side*66,y:380));ctx.addPath(p);ctx.strokePath()}
        line(ctx,CGPoint(x:0,y:184),CGPoint(x:0,y:493),colour("#98D6EE",0.24),1)
        for y:CGFloat in [310,350,390,430]{ctx.strokeEllipse(in:CGRect(x:-48,y:y,width:40,height:30));ctx.strokeEllipse(in:CGRect(x:8,y:y,width:40,height:30))}
        ctx.restoreGState()
    case "olympian":
        for _ in 0..<44 {
            let x=rng.next()*W,y=rng.next()*H;let p=CGMutablePath();p.move(to:CGPoint(x:x-150,y:y-500));p.addCurve(to:CGPoint(x:x+450,y:y+600),control1:CGPoint(x:x+210,y:y-210),control2:CGPoint(x:x-230,y:y+250));p.addCurve(to:CGPoint(x:x+700,y:y+1200),control1:CGPoint(x:x+560,y:y+800),control2:CGPoint(x:x+350,y:y+970));ctx.addPath(p);ctx.setStrokeColor(colour("#92968F",0.09+rng.next()*0.1));ctx.setLineWidth(0.8+rng.next()*3);ctx.strokePath()
        }
        line(ctx,CGPoint(x:W-520,y:430),CGPoint(x:W+10,y:10),colour("#AA8751",0.8),8)
        line(ctx,CGPoint(x:W-530,y:410),CGPoint(x:W+5,y:-10),colour("#EFE1B7",0.9),2)
        line(ctx,CGPoint(x:40,y:H-50),CGPoint(x:W*0.5,y:H-450),colour("#BBA06B",0.35),2)
    case "pulse":
        ctx.setFillColor(colour("#121B1E"));ctx.fill(CGRect(x:0,y:0,width:W,height:H))
        for x in stride(from:CGFloat(-H),through:W,by:11){line(ctx,CGPoint(x:x,y:0),CGPoint(x:x+H,y:H),colour("#7B9196",0.055),2)}
        let p=CGMutablePath();p.move(to:CGPoint(x:W*0.56,y:235));for q:CGPoint in [CGPoint(x:W*0.68,y:235),CGPoint(x:W*0.71,y:208),CGPoint(x:W*0.74,y:255),CGPoint(x:W*0.78,y:132),CGPoint(x:W*0.81,y:299),CGPoint(x:W*0.84,y:227),CGPoint(x:W*0.88,y:237),CGPoint(x:W*0.91,y:216),CGPoint(x:W*0.94,y:236),CGPoint(x:W+30,y:236)]{p.addLine(to:q)}
        ctx.setShadow(offset:.zero,blur:18,color:colour("#53DCC4",0.4));ctx.addPath(p);ctx.setStrokeColor(colour("#64C5B5",0.72));ctx.setLineWidth(3.5);ctx.strokePath();ctx.setShadow(offset:.zero,blur:0,color:nil)
    default: // Titan — turned concentric gunmetal, not a generic gradient.
        let centre=CGPoint(x:W*1.03,y:-90)
        for radius in stride(from:CGFloat(180),through:CGFloat(1700),by:200){
            let circle=CGPath(ellipseIn:CGRect(x:centre.x-radius,y:centre.y-radius,width:radius*2,height:radius*2),transform:nil)
            ctx.addPath(circle);ctx.setStrokeColor(colour("#0D1115"));ctx.setLineWidth(192);ctx.strokePath()
            ctx.addPath(circle);ctx.setStrokeColor(colour("#555F65",0.52));ctx.setLineWidth(178);ctx.strokePath()
            ctx.setLineWidth(0.7);ctx.setStrokeColor(colour("#A6B0B6",0.16))
            for fine in stride(from:CGFloat(-80),through:CGFloat(80),by:3){ctx.strokeEllipse(in:CGRect(x:centre.x-radius-fine,y:centre.y-radius-fine,width:(radius+fine)*2,height:(radius+fine)*2))}
            ctx.setLineWidth(1.5);ctx.setStrokeColor(colour("#B3BEC3",0.44));ctx.strokeEllipse(in:CGRect(x:centre.x-radius-89,y:centre.y-radius-89,width:(radius+89)*2,height:(radius+89)*2))
        }
    }
}
let output=URL(fileURLWithPath:CommandLine.arguments.count>1 ? CommandLine.arguments[1] : "/private/tmp/logbook-original-themes")
try FileManager.default.createDirectory(at:output,withIntermediateDirectories:true)
let ids=["ironworks","blueprint","olympian","pulse","titan","sandstorm","dune","ember-clay","olive-stone","cocoa","glacial-drift","indigo-veil","copper-coast","basalt"]
for (index,id) in ids.enumerated(){autoreleasepool {
    let ctx=CGContext(data:nil,width:width,height:height,bitsPerComponent:8,bytesPerRow:width*4,space:space,bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
    ctx.translateBy(x:0,y:H);ctx.scaleBy(x:1,y:-1);ctx.setLineCap(.round);ctx.setLineJoin(.round)
    if index<5 {performance(ctx,id:id)} else {sculpted(ctx,id:id)}
    grain(ctx,seed:UInt64(47219+index*271),strength:index<5 ? 0.20:0.16)
    let rep=NSBitmapImageRep(cgImage:ctx.makeImage()!)
    let data=rep.representation(using:.jpeg,properties:[.compressionFactor:0.98])!
    try! data.write(to:output.appendingPathComponent(id+".jpg"))
    print("Rendered \(id): \(width)×\(height), \(data.count) bytes",terminator:"\n");fflush(stdout)
}}
