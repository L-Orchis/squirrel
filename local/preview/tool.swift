import AppKit
func load(_ p: String) -> NSBitmapImageRep { let s = NSBitmapImageRep(data: try! Data(contentsOf: URL(fileURLWithPath: p)))!
  let r = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: s.pixelsWide, pixelsHigh: s.pixelsHigh, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: s.pixelsWide*4, bitsPerPixel: 32)!
  NSGraphicsContext.saveGraphicsState(); NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: r); s.draw(in: NSRect(x: 0, y: 0, width: s.pixelsWide, height: s.pixelsHigh)); NSGraphicsContext.restoreGraphicsState(); return r }
let a = CommandLine.arguments
if a[1] == "join" {  // join out cropH files...
  let h = Int(a[3])!; let im = a[4...].map { load($0) }; let w = im[0].pixelsWide
  let o = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: w, pixelsHigh: im.reduce(0) { $0 + min(h, $1.pixelsHigh) }, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: w*4, bitsPerPixel: 32)!
  var y = 0; for i in im { let n = min(h, i.pixelsHigh); memcpy(o.bitmapData! + y*w*4, i.bitmapData!, n*w*4); y += n }
  try! o.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: a[2]))
} else if a[1] == "diff" {
  let p = load(a[2]), q = load(a[3]); var n = 0, m = 0
  for i in 0..<(p.pixelsWide*p.pixelsHigh*4) { let v = abs(Int(p.bitmapData![i]) - Int(q.bitmapData![i])); if v > 0 { n += 1 }; m = max(m, v) }
  print("diff", a[2], a[3], "values changed", n, "max", m)
} else {  // measure file: 绿块范围、块内白字范围
  let r = load(a[2]), w = r.pixelsWide, h = r.pixelsHigh, d = r.bitmapData!
  func px(_ x: Int, _ y: Int) -> (Int, Int, Int) { let p = d + (y*w+x)*4; return (Int(p[0]), Int(p[1]), Int(p[2])) }
  func green(_ c: (Int, Int, Int)) -> Bool { c.1 - c.0 > 60 && c.1 > c.2 + 10 && c.0 < 110 }
  var x0 = w, x1 = -1, y0 = h, y1 = -1
  for y in 0..<h { for x in 0..<w where green(px(x, y)) { x0 = min(x0, x); x1 = max(x1, x); y0 = min(y0, y); y1 = max(y1, y) } }
  var t0 = h, t1 = -1, l0 = w, l1 = -1
  let mid = x0 + 34  // 跳过序号，只看候选字
  for y in y0...y1 { for x in mid..<(x1-16) { let c = px(x, y); if c.0 > 200 && c.1 > 200 && c.2 > 200 { t0 = min(t0, y); t1 = max(t1, y); l0 = min(l0, x); l1 = max(l1, x) } } }
  // 沿绿块中线向上/左/下找外框边缘（白底上用亮度跳变）
  func edge(_ dx: Int, _ dy: Int) -> Int { var x = dx < 0 ? x0 : (x0+x1)/2, y = dy < 0 ? y0 : (dy > 0 ? y1 : (y0+y1)/2); var n = 0
    x += dx*2; y += dy*2; let b = px(x, y); while n < 60 { x += dx; y += dy; n += 1; let c = px(x, y); if abs(c.0-b.0)+abs(c.1-b.1)+abs(c.2-b.2) > 14 { break } }; return n+1 }
  print(a[2], "block", x1-x0+1, "x", y1-y0+1, "| text above/below in block", t0-y0, y1-t1, "| gap up/down/left ~", edge(0,-1), edge(0,1), edge(-1,0), "(px, 2px=1pt)")
}
