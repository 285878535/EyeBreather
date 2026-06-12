import XCTest
@testable import EyeBreather

final class DesignConstantsTests: XCTestCase {
    
    func testCornerRadiusValuesArePositive() {
        XCTAssertGreaterThan(DesignConstants.CornerRadius.sm, 0)
        XCTAssertGreaterThan(DesignConstants.CornerRadius.md, 0)
        XCTAssertGreaterThan(DesignConstants.CornerRadius.lg, 0)
    }

    func testSettingsWindowDimensions() {
        XCTAssertGreaterThan(DesignConstants.SettingsWindow.width, 0)
        XCTAssertGreaterThan(DesignConstants.SettingsWindow.height, 0)
    }
    
    func testSidebarWidth() {
        XCTAssertGreaterThan(DesignConstants.Sidebar.width, 100)
        XCTAssertLessThan(DesignConstants.Sidebar.width, 300)
    }
}
