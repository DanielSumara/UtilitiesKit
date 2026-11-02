import Foundation
import Testing
import UtilitiesKit

internal struct CalendarDateConverterTests {
    private let warsaw = CalendarDateConverter(timeZone: TimeZone(identifier: "Europe/Warsaw") ?? .gmt)
    private let utc = CalendarDateConverter(timeZone: .gmt)

    private func instant(_ text: String) throws -> Date {
        try Date(text, strategy: .iso8601)
    }

    private func converter(_ identifier: String) throws -> CalendarDateConverter {
        CalendarDateConverter(timeZone: try #require(TimeZone(identifier: identifier)))
    }

    @Test func `AC-1 date of an instant follows the time zone`() throws {
        let moment = try instant("2026-10-31T23:30:00Z")
        let inWarsaw = warsaw.date(of: moment)
        #expect(inWarsaw.year == 2026)
        #expect(inWarsaw.month == 11)
        #expect(inWarsaw.day == 1)
        #expect(inWarsaw.weekday == 1)
        let inUTC = utc.date(of: moment)
        #expect(inUTC.year == 2026)
        #expect(inUTC.month == 10)
        #expect(inUTC.day == 31)
        #expect(inUTC.weekday == 7)
    }

    @Test func `AC-3 start instants around daylight saving changes`() throws {
        #expect(warsaw.startInstant(year: 2026, month: 3, day: 29) == (try instant("2026-03-28T23:00:00Z")))
        #expect(warsaw.startInstant(year: 2026, month: 10, day: 25) == (try instant("2026-10-24T22:00:00Z")))
    }

    @Test func `AC-4 skipped midnight gives the first instant that exists`() throws {
        let havana = try converter("America/Havana")
        let start = try #require(havana.startInstant(year: 2026, month: 3, day: 8))
        #expect(start == (try instant("2026-03-08T05:00:00Z")))
        let date = havana.date(of: start)
        #expect(date.year == 2026)
        #expect(date.month == 3)
        #expect(date.day == 8)
    }

    @Test func `AC-5 dates that do not exist give nil`() throws {
        let invalid = [
            DateComponents(year: 2026, month: 2, day: 29), DateComponents(year: 2026, month: 2, day: 30),
            DateComponents(year: 2026, month: 4, day: 31), DateComponents(year: 2026, month: 1, day: 0),
            DateComponents(year: 2026, month: 0, day: 1), DateComponents(year: 2026, month: 13, day: 1),
            DateComponents(year: 0, month: 1, day: 1), DateComponents(year: 10000, month: 1, day: 1)
        ]
        for parts in invalid {
            let year = try #require(parts.year)
            let month = try #require(parts.month)
            let day = try #require(parts.day)
            #expect(warsaw.startInstant(year: year, month: month, day: day) == nil)
        }
        #expect(warsaw.startInstant(year: 2028, month: 2, day: 29) == (try instant("2028-02-28T23:00:00Z")))
        let apia = try converter("Pacific/Apia")
        #expect(apia.startInstant(year: 2011, month: 12, day: 30) == nil)
    }

    @Test func `AC-6 start instants round trip in far time zones`() throws {
        let gregorian = Calendar(identifier: .gregorian)
        for identifier in ["Europe/Warsaw", "Pacific/Kiritimati", "Pacific/Pago_Pago"] {
            let zoned = try converter(identifier)
            for year in [2026, 2028] {
                var previousWeekday: Int?
                var cursor = try #require(gregorian.date(from: DateComponents(year: year, month: 1, day: 1)))
                while gregorian.component(.year, from: cursor) == year {
                    let parts = gregorian.dateComponents([.year, .month, .day], from: cursor)
                    let year = try #require(parts.year)
                    let month = try #require(parts.month)
                    let day = try #require(parts.day)
                    let start = try #require(zoned.startInstant(year: year, month: month, day: day))
                    let date = zoned.date(of: start)
                    #expect(date.year == year)
                    #expect(date.month == month)
                    #expect(date.day == day)
                    if let previousWeekday {
                        #expect(date.weekday == previousWeekday % 7 + 1)
                    }
                    previousWeekday = date.weekday
                    cursor = try #require(gregorian.date(byAdding: .day, value: 1, to: cursor))
                }
            }
        }
    }

    @Test func `AC-7 start instants of 2026 are distinct and contiguous`() throws {
        var starts: [Date] = []
        var previousDate: CalendarDate?
        for month in 1...12 {
            let length = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31][month - 1]
            for day in 1...length {
                let start = try #require(warsaw.startInstant(year: 2026, month: month, day: day))
                starts.append(start)
                let before = warsaw.date(of: start.addingTimeInterval(-1))
                if let previousDate {
                    #expect(before == previousDate)
                }
                previousDate = warsaw.date(of: start)
            }
        }
        #expect(starts.count == 365)
        #expect(Set(starts).count == 365)
    }
}
