# Chrono reference

Chrono is a date and time library for Delphi: dedicated types for dates, times, durations and calendar periods, month-end-aware arithmetic, date ranges and iteration, business calendars, time zone offsets, ISO 8601 formatting and translatable names, all in the single unit `ChronoTypes`. This is the full reference. For a short introduction with examples see the [README](../README.md); for the history of changes see the [CHANGELOG](../CHANGELOG.md).

## Contents

1. [Pages of the reference](#1-pages-of-the-reference)
2. [Getting started](#2-getting-started)
3. [Which type do I need?](#3-which-type-do-i-need)
4. [Conventions used in this reference](#4-conventions-used-in-this-reference)
5. [Rules that hold everywhere](#5-rules-that-hold-everywhere)
6. [RTL compatibility: summary](#6-rtl-compatibility-summary)
7. [Index of types](#7-index-of-types)
8. [Index of members of the `Chrono` record](#8-index-of-members-of-the-chrono-record)

---

## 1. Pages of the reference

| Page | Describes |
|---|---|
| [Dates](Date.md) | `TDate`, `TYear`, `TQuarter`, `TMonth`, `TDay`, `TWeekday`, `TWeek`, `TMonthOfYear`, `TQuarterOfYear`, `TDayOfMonth`, `TISOWeek`; date sequences and iteration; `Chrono.FirstDayOfWeek`. |
| [Times](Time.md) | `TTime`, `TDateTime`, `TTimeZone`; ISO 8601 and MIME exchange formats. |
| [Periods and durations](PeriodsAndDurations.md) | `TDuration`, `TPeriod`, the named counts `TYears` … `TMilliseconds` (`TUnitCount`), `TDatePart`, `TTimePart`. |
| [Calendar](Calendar.md) | `ICalendarProvider`, `TBasicCalendar`, `TDateFlags`, `DefaultCalendar`, `SetDefaultCalendar`, `Chrono.AddWorkingDays`, `Chrono.CountWorkingDays`. |
| [Internationalization](Internationalization.md) | `Chrono.TLocale`, `Chrono.Locale`, the key set, the 46 language units, genitive month names, error messages. |

Every page has the same layout: concepts, **RTL compatibility rules**, then each type with its complete interface (including the members contributed by record helpers), a detailed description of every method, property and operator, and an index of the page.

Helper members are documented under the type they extend, not under the helper. A table in each page marks them with *(helper)*.

## 2. Getting started

Copy `Source/ChronoTypes.pas` into your project (or add the `Source` folder to the search path) and add the unit to `uses`:

```pascal
uses
  ChronoTypes;
```

Everything is nested in the `Chrono` record, which acts as a namespace:

```pascal
var
  Due: Chrono.TDate;
  Meeting: Chrono.TDateTime;
begin
  Due := Chrono.TDate.Create(2024, 1, 31) + Chrono.TPeriod.FromMonths(1);   // 2024-02-29
  Meeting := Chrono.TDateTime.Create(Due, Chrono.TTime.Create(23, 30, 0))
           + Chrono.TDuration.FromMinutes(90);                              // 2024-03-01 01:00
  Writeln(Meeting.ISO);
end;
```

For names in another language add the unit of that language (for example `ChronoTypes.German`) and assign `Chrono.Locale := GermanLocale`.

Requirements: Delphi 10.4 Sydney or later; Windows 32/64-bit and Linux 64-bit are tested; macOS compiles but is untested.

## 3. Which type do I need?

| I want to… | Use |
|---|---|
| Represent a calendar day | [`Chrono.TDate`](Date.md#12-tdate) |
| Represent a time of day | [`Chrono.TTime`](Time.md#3-ttime) |
| Represent a moment in local time | [`Chrono.TDateTime`](Time.md#4-tdatetime) |
| Measure elapsed time exactly | [`Chrono.TDuration`](PeriodsAndDurations.md#4-tduration) |
| Say "in 3 months" or "next year" | [`Chrono.TPeriod`](PeriodsAndDurations.md#5-tperiod) or `Chrono.TMonths(3)` |
| Compute "years, months, days" between two dates | [`TPeriod.Between`](PeriodsAndDurations.md#5-tperiod) |
| Loop over the days of a month, quarter or year | [`TMonth.Sequence(Year)`, `TYear.Dates`](Date.md#13-date-sequences) |
| Loop over months or quarters across years | [`TMonthOfYear.Sequence`, `TQuarterOfYear.Sequence`](Date.md#13-date-sequences) |
| Store a birthday or an annual date | [`TDayOfMonth`](Date.md#10-tdayofmonth) |
| Use ISO week numbers | [`TISOWeek`, `TDate.ISOWeek`](Date.md#11-tisoweek) |
| Convert between local time and UTC | [`TTimeZone`](Time.md#5-ttimezone) |
| Exchange text with other systems | [`ISO`, `MIME`](Time.md#6-iso-8601-and-mime-exchange-formats) |
| Skip weekends and holidays | [`TBasicCalendar`, `Chrono.AddWorkingDays`](Calendar.md) |
| Print month and weekday names in another language | [`Chrono.Locale`](Internationalization.md) |

## 4. Conventions used in this reference

- **Interface blocks** show the public members of a type in Pascal syntax, in groups. They are condensed: `Equal / NotEqual / …` stands for the six comparison operators, and parameter modifiers are shown only where they matter.
- **Members from helpers** are marked `// from <HelperName>` in the interface block and *(helper)* in the member list.
- **Raises** — unless another exception is named, a value error raises `EConvertError`. The message key (for example `InvalidDate`) refers to the [error table](Internationalization.md#10-error-messages).
- **"Named count"** means one of the unit types `TYears`, `TMonths`, `TDays`, `THours`, `TMinutes`, `TSeconds`, `TMilliseconds`; extract the number with `.Value` or `Integer(Count)`.
- **RTL** — the Delphi runtime library: `System.SysUtils`, `System.Variants`, `System.DateUtils` and so on.

## 5. Rules that hold everywhere

1. **One type per concept.** `TDate`, `TTime` and `TDateTime` are not `System.TDate`, `System.TTime` and `System.TDateTime`; always write the `Chrono.` prefix.
2. **Exact arithmetic.** Dates are whole day numbers, times are whole milliseconds, durations are `Int64` milliseconds. There is no `Double` rounding in the types themselves.
3. **Valid values only.** Impossible dates and times (February 30, 24:00, month 13) raise `EConvertError`. Use `IsValid`, `TryCreate`, `TryParse` and `TryParseISO` to check input without exceptions. The supported range is 0001-01-01..9999-12-31.
4. **Zero is not a value.** A default-initialized `TDate` is `TDate.Zero` (day number 0, decodes as 0000-12-31), a default `TTime` is midnight, and a default component record (`TMonth`, `TDay`, …) is invalid.
5. **Numbers go in implicitly, not out.** `Date.WithYear(2025)` works; `Word(Date.Day)` needs a cast.
6. **Cyclic types wrap, linear types raise.** `December + 1` is January; `TYear` arithmetic outside 1..9999 raises.
7. **Dropping information needs a cast.** `Chrono.TDate(SomeDateTime)` and `Chrono.TTime(SomeDateTime)`.
8. **Names come from `Chrono.Locale`** in members without a `FormatSettings` parameter.
9. **Weekday numbering is fixed**: Sunday = 1 … Saturday = 7. `Chrono.FirstDayOfWeek` only changes which day starts a week.
10. **Several operations deliberately do not compile**: `Date + OtherDate`, `Date + Time`, `Date + DateTime`, `Count := Date`, `Text := Date`, `TTime + TTime`. `Tests/CompileFail.dpr` verifies this.

## 6. RTL compatibility: summary

Each page has its own detailed *RTL compatibility rules* section. The essentials are:

| Topic | Rule | Details |
|---|---|---|
| Units | Only `System.SysUtils`, `System.Variants` (and `System.SysConst`, `Winapi.Windows`/`Posix.*`) are used. No `System.Classes`, no generic collections. | [Dates](Date.md#2-rtl-compatibility-rules) |
| Name clashes | Qualify Chrono types with `Chrono.`; never `with Chrono do`. | [Dates](Date.md#2-rtl-compatibility-rules) |
| To the RTL | `TDate`, `TTime`, `TDateTime` convert **implicitly** to `System.TDateTime` and `TTimeStamp`, but only for value and `const` parameters. | [Dates](Date.md#2-rtl-compatibility-rules), [Times](Time.md#2-rtl-compatibility-rules) |
| From the RTL | `System.TDateTime` → `TDate`/`TTime` is **explicit** (information is dropped); → `TDateTime` is implicit. In a cast write `Chrono.TDate(Now())` with parentheses. | [Times](Time.md#2-rtl-compatibility-rules) |
| Variants | Assigning to `Variant` gives `varDate`. No `Variant` → `Chrono.TDateTime` operator (compiler bug); go through `System.TDateTime`. | [Times](Time.md#2-rtl-compatibility-rules) |
| Formats and parsing | `ToString`, `Format`, `Parse`, `TryParse` call the RTL and use the global `FormatSettings` for separators and formats. Parsing does not understand `Chrono.Locale` names. | [Internationalization](Internationalization.md#7-which-members-use-the-locale-and-which-use-formatsettings) |
| Messages | Chrono's value errors use `Chrono.Locale`; `ISO`/`MIME` setters and `TISOWeek.Create` use RTL resource strings. | [Internationalization](Internationalization.md#10-error-messages) |
| Weekdays | Numbering equals `DayOfWeek` (Sunday = 1), not `DayOfTheWeek` (Monday = 1). | [Dates](Date.md#2-rtl-compatibility-rules) |
| Durations | `TDuration` and `TPeriod` have no conversion to `Double`, `TTimeSpan` or `System.TDateTime`. Use `TotalDays` and friends. | [Periods and durations](PeriodsAndDurations.md#7-rtl-compatibility-rules) |
| Calendars | `TBasicCalendar` is a `TInterfacedObject`: never `Free` it after assigning it to an interface. `TDateFlags` imitates `TDictionary` but is not one. | [Calendar](Calendar.md#2-rtl-compatibility-rules) |
| Locale | `TLocale.Apply` fills a **copy** of `FormatSettings`; the global one is never modified. The lookup function has the `TFunc<string, string>` signature, without `const`. | [Internationalization](Internationalization.md#2-rtl-compatibility-rules) |
| Helpers | Only one record helper per type is visible at a time; your own helper hides Chrono's. | each page |
| Threads | Values are plain records. `Chrono.Locale` and `Chrono.FirstDayOfWeek` are shared class variables: assign them at startup. | each page |

## 7. Index of types

| Type | Kind | Page |
|---|---|---|
| `Chrono.TDate` | record | [Dates](Date.md#12-tdate) |
| `Chrono.TDate.TSequence` (`TDates`) | record | [Dates](Date.md#13-date-sequences) |
| `Chrono.TDateTime` | record | [Times](Time.md#4-tdatetime) |
| `Chrono.TDatePart` | enumeration | [Periods and durations](PeriodsAndDurations.md#2-tdatepart-and-ttimepart) |
| `Chrono.TDateFlags` | class | [Calendar](Calendar.md#5-tdateflags) |
| `Chrono.TDay` | record | [Dates](Date.md#6-tday) |
| `Chrono.TDayOfMonth` | record | [Dates](Date.md#10-tdayofmonth) |
| `Chrono.TDuration` | record | [Periods and durations](PeriodsAndDurations.md#4-tduration) |
| `Chrono.TBasicCalendar` | class | [Calendar](Calendar.md#4-tbasiccalendar) |
| `Chrono.ICalendarProvider` | interface | [Calendar](Calendar.md#3-icalendarprovider) |
| `Chrono.TISOWeek` | record | [Dates](Date.md#11-tisoweek) |
| `Chrono.TLocale` | class | [Internationalization](Internationalization.md#3-chronotlocale) |
| `Chrono.TMonth` | record | [Dates](Date.md#5-tmonth) |
| `Chrono.TMonthOfYear` | record | [Dates](Date.md#8-tmonthofyear) |
| `Chrono.TPeriod` | record | [Periods and durations](PeriodsAndDurations.md#5-tperiod) |
| `Chrono.TQuarter` (`TQuarters`) | record | [Dates](Date.md#4-tquarter) |
| `Chrono.TQuarterOfYear` | record | [Dates](Date.md#9-tquarterofyear) |
| `Chrono.TTime` | record | [Times](Time.md#3-ttime) |
| `Chrono.TTimePart` | enumeration | [Periods and durations](PeriodsAndDurations.md#2-tdatepart-and-ttimepart) |
| `Chrono.TTimeZone` | record | [Times](Time.md#5-ttimezone) |
| `Chrono.TUnitCount<Tag>`, `TYears`, `TMonths`, `TDays`, `THours`, `TMinutes`, `TSeconds`, `TMilliseconds` | generic record and aliases | [Periods and durations](PeriodsAndDurations.md#3-tunitcount-and-the-named-counts) |
| `Chrono.TWeek` | record | [Dates](Date.md#7-tweekday-and-tweek) |
| `Chrono.TWeekday` | record | [Dates](Date.md#7-tweekday-and-tweek) |
| `Chrono.TYear` | record | [Dates](Date.md#3-tyear) |
| `TMonthNum`, `TWeekdayNum`, `TQuarterNum`, `TMonthDay`, `TDayOfYear`, `TTimeZoneBias`, `TSetOfWeekdays` | subrange and set types | [Dates](Date.md#14-members-of-the-chrono-namespace-record-that-concern-dates), [Times](Time.md#5-ttimezone) |
| `TChronoDate` | alias of `Chrono.TDate` | [Dates](Date.md#2-rtl-compatibility-rules) |

Record helpers (`TYearHelper`, `TQuarterHelper`, `TQuarterSequenceHelper`, `TQuarterOfYearHelper`, `TMonthHelper`, `TMonthOfYearHelper`, `TDayOfMonthHelper`, `TDateSequenceHelper`, `TDateISOWeekHelper`, `TDatePartHelper`, `TTimePartHelper`, `TDurationHelper`, `TPeriodHelper`) are described under the types they extend.

## 8. Index of members of the `Chrono` record

| Member | Description | Page |
|---|---|---|
| `Chrono.Today` | Current date. | [Dates](Date.md#14-members-of-the-chrono-namespace-record-that-concern-dates) |
| `Chrono.Time` | Current time of day. | [Times](Time.md#7-members-of-the-chrono-namespace-record-that-concern-time) |
| `Chrono.Now` | Current local date and time. | [Times](Time.md#7-members-of-the-chrono-namespace-record-that-concern-time) |
| `Chrono.FirstDayOfWeek` | Default first day of the week. | [Dates](Date.md#14-members-of-the-chrono-namespace-record-that-concern-dates) |
| `Chrono.Weekday(Day [, First])` | Weekday at a position of a week. | [Dates](Date.md#14-members-of-the-chrono-namespace-record-that-concern-dates) |
| `Chrono.WeekDays [(First)]` | The seven weekdays. | [Dates](Date.md#7-tweekday-and-tweek) |
| `Chrono.AddWorkingDays` | Move by working days. | [Calendar](Calendar.md#7-chronoaddworkingdays-and-chronocountworkingdays) |
| `Chrono.CountWorkingDays` | Count working days in a range. | [Calendar](Calendar.md#7-chronoaddworkingdays-and-chronocountworkingdays) |
| `Chrono.Locale` | Current locale. | [Internationalization](Internationalization.md#5-chronolocale) |
| `Chrono.January` … `Chrono.December` | Month constants. | [Dates](Date.md#5-tmonth) |
| `Chrono.Sunday` … `Chrono.Saturday` | Weekday constants. | [Dates](Date.md#7-tweekday-and-tweek) |
| `Chrono.Quarter1` … `Chrono.Quarter4` | Quarter constants. | [Dates](Date.md#4-tquarter) |

Unit-level routines (outside the record): `DefaultCalendar`, `SetDefaultCalendar` — [Calendar](Calendar.md#6-the-default-calendar).
