// Note: some validation calculations are based on
// Chapter 7 of Astronomical Algorithms, 2nd Edition, by Jean Meeus, Willmann-Bell, 1998

import Foundation

public struct JulianDay {
    static let daysPerJulianYear = 365.25
    static let daysPerJulianCentury = 36525.0
    static let startOfEpoch = 2451545.0
    static let secondsPerDay = 86400.0

    enum JulianDayError: Error {
        case invalidYear
        case invalidMonth
        case invalidDay
        case invalidSeconds
    }

    // Input parameters for a julian day, all (I guess) in GMT
    public let year: Int
    public let month: UInt
    public let day: Double // Day including fraction of a day since midnight

    public let julianDay: Double
    public let jde: Double // Julian Ephemeris Day

    // swiftlint:disable identifier_name
    public let jc: Double // Julian Century for the 2000 standard epoch
    // swiftlint:enable identifier_name

    public let jce: Double // Julian Ephemeris Century ditto
    public let jme: Double // Julian Ephemeris Millenium

    public init(timespec: TimeSpec) throws {
        try self.init(year: timespec.year, month: timespec.month,
                      day: timespec.daytime(), deltaT: timespec.deltaT)
    }
    
    /// Create various Julian day properties (day, ephemeris day, century, ephemeris century, etc.) for a given date.
    /// - Parameters:
    ///   - year: Year of the Julian Day
    ///   - month: Month number (1...12)
    ///   - day: Day of month (1...)
    ///   - deltaT: difference between the Earth rotation time and the Terrestrial Time.
    ///     This is derived from observation and is reported yearly in the Astronomical Almanac.
    ///     See Section 2, equation (2) of the NREL Solar Position Algorithm paper mentioned in the project README.
    public init(year: Int, month: UInt, day: Double, deltaT: Double = 0.0) throws {
        self.year = year
        self.month = month
        self.day = day

        let jday = try JulianDay.julianDay(year: year, month: month, day: day)
        julianDay = jday

        // NOTE: From section 2, equation (2) of the paper:
        // ∆T is the difference between the Earth rotation time and the
        // Terrestrial Time (TT). It is derived from observation only and
        // reported yearly in the Astronomical Almanac. [5]
        let jde = jday + deltaT / JulianDay.secondsPerDay
        self.jde = jde

        self.jc = JulianDay.calcJC(jday)
        let jce = JulianDay.calcJC(jde)

        self.jce = jce
        jme = jce / 10.0
    }

    /// Get a Julian Century from a Julian day value
    /// - Parameter jday: Julian day
    /// - Returns: the Julian century for jday
    public static func calcJC(_ jday: Double) -> Double {
        return (jday - JulianDay.startOfEpoch) / JulianDay.daysPerJulianCentury
    }


    private static func useJulianCalendar(_ year: Int, _ month: UInt, _ day: Double) -> Bool {
        // Following Astronomical Algorithms (I think), any date prior to 1582/10/15 is considered a Julian
        // calendar date.
        if year < 1582 {
            return true
        }
        if year == 1582 {
            if month < 10 {
                return true
            }
            if month == 10 {
                return day < 15
            }
        }
        return false
    }
    
    private static func isLeapYear(_ year: Int, _ month: UInt, _ day: Double) -> Bool {
        useJulianCalendar(year, month, day) ? year % 4 == 0 : ((year % 4) == 0) && (((year % 100) != 0) || ((year % 400) == 0))
    }

    private static func daysPerMonth(year: Int) -> [UInt] {
        let daysPerMonth: [UInt] = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
        let leapDaysPerMonth: [UInt] = [31, 29, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
        return isLeapYear(year, 1, 1) ? leapDaysPerMonth : daysPerMonth
    }

    private static func validateDate(_ year: Int, _ month: UInt, _ day: Double) throws {
        // From Chapter 7 of Astronomical Algorithms, 2nd Edition, by Jean Meeus, Willmann-Bell, 1998,
        // ... "from the beginning of the year -2712."
        guard (year >= -4712) else {
            throw JulianDayError.invalidYear
        }

        guard (1 <= month) && (month <= 12) else {
            throw JulianDayError.invalidMonth
        }

        let maxWholeDay = Self.daysPerMonth(year: year)[Int(month) - 1]
        guard (day >= 1) && (UInt(day) <= maxWholeDay) else {
            throw JulianDayError.invalidDay
        }
    }
    
    /// Get the Julian day for a given date.
    /// - Parameters:
    ///   - year: Year of the Julian day
    ///   - month: month number (1...12)
    ///   - day: day of month (1...)
    /// - Returns: The Julian day for the given date
    public static func julianDay(year: Int, month: UInt, day: Double) throws -> Double {
        try validateDate(year, month, day)
        let adjust = (month <= 2)
        let year = adjust ? year - 1 : year
        let month = adjust ? month + 12 : month

        let yearDays: Int = Int(365.25 * (Double(year) + 4716.0))
        let monthDays: Int = Int(30.6001 * Double(month + 1))
        let julian = Double(yearDays) + Double(monthDays) + day - 1524.5
        if julian > 2299160.0 {
            let century: Int = year / 100
            let gregCorr: Int = 2 - century + (century / 4)
            return julian + Double(gregCorr)
        }
        return julian
    }
}

// These aren't really JulianDay calculations.  They provide day-of-year ordinal
// calculations (getDayNum)
public extension JulianDay {

    private func getTotalDaysCurrYear() throws -> UInt {
        let daysPerMonth = Self.daysPerMonth(year: year)
        let monthIndex = Int(month) - 1
        let daysInPriorMonths = daysPerMonth[0..<monthIndex].reduce(0) { $0 + $1 }

        let dayInCurrMonth = UInt(day)
        return daysInPriorMonths + dayInCurrMonth
    }

    func getDayNum() throws -> UInt {
        let totalDays = try getTotalDaysCurrYear()
        let addLeapDay = JulianDay.isLeapYear(year, month, day) && (month > 2)
        return UInt(totalDays + (addLeapDay ? 1 : 0))
    }

}
