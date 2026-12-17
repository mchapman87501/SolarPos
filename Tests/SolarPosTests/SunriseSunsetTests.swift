import Foundation
import Testing

@testable import SolarPos

struct SunriseSunsetTests {
    struct TestRec {
        let timespec: TimeSpec
        let sunriseETR: Int // minutes after midnight
        let sunsetETR: Int  // minutes after midnight

        init(_ year: Int, _ month: UInt, _ day: UInt,
             _ sriseHr: Int, _ sriseMinute: Int,
             _ ssetHr: Int, _ ssetMinute: Int, gmtOffset: Int = -7) {
            timespec = TimeSpec(year: year, month: month, day: day,
                                hour: 12, minute: 0, second: 0,
                                gmtOffset: gmtOffset)
            sunriseETR = (sriseHr * 60) + sriseMinute
            sunsetETR = (ssetHr * 60) + ssetMinute
        }
    }

    // Test against some reference sunrise/sunset times from
    // (unnamed online sources) for U.S. airport KSAF
    @Test(
        "Sunrise/sunset times for KSAF",
        arguments: [
            TestRec(2018, 2, 24, 6, 40, 17, 55),
            TestRec(2004, 7, 1, 5, 53, 20, 24, gmtOffset: -6),
            TestRec(2017, 7, 1, 5, 53, 20, 24, gmtOffset: -6),
        ]
    )
    func timesForKSAF(testCase: TestRec) throws {
        let location = Location(lat: 35.6171111, lon: -106.0894167, elev: 1935.1)

        let temperature = 21.0 // Darned if I know
        let mbarsPerInHg = 1000.0 / 29.53
        let pressure = 29.96 * mbarsPerInHg

        let angles = try SolarPos(
            location: location, timespec: testCase.timespec,
            temperature: temperature, pressure: pressure
        )
        let actual = SunriseSunset(
            location: location, timespec: testCase.timespec,
            solarPos: angles
        )
        #expect(testCase.sunriseETR == Int(0.5 + actual.sunriseETR))
        #expect(testCase.sunsetETR == Int(0.5 + actual.sunsetETR))
    }

    @Test func calcSunsetHourAngle() throws {
        let testCases = [(-80.0, 20.0, 0.0), (90.0, 20.0, 180.0)]
        for (latitude, declination, expected) in testCases {
            let actual = SunriseSunset.calcSunsetHourAngle(latitude: latitude, declination: declination)
            #expect(actual == expected)
        }
    }

    @Test func calcSunriseETR() throws {
        // Test extreme values of sunsetHourAngle
        for (sunsetHourAngle, expected) in [(0.0, 2999.0), (179.0, -2999.0), (45.0, -180.0)] {
            let actual = SunriseSunset.calcSunriseETR(localNoon: 0.0, sunsetHourAngle: sunsetHourAngle)
            #expect(actual == expected, "For sunsetHourAngle=\(sunsetHourAngle)")
        }
    }

    @Test func calcSunsetETR() throws {
        // Test extreme values of sunsetHourAngle
        for (sunsetHourAngle, expected) in [(0.0, -2999.0), (179.0, 2999.0), (45.0, 180.0)] {
            let actual = SunriseSunset.calcSunsetETR(localNoon: 0.0, sunsetHourAngle: sunsetHourAngle)
            #expect(actual == expected, "For sunsetHourAngle=\(sunsetHourAngle)")
        }
    }
}
