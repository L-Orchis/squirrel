// 真实引擎按键测试：用鼠须管自己的按键处理代码 + 词库副本，模拟一个输入框
import AppKit
import InputMethodKit
final class Box: NSObject, IMKTextInput {
  var out = "", marked = ""
  func str(_ s: Any!) -> String { (s as? NSAttributedString)?.string ?? (s as? String) ?? "" }
  func insertText(_ string: Any!, replacementRange: NSRange) { out += str(string); marked = "" }
  func setMarkedText(_ string: Any!, selectionRange: NSRange, replacementRange: NSRange) { marked = str(string) }
  func selectedRange() -> NSRange { NSRange(location: 0, length: 0) }
  func markedRange() -> NSRange { NSRange(location: NSNotFound, length: 0) }
  func attributedSubstring(from range: NSRange) -> NSAttributedString! { NSAttributedString() }
  func length() -> Int { 0 }
  func characterIndex(for point: NSPoint, tracking mappingMode: IMKLocationToOffsetMappingMode, inMarkedRange: UnsafeMutablePointer<ObjCBool>!) -> Int { 0 }
  func attributes(forCharacterIndex index: Int, lineHeightRectangle: UnsafeMutablePointer<NSRect>!) -> [AnyHashable: Any]! { lineHeightRectangle.pointee = NSRect(x: 700, y: 400, width: 1, height: 18); return [:] }
  func validAttributesForMarkedText() -> [Any]! { [] }
  func overrideKeyboard(withKeyboardNamed keyboardUniqueName: String!) {}
  func selectMode(_ modeIdentifier: String!) {}
  func supportsUnicode() -> Bool { true }
  func bundleIdentifier() -> String! { "test.box" }
  func windowLevel() -> CGWindowLevel { 0 }
  func supportsProperty(_ property: TSMDocumentPropertyTag) -> Bool { false }
  func uniqueClientIdentifierString() -> String! { "test" }
  func string(from range: NSRange, actualRange: NSRangePointer!) -> String! { "" }
  func firstRect(forCharacterRange aRange: NSRange, actualRange: NSRangePointer!) -> NSRect { .zero }
}
let app = NSApplication.shared; app.setActivationPolicy(.accessory)
FileManager.default.changeCurrentDirectoryPath(Bundle.main.sharedSupportPath!)
let del = SquirrelApplicationDelegate(); app.delegate = del
del.panel = SquirrelPanel(position: .zero)
del.setupRime(); del.startRime(fullCheck: false); del.rimeAPI.join_maintenance_thread(); del.loadSettings()
let box = Box(); let ctl = SquirrelInputController(server: nil, delegate: nil, client: box)!
let special: [String: (UInt16, Int)] = ["down": (125, 0xF701), "up": (126, 0xF700), "left": (123, 0xF702), "right": (124, 0xF703), "esc": (53, 27), "bs": (51, 127), "pgdn": (121, 0xF72D), "pgup": (116, 0xF72C), "ret": (36, 13), "sp": (49, 32)]
let codes: [Character: UInt16] = ["1": 18, "2": 19, "3": 20, "4": 21, "5": 23, "6": 22, "7": 26, "8": 28, "9": 25, "0": 29, "=": 24, "-": 27, ".": 47, ",": 43, "+": 24, "'": 39]
func key(_ c: Character, _ code: UInt16) { let up = c.isUppercase || c == "+"
  let e = NSEvent.keyEvent(with: .keyDown, location: .zero, modifierFlags: up ? .shift : (code >= 116 && code <= 126 ? [.function, .numericPad] : []), timestamp: 0, windowNumber: 0, context: nil, characters: String(c), charactersIgnoringModifiers: String(c), isARepeat: false, keyCode: code)!
  if !ctl.handle(e, client: box) { if c.unicodeScalars.first!.value < 0xF700 && c.unicodeScalars.first!.value >= 32 && code != 51 { box.out += String(c) } } }
func type(_ s: String) { var r = Substring(s)
  while let c = r.first { if c == "{", let e = r.firstIndex(of: "}") { let n = String(r[r.index(after: r.startIndex)..<e]); let (k, v) = special[n]!; key(Character(UnicodeScalar(v)!), k); r = r[r.index(after: e)...] } else { key(c, codes[c] ?? 0); r = r.dropFirst() } } }
for a in CommandLine.arguments.dropFirst() {
  type(a); let g = ctl.gridState
  let row = g.currentLayout.map { l in l.allRows.isEmpty ? [] : l.allRows[l.activeRow].cells.map { $0.text } } ?? []
  print("\(a) => out=\(box.out) marked=\(box.marked) expanded=\(g.isExpanded) row=\(g.activeRow) cell=\(g.activeCellIndex) \(row.prefix(8).joined(separator: "|"))")
  type("{esc}{esc}"); ctl.commitComposition(box); box.out = ""; box.marked = ""
}
exit(0)
