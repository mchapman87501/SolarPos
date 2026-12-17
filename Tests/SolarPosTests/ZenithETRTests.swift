import Testing
import Foundation

@testable import SolarPos

struct ZenithETRTests {
    // This is derived from 
    // Iqbal, M.  1983.  An Introduction to Solar Radiation.
    // Academic Press, NY.
    // Example 1.5.1
    @Test func fromIqbalExample151() {
        let hourAngle = 15.0
        let declination = -8.67
        // NOTE: Iqbal's Example 1.5.1 appears to have an error.
        // It declares that New York city's latitude is
        // 40°7'N == 40.12°N.
        // But its values for sin(latitude) and cos(latitude) correspond to a
        // latitude of 40.78°N, which is close to the value of
        // 40.755931°N reported by Apple Maps.
        // latitudelongitude.org reports 40°42'51.37''N.
        let latitude = 40.78

        let actual = ZenithETR(
            declination: declination, hourAngle: hourAngle,
            latitude: latitude)
        let expected = 51.346838
        #expect(approx(actual.zenith, expected))
        #expect(approx(actual.elev, 90.0 - expected))
    }
}
