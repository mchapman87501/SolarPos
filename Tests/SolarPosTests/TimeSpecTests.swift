import Testing

@testable import SolarPos

struct TimeSpecTests {
    @Test func forDate() throws {
        let tspec = TimeSpec.forDate(2000, 1, 31)
        #expect(tspec.year == 2000)
        #expect(tspec.month == 1)
        #expect(tspec.day == 31)
        #expect(tspec.hour == 0)
        #expect(tspec.minute == 0)
        #expect(tspec.second == 0)
        #expect(tspec.gmtOffset == 0)
        #expect(tspec.deltaT == 0)
    }


    @Test func description() throws {
        // Yes, this is weak.  Verify that a TimeSpec can provide a string representation of itself.
        let expected = "2026/12/15 15:02:30 -0700"
        let tspec = TimeSpec(year: 2026, month: 12, day: 15, hour: 15, minute: 02, second: 30, gmtOffset: -7)
        #expect("\(tspec)" == expected)
    }
}
