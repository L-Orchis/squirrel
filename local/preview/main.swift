// 预览：用真正的鼠须管面板代码画候选框，截下来存成图片。不安装、不读键盘。
import AppKit

struct JSONConfig: SquirrelConfigReading {
  let root: [String: Any]
  func value(_ path: String) -> Any? {
    var cur: Any? = root
    for k in path.split(separator: "/") { cur = (cur as? [String: Any])?[String(k)] }
    return cur is NSNull ? nil : cur
  }
  func getBool(_ o: String) -> Bool? { value(o) as? Bool }
  func getInt(_ o: String) -> Int? { (value(o) as? NSNumber)?.intValue ?? Int(value(o) as? String ?? "") }
  func getDouble(_ o: String) -> CGFloat? { (value(o) as? NSNumber).map { CGFloat($0.doubleValue) } ?? Double(value(o) as? String ?? "").map { CGFloat($0) } }
  func getString(_ o: String) -> String? { (value(o) as? String) ?? (value(o) as? NSNumber)?.stringValue }
  func getColor(_ o: String, inSpace: SquirrelTheme.RimeColorSpace) -> NSColor? {
    guard let v = value(o) else { return nil }
    let n: UInt32
    if let x = v as? NSNumber { n = x.uint32Value } else if let s = v as? String, let x = UInt32(s.replacingOccurrences(of: "0x", with: ""), radix: 16) { n = x } else { return nil }
    let hasAlpha = n > 0xFFFFFF
    return NSColor(srgbRed: CGFloat(n & 255) / 255, green: CGFloat(n >> 8 & 255) / 255, blue: CGFloat(n >> 16 & 255) / 255, alpha: hasAlpha ? CGFloat(n >> 24) / 255 : 1)
  }
}

final class Wall: NSView {
  let dark: Bool
  init(frame: NSRect, dark: Bool) { self.dark = dark; super.init(frame: frame) }
  required init?(coder: NSCoder) { fatalError() }
  override func draw(_ r: NSRect) {
    (dark ? NSColor(white: 0.12, alpha: 1) : .white).setFill(); bounds.fill()
    let cs: [NSColor] = [.systemPurple, .systemTeal, .systemOrange, .systemPink, .systemBlue]
    for (i, c) in cs.enumerated() {
      c.withAlphaComponent(dark ? 0.55 : 0.75).setFill()
      NSBezierPath(ovalIn: NSRect(x: CGFloat(i) * 130 - 20, y: CGFloat(i % 2) * 60 + 20, width: 120, height: 120)).fill()
    }
    let t = String(repeating: "背后的文字 behind the panel 看看透过来多少  ", count: 3)
    for y in stride(from: CGFloat(8), to: bounds.height, by: 34) {
      (t as NSString).draw(at: NSPoint(x: 8, y: y), withAttributes: [.font: NSFont.systemFont(ofSize: 14), .foregroundColor: dark ? NSColor(white: 0.8, alpha: 1) : NSColor(white: 0.25, alpha: 1)])
    }
  }
}

// 参数：配置.json 输出.png 模式(classic|collapsed|expanded) 明暗(light|dark) 背景(wall|plain) 候选.json 当前行 当前格
let a = CommandLine.arguments
let cfg = JSONConfig(root: try! JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: a[1]))) as! [String: Any])
let cands = try! JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: a[6]))) as! [String]
let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let dark = a[4] == "dark"
app.appearance = NSAppearance(named: dark ? .darkAqua : .aqua)
let scr = NSScreen.main!.frame
let size = NSSize(width: 640, height: 240)
let origin = NSPoint(x: scr.maxX - size.width - 20, y: scr.minY + 90)
let bg = NSWindow(contentRect: NSRect(origin: origin, size: size), styleMask: .borderless, backing: .buffered, defer: false)
bg.level = .floating
bg.ignoresMouseEvents = true
if a[5] == "plain" { bg.backgroundColor = dark ? NSColor(white: 0.16, alpha: 1) : .white } else { bg.contentView = Wall(frame: NSRect(origin: .zero, size: size), dark: dark) }
bg.orderFrontRegardless()
let panel = SquirrelPanel(position: NSRect(x: origin.x + 28, y: origin.y + size.height - 20, width: 1, height: 1))
panel.ignoresMouseEvents = true
for d in [false, true] { let t = SquirrelTheme(); t.load(config: cfg, dark: d); if d { panel.view.darkTheme = t } else { panel.view.lightTheme = t } }
panel.position = NSRect(x: origin.x + 28, y: origin.y + size.height - 20, width: 1, height: 1)
let page = cfg.getInt("menu/page_size") ?? 8
if a[3] == "classic" {
  let c = Array(cands.prefix(page))
  panel.update(preedit: "", selRange: .empty, caretPos: 0, candidates: c, comments: c.map { _ in "" }, labels: [], highlighted: Int(a[8])!, page: 0, lastPage: false, update: true)
} else {
  var st = SquirrelGridState()
  st.compositionID = 1
  st.isExpanded = a[3] == "expanded"
  st.candidates = cands.enumerated().map { SquirrelGridCandidate(globalIndex: $0.offset, text: $0.element, comment: "") }
  st.hasMore = true
  st.activeRow = Int(a[7])!; st.activeCellIndex = Int(a[8])!
  let packed = panel.packGridRows(state: &st, maxColumns: page)
  let layout = panel.buildGridLayout(packed: packed, state: st)
  panel.updateGrid(layout, preedit: "", selRange: .empty, caretPos: 0)
  let f = layout.activeCellRect
  print("panel \(layout.panelSize) block \(f) cells/row \(layout.visibleRows.map { $0.cells.count })")
}
typealias Fn = @convention(c) (CGRect, CFArray, UInt32) -> Unmanaged<CGImage>?
let fn = unsafeBitCast(dlsym(dlopen(nil, RTLD_NOW), "CGWindowListCreateImageFromArray"), to: Fn.self)
DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
  let r = CGRect(x: origin.x, y: scr.maxY - origin.y - size.height, width: size.width, height: size.height)
  // 只取这两个预览窗口，不会带上屏幕上的其他内容
  var ids: [UnsafeRawPointer?] = [panel.windowNumber, bg.windowNumber].map { UnsafeRawPointer(bitPattern: UInt($0)) }
  let list = CFArrayCreate(nil, &ids, ids.count, nil)!
  guard let img = fn(r, list, 0)?.takeRetainedValue() else { print("capture failed"); exit(2) }
  try! NSBitmapImageRep(cgImage: img).representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: a[2]))
  print("saved \(img.width)x\(img.height)")
  exit(0)
}
app.run()
