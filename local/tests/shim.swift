// 没有 Xcode，用这个小替身跑自带的 XCTest 用例
import AppKit
var failures = 0, checks = 0
class XCTestCase: NSObject { override required init() {}; func setUp() {}; func tearDown() {} }
func bad(_ m: String, _ f: StaticString, _ l: UInt) { failures += 1; print("FAIL \(("\(f)" as NSString).lastPathComponent):\(l) \(m)") }
func XCTFail(_ m: String = "", file: StaticString = #filePath, line: UInt = #line) { bad("XCTFail \(m)", file, line) }
func XCTAssertEqual<T: Equatable>(_ a: @autoclosure () throws -> T, _ b: @autoclosure () throws -> T, _ m: String = "", file: StaticString = #filePath, line: UInt = #line) { checks += 1; let x = try! a(), y = try! b(); if x != y { bad("\(x) != \(y) \(m)", file, line) } }
func XCTAssertEqual<T: FloatingPoint>(_ a: @autoclosure () throws -> T, _ b: @autoclosure () throws -> T, accuracy: T, _ m: String = "", file: StaticString = #filePath, line: UInt = #line) { checks += 1; let x = try! a(), y = try! b(); if abs(x - y) > accuracy { bad("\(x) !~ \(y) \(m)", file, line) } }
func XCTAssertTrue(_ a: @autoclosure () throws -> Bool, _ m: String = "", file: StaticString = #filePath, line: UInt = #line) { checks += 1; if !(try! a()) { bad("not true \(m)", file, line) } }
func XCTAssertFalse(_ a: @autoclosure () throws -> Bool, _ m: String = "", file: StaticString = #filePath, line: UInt = #line) { checks += 1; if try! a() { bad("not false \(m)", file, line) } }
func XCTAssertNil(_ a: @autoclosure () throws -> Any?, _ m: String = "", file: StaticString = #filePath, line: UInt = #line) { checks += 1; if let v = try! a() { bad("not nil \(v) \(m)", file, line) } }
func XCTAssertNotNil(_ a: @autoclosure () throws -> Any?, _ m: String = "", file: StaticString = #filePath, line: UInt = #line) { checks += 1; if try! a() == nil { bad("nil \(m)", file, line) } }
func XCTAssertGreaterThan<T: Comparable>(_ a: T, _ b: T, _ m: String = "", file: StaticString = #filePath, line: UInt = #line) { checks += 1; if !(a > b) { bad("\(a) <= \(b) \(m)", file, line) } }
func XCTAssertLessThanOrEqual<T: Comparable>(_ a: T, _ b: T, _ m: String = "", file: StaticString = #filePath, line: UInt = #line) { checks += 1; if !(a <= b) { bad("\(a) > \(b) \(m)", file, line) } }
