# Dates

[Reference home](README.md) · **Dates** · [Times](Time.md) · [Periods and durations](PeriodsAndDurations.md) · [Calendar](Calendar.md) · [Internationalization](Internationalization.md)

This page describes everything that identifies a *day*: the date itself (`Chrono.TDate`), its components (year, quarter, month, day of the month, weekday), the composite values built from them (month of a year, quarter of a year, day of a month, ISO week), and the iteration helpers that produce sequences of dates.

## Contents

1. [Concepts](#1-concepts)
2. [RTL compatibility rules](#2-rtl-compatibility-rules)
3. [`TYear`](#3-tyear)
4. [`TQuarter`](#4-tquarter)
5. [`TMonth`](#5-tmonth)
6. [`TDay`](#6-tday)
7. [`TWeekday` and `TWeek`](#7-tweekday-and-tweek)
8. [`TMonthOfYear`](#8-tmonthofyear)
9. [`TQuarterOfYear`](#9-tquarterofyear)
10. [`TDayOfMonth`](#10-tdayofmonth)
11. [`TISOWeek`](#11-tisoweek)
12. [`TDate`](#12-tdate)
13. [Date sequences](#13-date-sequences)
14. [Members of the `Chrono` namespace record that concern dates](#14-members-of-the-chrono-namespace-record-that-concern-dates)
15. [Index of this page](#15-index-of-this-page)

---

## 1. Concepts

**Namespace.** Every type lives inside the record `Chrono` (declared in the unit `ChronoTypes`). Write `Chrono.TDate`, `Chrono.January`, `Chrono.Monday`. Constants of the component types (`Chrono.January` … `Chrono.December`, `Chrono.Sunday` … `Chrono.Saturday`, `Chrono.Quarter1` … `Chrono.Quarter4`) are declared in the same record.

**Range.** Supported years are 1 to 9999 (`Chrono.MinYear`, `Chrono.MaxYear` are private). The calendar is the proleptic Gregorian one. The first valid date is 0001-01-01, the last is 9999-12-31.

**Day numbers.** `TDate` stores a day number on the scale of `TTimeStamp.Date`: day `1` is 0001-01-01 and the largest valid value, `3652059`, is 9999-12-31. Day `0` is `TDate.Zero`, the value of an uninitialized `TDate`. It is *not* a real date: it decodes as 0000-12-31 and is not equal to `System.TDateTime(0)` (1899-12-30).

**Component types share one design.** `TYear`, `TQuarter`, `TMonth`, `TDay` and `TWeekday` follow the same rules:

| Rule | Meaning |
|---|---|
| Numbers go in implicitly | `Date.WithYear(2025)`, `if Date.Month = 12 then …`. The number is validated; an out-of-range value raises `EConvertError`. |
| Numbers do not come out implicitly | Use a cast: `Word(Date.Day)`, `Integer(Date.Month)`. A day therefore cannot be passed where a month is expected. |
| String casts | `string(Value)` formats, `TMonth('March')` parses. Numeric types use `IntToStr`/`StrToInt`; month and weekday use the names of `Chrono.Locale`. |
| Arithmetic | `TMonth`, `TQuarter` and `TWeekday` **wrap** (`December + 1` is January). `TYear` and `TDay` raise `EConvertError` when the result leaves the valid range. |
| Zero value | A freshly declared component record holds `0`, which is invalid. Assign it before use. Most operators do not re-validate their operands. |

**Week start.** Weekday *numbering* is fixed (Sunday = 1 … Saturday = 7, as `System.SysUtils.DayOfWeek`). The *first day of the week* used by `StartOfWeek`, `EndOfWeek`, `Chrono.WeekDays` and `TWeekday.Day` comes from the class variable `Chrono.FirstDayOfWeek` unless a method takes an explicit argument. ISO weeks always start on Monday.

---

## 2. RTL compatibility rules

> This section collects every rule on this page that concerns the Delphi RTL (`System.SysUtils`, `System.Variants`, `System.DateUtils`, `System.Classes`, `Data.DB`). The same section exists on every page of the reference; each lists the rules relevant to its types.

**Units used.** `ChronoTypes` uses only `System.SysUtils` and `System.Variants` in its interface (plus `Winapi.Windows` on Windows and `Posix.SysTypes`, `Posix.Time`, `Posix.SysTime` on POSIX) and `System.SysConst` in its implementation. It does not use `System.Classes`, `System.Generics.Collections` or `System.DateUtils`.

**Name clashes.** `System.TDate`, `System.TTime` and `System.TDateTime` still exist. Chrono's types are reachable only as `Chrono.TDate`, `Chrono.TTime`, `Chrono.TDateTime`. An unqualified `TDate` in your code is the RTL type. The unit-level alias `TChronoDate = Chrono.TDate` is provided as a convenience. Do not use `with Chrono do`, which hides RTL names such as `Now` and `Time`.

**Conversions to the RTL are implicit and lossless.**

| From | To | Notes |
|---|---|---|
| `Chrono.TDate` | `System.TDateTime` | Day number minus `DateDelta`. Time part is zero. |
| `Chrono.TDate` | `System.TTimeStamp` | `Date` = day number, `Time` = 0. |

Implicit operators take effect only for **value and `const` parameters**. They do not apply to `var`/`out` parameters or to generic constraints. So `FormatDateTime('yyyy', Date)`, `DayOfWeek(Date)`, `DecodeDate(Date, Y, M, D)`, `DateUtils.WeekOfTheYear(Date)` and `TField.AsDateTime := Date` compile (the date is a value parameter), but a routine with a `var` or `out` parameter of type `System.TDateTime` cannot receive a `TDate` variable.

**Conversions from the RTL are explicit** because they may drop information:

```pascal
D := Chrono.TDate(SomeSystemDateTime);   // time part is discarded
D := Chrono.TDate(Now());                // parentheses are required in a cast
D := Chrono.TDate.Create(Now);           // or use the constructor, or Chrono.Today
D := Chrono.TDate(SomeStamp);            // from TTimeStamp: range-checked
D := Chrono.TDate(SomeVariant);          // via VarToDateTime (RTL)
```

In a cast, Delphi does not call a function that is named without parentheses, so `Chrono.TDate(Now)` would try to cast the function itself.

**`Zero` and the RTL.** Do not pass `TDate.Zero` to RTL routines. Its `System.TDateTime` value is −693594, which is outside the range the RTL decodes (`DateDelta` = 693594, so 0000-12-31).

**Weekday numbering matches `DayOfWeek`, not `DayOfTheWeek`.** `Chrono.TWeekday` uses Sunday = 1 … Saturday = 7, as `System.SysUtils.DayOfWeek`. `System.DateUtils.DayOfTheWeek` uses ISO numbering (Monday = 1). Convert with `Weekday.DayOfWeek[Chrono.Monday]` when you need ISO positions.

**RTL routines that parse or format dates use the global `FormatSettings`.** These members call RTL functions and therefore depend on `System.SysUtils.FormatSettings` (date separator, `ShortDateFormat`, two-digit-year window, …): `TDate.Parse`, `TryParse`, `Explicit(string)`, `TDate.ToString`, `Format`. Only the *names* of months and weekdays are replaced by those of `Chrono.Locale`, see [Internationalization](Internationalization.md#7-which-members-use-the-locale-and-which-use-formatsettings). Parsing is **not** locale-aware: month names written in a `Chrono.Locale` language are not understood by `TDate.Parse`.

**Exception classes and messages.**

- All value errors are `EConvertError`, as in `System.SysUtils`.
- Messages produced by Chrono's own checks (invalid year, month, day, date range, …) are formatted from `Chrono.Locale`.
- Messages produced by `ISO` setters and by `TISOWeek.Create` use the RTL resource strings (`SInvalidDate`), so they follow the RTL resource language, not `Chrono.Locale`.
- `Parse` and `Explicit(string)` raise whatever the RTL raises (`EConvertError` from `StrToDate`).
- `Explicit(Variant)` may raise RTL variant exceptions (`EVariantError`) before Chrono sees the value.

**Variants.** Assigning a `TDate` to a `Variant` or to `TField.Value` gives a `varDate` value and needs no cast (`V := Date` goes through `System.TDateTime`; `Variant(Date)` does the same explicitly). Reading back is explicit: `Chrono.TDate(V)`. `VarToDateTime` accepts strings as well, parsed with the global `FormatSettings`.

**Data access.** `TField.AsDateTime := Date` and `Query.ParamByName('d').AsDate := Date` work through the implicit operator. Reading a field into a `TDate` needs `Chrono.TDate(Field.AsDateTime)`.

**Record helpers.** `TYear`, `TQuarter`, `TMonth`, `TMonthOfYear`, `TQuarterOfYear`, `TDayOfMonth`, `TDate` and the sequence types get extra members from helpers declared in `ChronoTypes`. Delphi allows only **one** record helper per type in scope: if your code declares its own helper for one of these types, it hides Chrono's helper members (`First`, `Last`, `Dates`, `Each`, `Months`, `TryAtYear`, `ISOWeek`, …). All helper members are documented under their type below.

**Threads.** Date values are plain records and are thread-safe to copy and read. `Chrono.FirstDayOfWeek` and `Chrono.Locale` are class variables shared by all threads; assign them at program start.

---

## 3. `TYear`

A calendar year, 1..9999. Stored as a `Word`. Pointer type: `PYear`.

### Interface

```pascal
TYear = record
  class function Current: TYear; static;
  function  IsLeap: Boolean;
  function  ToString: string;
  function  GetHashCode: Integer;
  // from TYearHelper
  function  First: TDate;
  function  Last: TDate;
  function  Dates: TDate.TSequence;
  function  Months: TMonthOfYear.TSequence;
  function  Quarters: TQuarterOfYear.TSequence;
  // operators
  class operator Implicit(const a: Word): TYear;
  class operator Explicit(const a: TYear): Word;
  class operator Explicit(const a: string): TYear;
  class operator Explicit(const a: TYear): string;
  class operator Add(const a: TYear; const b: Word): TYear;
  class operator Subtract(const a: TYear; const b: Word): TYear;
  class operator Subtract(const a, b: TYear): Integer;
  class operator Multiply(const a: TYear; const b: Word): TYear;
  class operator IntDivide(const a: TYear; const b: Word): TYear;
  class operator Inc(const a: TYear): TYear;
  class operator Dec(const a: TYear): TYear;
  class operator Equal / NotEqual / GreaterThan / GreaterThanOrEqual / LessThan / LessThanOrEqual (const a, b: TYear): Boolean;
end;
```

### Members

#### `Current`
`class function Current: TYear; static;` — The year of today's system date (local time). Equivalent to `Chrono.TDate.Today.Year`.

#### `IsLeap`
`function IsLeap: Boolean;` — `True` if the year is a leap year of the proleptic Gregorian calendar: divisible by 4 but not by 100, or divisible by 400. Computed with a branch-free multiplication, no table.

#### `ToString`
`function ToString: string;` — The year in decimal digits without padding (`'476'`, `'2024'`).

#### `GetHashCode`
`function GetHashCode: Integer;` — The year number itself. Suitable for use as a key hash.

#### `First`, `Last` *(helper)*
`function First: TDate;` `function Last: TDate;` — January 1 and December 31 of the year.

#### `Dates` *(helper)*
`function Dates: TDate.TSequence;` — A lazy sequence of all dates of the year, from `First` to `Last`, for `for … in` loops. See [Date sequences](#13-date-sequences).

#### `Months` *(helper)*
`function Months: TMonthOfYear.TSequence;` — The twelve `TMonthOfYear` values of the year, January to December.

#### `Quarters` *(helper)*
`function Quarters: TQuarterOfYear.TSequence;` — The four `TQuarterOfYear` values of the year.

### Operators

| Operator | Behavior |
|---|---|
| `Implicit(Word)` | Converts a number to a year. Values outside 1..9999 (including `0`) raise `EConvertError` (`InvalidYear`). |
| `Explicit(TYear): Word` | The year number. |
| `Explicit(string): TYear` / `Explicit(TYear): string` | `StrToInt` and `IntToStr`. A non-numeric string raises the RTL `EConvertError`; an out-of-range number raises `InvalidYear`. |
| `+ Word`, `- Word` | Moves the year. Raises `EConvertError` if the result is outside 1..9999. |
| `Year - Year` | Signed difference in years, `Integer`. |
| `* Word`, `div Word` | Scales the year number; the result is range-checked. `div 0` raises the RTL `EDivByZero`. |
| `Inc`, `Dec` | One year up or down, range-checked. |
| Comparisons | By year number. |

```pascal
Y := Chrono.TYear(2024);
Writeln(Y.IsLeap);                  // TRUE
Writeln(Word(Y + 1));               // 2025
for D in Y.Dates do ...             // 366 dates
```

---

## 4. `TQuarter`

A quarter of the year, 1..4, not bound to a year. Pointer type: `PQuarter`. Constants: `Chrono.Quarter1`, `Quarter2`, `Quarter3`, `Quarter4`. Alias: `TQuarters = TQuarter.TSequence`.

### Interface

```pascal
TQuarter = record
  const Roman:   array[TQuarterNum] of string;   // 'I'..'IV'
  const Arabic:  array[TQuarterNum] of string;   // '1'..'4'
  const Unicode: array[TQuarterNum] of string;   // U+2160..U+2163
  type  TSequence = record  Count: Integer;  GetEnumerator;  Create(First, Last) end;
  class function Range(const First, Last: TQuarter): TSequence; static;
  procedure Parse(const Value: string);
  function  TryParse(const Value: string): Boolean;
  // from TQuarterHelper
  const Each: array[1..4] of TQuarter;
  function  First: TMonth;
  function  Last: TMonth;
  function  Dates(const Year: TYear): TDate.TSequence;
  function  Months: TMonth.TSequence;
  // operators: Add/Subtract(Word), Subtract(a, b): Integer,
  //   Implicit/Explicit with Word and TQuarterNum, Explicit with string, six comparisons
end;

// TQuarterSequenceHelper — extra members of TQuarter.TSequence
function First: TQuarter;
function Last: TQuarter;
function Months: TMonth.TSequence;
```

### Members

#### `Roman`, `Arabic`, `Unicode`
Constant arrays indexed by quarter number. `Roman` is what `string(Quarter)` returns. All three forms are accepted by `Parse`.

#### `Range`
`class function Range(const First, Last: TQuarter): TSequence; static;` — The quarters from `First` to `Last` inclusive, as a lazy sequence. If `Last < First` the sequence is empty (`Count = 0`). Quarters do not wrap in a range.

#### `Parse` / `TryParse`
`procedure Parse(const Value: string);` `function TryParse(const Value: string): Boolean;` — Accepts exactly `I`, `II`, `III`, `IV`, `1`..`4` or the Unicode numerals `Ⅰ`..`Ⅳ`. The match is exact and case-sensitive; it does not depend on `Chrono.Locale` or `FormatSettings`. `Parse` raises `EConvertError` (`InvalidQuarter`, argument: the text); `TryParse` leaves the value unchanged and returns `False`.

#### `Each` *(helper)*
A constant array of the four quarters, for `for Q in Chrono.TQuarter.Each do`.

#### `First`, `Last` *(helper)*
`function First: TMonth;` `function Last: TMonth;` — The first and last month of the quarter (Q1 → January/March, Q2 → April/June, Q3 → July/September, Q4 → October/December). The sequence helper's `First` and `Last` return the first and last *quarter* of a `TQuarters` range instead.

#### `Dates` *(helper)*
`function Dates(const Year: TYear): TDate.TSequence;` — All dates of this quarter in the given year, from the first day of its first month to the last day of its last month.

#### `Months` *(helper)*
`function Months: TMonth.TSequence;` — The three months of the quarter. On a `TQuarters` range, the months of all quarters in it (empty when the range is empty).

### Operators

| Operator | Behavior |
|---|---|
| `Implicit(Word)`, `Implicit(TQuarterNum)` | Number to quarter; raises `EConvertError` (`InvalidQuarterNumber`) outside 1..4. |
| `Explicit(TQuarter): Word` / `TQuarterNum` | The quarter number. |
| `Explicit(string): TQuarter` | Same as `Parse`. |
| `Explicit(TQuarter): string` | The Roman numeral. |
| `Quarter + Word`, `Quarter - Word` | Wrap around the year: `Quarter4 + 1` is `Quarter1`, `Quarter1 - 1` is `Quarter4`. |
| `Quarter - Quarter` | Signed difference of numbers, `-3..3`. |
| Comparisons | By number. |

---

## 5. `TMonth`

A month of the year, 1..12, not bound to a year. Pointer type: `PMonth`. Constants: `Chrono.January` … `Chrono.December`.

### Interface

```pascal
TMonth = record
  type TSequence = record  Count: Integer;  GetEnumerator;  Create(First, Last) end;
  function  ToString: string; overload;
  function  ToString(const FormatSettings: TFormatSettings): string; overload;
  function  ToString(Short: Boolean): string; overload;
  function  ToString(Short: Boolean; const FormatSettings: TFormatSettings): string; overload;
  function  Days(const Year: TYear): TDays;
  procedure Parse(const Value: string); overload;
  procedure Parse(const Value: string; const FormatSettings: TFormatSettings); overload;
  function  TryParse(const Value: string): Boolean; overload;
  function  TryParse(const Value: string; const FormatSettings: TFormatSettings): Boolean; overload;
  // from TMonthHelper
  const Each: array[1..12] of TMonth;
  function  First(const Year: TYear): TDate;
  function  Last(const Year: TYear): TDate;
  function  Sequence(const Year: TYear): TDate.TSequence;
  // operators: Add/Subtract(Word), Subtract(a, b): Integer, Implicit(Word),
  //   Explicit to Word, TMonthNum, string; Explicit from string; six comparisons
end;
```

### Members

#### `ToString`
`ToString` — The full name of the month in `Chrono.Locale` (`'October'`, `'Октябрь'`). `ToString(Short)` returns the short name when `Short` is `True`. The overloads with `FormatSettings` return `LongMonthNames[n]` / `ShortMonthNames[n]` of that record unchanged. The name is the standalone (nominative) form; the genitive form only appears inside `TDate.Format`.

#### `Days`
`function Days(const Year: TYear): TDays;` — The number of days in this month in the given year: 28 or 29 for February, 30 or 31 for the others. Returns the named count `TDays`; use `.Value` for the number. Raises `EConvertError` if the `TMonth` is uninitialized.

#### `Parse` / `TryParse`
Recognizes, case-insensitively (`AnsiSameText`), the full, genitive and short month names of `Chrono.Locale`. The overloads with `FormatSettings` recognize only `LongMonthNames` and `ShortMonthNames` of that record. Digits are not parsed. `Parse` raises `EConvertError` (`InvalidMonthName`); `TryParse` returns `False` and leaves the value unchanged.

#### `Each` *(helper)*
Constant array of the twelve months.

#### `First`, `Last` *(helper)*
`function First(const Year: TYear): TDate;` `function Last(const Year: TYear): TDate;` — The first and last date of this month in the year.

#### `Sequence` *(helper)*
`function Sequence(const Year: TYear): TDate.TSequence;` — Every date of this month in the year.

#### `TSequence`
`TMonth.TSequence.Create(First, Last)` builds the months `First..Last` inclusive; reversed bounds give an empty sequence. `Count` is the number of months; the sequence is enumerated with `for … in`. It does not wrap past December.

### Operators

| Operator | Behavior |
|---|---|
| `Implicit(Word)` | Number to month; raises `InvalidMonth` outside 1..12. |
| `Explicit(TMonth): Word` / `TMonthNum` | The month number. |
| `Explicit(string): TMonth` | Same as `Parse` (locale names). |
| `Explicit(TMonth): string` | The full name in `Chrono.Locale`. |
| `Month + Word`, `Month - Word` | Wraps: `December + 1` is January, `January - 1` is December. |
| `Month - Month` | Signed difference of numbers, `-11..11`. |
| Comparisons | By number. |

---

## 6. `TDay`

A day of the month, 1..31, not bound to a month or year. Pointer type: `PDay`. Whether the day exists in a particular month is checked when it is combined into a date.

### Interface

```pascal
TDay = record
  function ToString: string;
  function GetHashCode: Integer;
  // operators
  class operator Implicit(const a: Word): TDay;
  class operator Explicit(const a: TDay): Word;
  class operator Explicit(const a: string): TDay;
  class operator Explicit(const a: TDay): string;
  class operator Add(const a: TDay; const b: Word): TDay;
  class operator Subtract(const a, b: TDay): Integer;
  class operator Subtract(const a: TDay; const b: Word): TDay;
  class operator Multiply(const a: TDay; const b: Word): TDay;
  class operator IntDivide(const a: TDay; const b: Word): TDay;
  class operator Inc / Dec (const a: TDay): TDay;
  class operator Equal / NotEqual / GreaterThan / GreaterThanOrEqual / LessThan / LessThanOrEqual;
end;
```

### Members

#### `ToString`
The day in decimal digits (`'7'`, `'31'`), without padding.

#### `GetHashCode`
The day number.

### Operators

| Operator | Behavior |
|---|---|
| `Implicit(Word)` | Raises `InvalidDay` outside 1..31. |
| `Explicit` to `Word` / `string`, from `string` | Number and `IntToStr`/`StrToInt` (the latter raises the RTL `EConvertError` for non-numeric text, `InvalidDay` for out-of-range numbers). |
| `+`, `-`, `*`, `div` with `Word` | Result is range-checked against 1..31 (`InvalidDay`); there is no wrapping. `div 0` raises the RTL `EDivByZero`. |
| `Day - Day` | Signed difference, `Integer`. |
| `Inc`, `Dec` | Range-checked. |
| Comparisons | By number. |

---

## 7. `TWeekday` and `TWeek`

### 7.1 `TWeekday`

A day of the week. The stored value is always numbered **Sunday = 1 … Saturday = 7**, whatever the locale or `Chrono.FirstDayOfWeek`. Pointer type: `PWeekday`. Constants: `Chrono.Sunday`, `Monday`, `Tuesday`, `Wednesday`, `Thursday`, `Friday`, `Saturday`. Set type: `TSetOfWeekdays = set of TWeekdayNum`.

#### Interface

```pascal
TWeekday = record
  function  ToString: string; overload;
  function  ToString(const FormatSettings: TFormatSettings): string; overload;
  function  LongName: string; overload;
  function  LongName(const FormatSettings: TFormatSettings): string; overload;
  function  ShortName: string; overload;
  function  ShortName(const FormatSettings: TFormatSettings): string; overload;
  procedure Parse(const Value: string); overload;
  procedure Parse(const Value: string; const FormatSettings: TFormatSettings); overload;
  function  TryParse(const Value: string): Boolean; overload;
  function  TryParse(const Value: string; const FormatSettings: TFormatSettings): Boolean; overload;
  function  GetHashCode: Integer;
  property  DayOfWeek[const FirstDayOfWeek: TWeekday]: TWeekdayNum read write;
  property  Day: TWeekdayNum read write;
  // operators
  class operator Add(const a: TWeekday; b: Word): TWeekday;
  class operator Subtract(const a, b: TWeekday): Integer;
  class operator Subtract(const a: TWeekday; const b: Word): TWeekday;
  class operator Implicit(const a: Word): TWeekday;
  class operator Implicit(const a: TWeekdayNum): TWeekday;
  class operator Explicit(const a: TWeekday): Word;
  class operator Explicit(const a: TWeekday): TWeekdayNum;
  class operator Explicit(const a: TWeekday): string;
  class operator Explicit(const a: string): TWeekday;
  class operator Equal / NotEqual / GreaterThan / GreaterThanOrEqual / LessThan / LessThanOrEqual;
end;
```

#### Members

**`ToString`, `LongName`** — The full weekday name in `Chrono.Locale`. With a `FormatSettings` argument: `LongDayNames[n]` of that record. `ToString` and `LongName` are equivalent.

**`ShortName`** — The short name in `Chrono.Locale`; with `FormatSettings`: `ShortDayNames[n]`.

**`Parse`, `TryParse`** — Recognizes a full or short weekday name, case-insensitively (`AnsiSameText`). Without `FormatSettings` the names of `Chrono.Locale` are compared; with it, `LongDayNames` and `ShortDayNames`. `Parse` raises `EConvertError` (`InvalidWeekdayName`); `TryParse` returns `False` and leaves the value unchanged.

**`GetHashCode`** — The weekday number.

**`DayOfWeek[FirstDayOfWeek]`** — The position (1..7) of this weekday in a week that starts on `FirstDayOfWeek`. Reading: `Monday.DayOfWeek[Monday] = 1`, `Monday.DayOfWeek[Sunday] = 2`. Writing assigns the weekday that sits at the given position: `D.DayOfWeek[Monday] := 7` makes `D` a Sunday.

**`Day`** — The same, using the global `Chrono.FirstDayOfWeek`. The value changes when `Chrono.FirstDayOfWeek` changes, so do not cache it. Writing assigns the weekday at that position.

Do not confuse `Day` and `DayOfWeek[…]` (a position relative to a week start) with the stored number (`Word(Weekday)`, always Sunday-based).

#### Operators

| Operator | Behavior |
|---|---|
| `Weekday + Word`, `Weekday - Word` | Wrap around the week: `Saturday + 1` is `Sunday`, `Sunday - 1` is `Saturday`. Arithmetic uses the fixed numbering, so `Monday + 1 = Tuesday` regardless of `FirstDayOfWeek`. |
| `Weekday - Weekday` | Signed difference of numbers, `-6..6`. |
| `Implicit(Word)`, `Implicit(TWeekdayNum)` | Number to weekday; raises `EConvertError` (`InvalidWeekday`) outside 1..7. |
| `Explicit` to `Word`, `TWeekdayNum` | The Sunday-based number. |
| `Explicit(string)` both ways | `string(Weekday)` is `ToString`; `TWeekday('Monday')` is `Parse`. |
| Comparisons | By the fixed number, so `Sunday < Monday`, regardless of `FirstDayOfWeek`. |

### 7.2 `TWeek`

The seven weekdays in order, starting from a chosen first day. Use it in `for … in` loops. Pointer type: `PWeek`.

```pascal
TWeek = record
  constructor Create(const FirstDayOfWeek: TWeekday);
  function  GetEnumerator: TEnumerator;
  property  FirstDayOfWeek: TWeekday read;
  property  DayOfWeek[const Index: TWeekdayNum]: TWeekday read; default;
end;
```

**`Create(FirstDayOfWeek)`** — A week starting on the given day. A default-initialized `TWeek` has an invalid first day; always construct it or use `Chrono.WeekDays`.

**`GetEnumerator`** — Enumerates seven `TWeekday` values, first day first. The enumerator is a small object that the `for … in` statement frees.

**`FirstDayOfWeek`** — The day the week starts on.

**`DayOfWeek[Index]`** — The weekday at position `Index` (1..7); it is the default property, so `Week[1]` is the first day.

Factories (members of `Chrono`):

```pascal
class function WeekDays(const FirstDayOfWeek: TWeekday): TWeek; overload; static;
class function WeekDays: TWeek; overload; static;       // starts on Chrono.FirstDayOfWeek
```

---

## 8. `TMonthOfYear`

A pair *year + month*. Adding or subtracting numbers moves across year boundaries: December 2024 + 1 is January 2025. A result outside years 1..9999 raises `EConvertError`. Pointer type: `PMonthOfYear`.

### Interface

```pascal
TMonthOfYear = record
  type TSequence = record  Count: Integer;  GetEnumerator;  Create(First, Last) end;
  constructor Create(const Date: System.TDateTime); overload;
  constructor Create(const Year: TYear; const Month: TMonth); overload;
  class function Sequence(const First, Last: TMonthOfYear): TSequence; static;
  class function Current: TMonthOfYear; static;
  function  ToString: string;
  function  GetHashCode: Integer;
  property  Year: TYear read write;
  property  Month: TMonth read write;
  property  Days: TDays read;
  // from TMonthOfYearHelper
  function  First: TDate;
  function  Last: TDate;
  function  Dates: TDate.TSequence;
  // operators
  class operator Explicit(const a: TMonthOfYear): TMonth;
  class operator Explicit(const a: TMonthOfYear): TMonthNum;
  class operator Explicit(const a: System.TDateTime): TMonthOfYear;
  class operator Add(const a: TMonthOfYear; b: Word): TMonthOfYear;
  class operator Subtract(const a, b: TMonthOfYear): Integer;
  class operator Subtract(const a: TMonthOfYear; const b: Word): TMonthOfYear;
  class operator Inc / Dec;
  class operator Equal / NotEqual / GreaterThan / GreaterThanOrEqual / LessThan / LessThanOrEqual;
end;
```

### Members

**`Create(Year, Month)`** — Validates both components (`EConvertError` for an uninitialized or invalid one).

**`Create(Date: System.TDateTime)`** — The year and month of the date part. Raises `EConvertError` when the date is outside 0001-01-01..9999-12-31.

**`Current`** — The month of today's date.

**`Sequence(First, Last)`** — A lazy sequence of the months from `First` to `Last`, endpoints included. Reversed bounds yield zero elements. `Count` gives the number of elements.

**`ToString`** — `"<month name> <year>"` with the month name from `Chrono.Locale`: `'February 2024'`.

**`GetHashCode`** — `Year shl 8 + Month`.

**`Year`, `Month`** — Read/write components; each assignment is validated. Assigning `Year` or `Month` does not carry over: it replaces just that component.

**`Days`** — Number of days in this month of this year, as `TDays`.

**`First`, `Last`** *(helper)* — The first and last date of the month.

**`Dates`** *(helper)* — Every date of the month as a lazy sequence.

### Operators

| Operator | Behavior |
|---|---|
| `Explicit(TMonthOfYear): TMonth` / `TMonthNum` | Drops the year; explicit because information is lost. |
| `Explicit(System.TDateTime): TMonthOfYear` | The month of the date part (range-checked). |
| `+ Word`, `- Word`, `Inc`, `Dec` | Move by months across year boundaries; range-checked. |
| `MonthOfYear - MonthOfYear` | Signed number of months between them, `Integer`. |
| Comparisons | By the linear month index (`Year * 12 + Month - 1`), so chronological. |

---

## 9. `TQuarterOfYear`

A pair *year + quarter*; Q4 2024 + 1 is Q1 2025. Same design as `TMonthOfYear`. Pointer type: `PQuarterOfYear`.

### Interface

```pascal
TQuarterOfYear = record
  type TSequence = record  Count: Integer;  GetEnumerator;  Create(First, Last) end;
  constructor Create(const Date: System.TDateTime); overload;
  constructor Create(const Year: TYear; const Quarter: TQuarter); overload;
  class function Sequence(const First, Last: TQuarterOfYear): TSequence; static;
  class function Current: TQuarterOfYear; static;
  property  Year: TYear read write;
  property  Quarter: TQuarter read write;
  // from TQuarterOfYearHelper
  function  First: TMonthOfYear;
  function  Last: TMonthOfYear;
  function  Dates: TDate.TSequence;
  function  Months: TMonthOfYear.TSequence;
  // operators: Explicit(System.TDateTime), Add/Subtract(Word), Subtract(a, b): Integer,
  //   Inc, Dec, six comparisons
end;
```

### Members

**`Create(Year, Quarter)`** — Validates both components. **`Create(Date)`** — The quarter of a `System.TDateTime` date (range-checked).

**`Current`** — The quarter of today's date.

**`Sequence(First, Last)`** — The quarters from `First` to `Last` inclusive; empty if reversed.

**`Year`, `Quarter`** — Read/write, each assignment validated.

**`First`, `Last`** *(helper)* — The first and last *month* (`TMonthOfYear`) of the quarter.

**`Dates`** *(helper)* — All dates of the quarter as a lazy sequence.

**`Months`** *(helper)* — The three months of the quarter as `TMonthOfYear.TSequence`.

### Operators

| Operator | Behavior |
|---|---|
| `Explicit(System.TDateTime)` | Quarter of the date part. |
| `+ Word`, `- Word`, `Inc`, `Dec` | Cross year boundaries; result outside 1..9999 raises `EConvertError`. |
| `QuarterOfYear - QuarterOfYear` | Signed number of quarters between them. |
| Comparisons | Chronological, by the index `Year * 4 + Quarter - 1`. |

---

## 10. `TDayOfMonth`

A recurring *month + day* without a year, such as a birthday. February 29 is allowed. There is no `Year`, so the value does not name a particular date. Resolve it with `TryAtYear`.

### Interface

```pascal
TDayOfMonth = record
  constructor Create(const Month: TMonth; const Day: TDay);
  function  ToString: string;
  function  GetHashCode: Integer;
  property  Month: TMonth read write;
  property  Day: TDay read write;
  // from TDayOfMonthHelper
  function  TryAtYear(const Year: TYear; out Date: TDate): Boolean;
  // operators: Equal, NotEqual, GreaterThan, GreaterThanOrEqual, LessThan, LessThanOrEqual
end;
```

### Members

**`Create(Month, Day)`** — Validates the month, then the day against the longest variant of that month (February has 29). Raises `EConvertError` otherwise.

**`Month`** — Assigning clamps the day to the length of the new month, so changing `31 January` to February gives `29 February`.

**`Day`** — Assigning a day that does not exist in the month (even in a leap year) raises `EConvertError`.

**`ToString`** — `"<day> <month name>"`, for example `'29 February'`.

**`GetHashCode`** — Hash derived from the stored month and day.

**`TryAtYear(Year, out Date): Boolean`** *(helper)* — Resolves the value to a date in `Year`. Returns `False` and assigns `TDate.Zero` when the date does not exist: `TDayOfMonth.Create(2, 29).TryAtYear(2023, D)`.

`TDate.DayOfMonth` returns the `TDayOfMonth` of a date.

### Operators

Comparisons order by month first, then by day.

---

## 11. `TISOWeek`

An ISO 8601 week-numbering year and week (1..52 or 53). Weeks start on Monday; week 1 is the week that contains January 4. A date near New Year can belong to the neighbouring ISO year: 2021-01-01 is in week 53 of ISO year 2020.

### Interface

```pascal
TISOWeek = record
  constructor Create(const Year: TYear; Week: Integer);
  class function FromDate(const Date: TDate): TISOWeek; static;
  function  DateOf(const Day: TWeekday): TDate;
  property  Year: TYear read;
  property  Week: Word read;
  // from TDateISOWeekHelper (a helper of TDate)
  // TDate.ISOWeek: TISOWeek
end;
```

### Members

**`Create(Year, Week)`** — Raises `EConvertError` when `Week` is 0 or greater than the number of weeks in that ISO year (52 or 53). The message uses the RTL resource string `SInvalidDate`.

**`FromDate(Date)`** — The ISO week containing the date. Computed from the Thursday of the date's week. Raises `EConvertError` for dates whose week leaves the supported range.

**`DateOf(Day)`** — The date of the given weekday in this ISO week. Raises `EConvertError` if the result is outside 0001-01-01..9999-12-31 or if `Day` is uninitialized. Weekdays are positioned Monday-first: `DateOf(Chrono.Monday)` is the first day.

**`Year`, `Week`** — Read-only.

**`TDate.ISOWeek`** *(helper)* — `Date.ISOWeek` is the same as `TISOWeek.FromDate(Date)`.

```pascal
Writeln(Chrono.TISOWeek.Create(2020, 53).DateOf(Chrono.Friday).ISO);  // 2021-01-01
```

---

## 12. `TDate`

A calendar date. Pointer type: `PDate`. Alias: `TChronoDate`. Sequence alias: `TDates = TDate.TSequence`.

### Interface

```pascal
TDate = record
  type TSequence = record  Count: Integer;  GetEnumerator;  Create(First, Last) end;

  // construction
  constructor Create(const Date: TDate); overload;
  constructor Create(const Date: System.TDateTime); overload;
  constructor Create(const Year: TYear; const Month: TMonth; const Day: TDay); overload;
  constructor Create(const Year, Month, Day: Integer); overload;
  class function IsValid(const Year, Month, Day: Integer): Boolean; static;
  class function TryCreate(const Year, Month, Day: Integer; out Date: TDate): Boolean; static;
  class function Today: TDate; static;
  class function Zero: TDate; static;
  class function Range(const First, Last: TDate): TArray<TDate>; static;
  class function Sequence(const First, Last: TDate): TSequence; static;

  // components
  property  Year: TYear read write;
  property  Quarter: TQuarter read;
  property  Month: TMonth read write;
  property  Day: TDay read write;
  property  DayOfYear: TDayOfYear read write;
  property  DayOfMonth: TDayOfMonth read;
  property  MonthOfYear: TMonthOfYear read write;
  property  QuarterOfYear: TQuarterOfYear read;
  property  Weekday: TWeekday read write;
  property  ISO: string read write;
  procedure Encode(const Year, Month, Day: Integer); overload;
  procedure Encode(const Year, Month: Integer); overload;
  procedure Encode(const Year: Integer); overload;
  procedure Encode(const Year: TYear; const Month: TMonth; const Day: TDay); overload;
  procedure Decode(var Year, Month, Day: Word); overload;
  procedure Decode(var Year, Month: Word); overload;
  procedure Decode(var Year: Word); overload;
  procedure Decode(var Year: TYear; var Month: TMonth; var Day: TDay); overload;

  // text
  function  ToString: string; overload;
  function  ToString(const FormatSettings: TFormatSettings): string; overload;
  function  Format(const Format: string): string; overload;
  function  Format(const Format: string; const FormatSettings: TFormatSettings): string; overload;
  procedure Parse(const Value: string); overload;
  procedure Parse(const Value: string; const FormatSettings: TFormatSettings); overload;
  function  TryParse(const Value: string): Boolean; overload;
  function  TryParse(const Value: string; const FormatSettings: TFormatSettings): Boolean; overload;
  function  TryParseISO(const Value: string): Boolean;

  // navigation and arithmetic
  function  StartOfWeek: TDate; overload;
  function  StartOfWeek(const FirstDayOfWeek: TWeekday): TDate; overload;
  function  EndOfWeek: TDate; overload;
  function  EndOfWeek(const FirstDayOfWeek: TWeekday): TDate; overload;
  function  WithYear(const Value: TYear): TDate;
  function  WithMonth(const Value: TMonth): TDate;
  function  WithDay(const Value: TDay): TDate;
  function  NextWeekday(const Day: TWeekday): TDate;
  function  PreviousWeekday(const Day: TWeekday): TDate;
  function  Plus(const Period: TPeriod): TDate; overload;
  function  Plus(const Days: Integer): TDate; overload;
  function  Minus(const Period: TPeriod): TDate; overload;
  function  Minus(const Days: Integer): TDate; overload;

  // from TDateISOWeekHelper
  function  ISOWeek: TISOWeek;

  // operators: see the table below
end;
```

### Construction

**`Create(Year, Month, Day: Integer)`** and **`Create(Year: TYear; Month: TMonth; Day: TDay)`** — Build a date from components. Raises `EConvertError` (`InvalidDate`) when the components do not form a date in 0001-01-01..9999-12-31. The typed overload makes argument mix-ups (day passed as month) a compile error.

**`Create(Date: TDate)`** — Copy.

**`Create(Date: System.TDateTime)`** — The date part (time truncated toward zero). Raises `EConvertError` (`DateRange`) outside the supported range.

**`IsValid(Year, Month, Day): Boolean`** — `True` if the numbers form a real date. Never raises.

**`TryCreate(Year, Month, Day; out Date): Boolean`** — Builds a date without raising. On failure it returns `False` and sets `Date` to `TDate.Zero`.

**`Today`** — The current date in the system's local time zone. (`Chrono.Today` is the same.)

**`Zero`** — The value of an uninitialized `TDate` (day number 0). Not a real date; decodes as 0000-12-31; `ISO` prints `0000-12-31`.

**`Range(First, Last): TArray<TDate>`** — A materialized array of all dates from `First` to `Last` inclusive. Empty if `Last < First`. For large ranges prefer `Sequence`.

**`Sequence(First, Last): TSequence`** — A lazy, allocation-free description of the same range, used by `for … in`.

### Component properties

**`Year: TYear`** — Read/write. Writing keeps month and day; February 29 becomes February 28 when the new year is not a leap year.

**`Month: TMonth`** — Read/write. Writing keeps the year and clamps the day to the length of the new month (January 31 → February 29/28).

**`Day: TDay`** — Read/write. Writing a day that does not exist in the current month raises `EConvertError`: there is no sensible value to clamp to.

**`DayOfYear: TDayOfYear`** — Ordinal day (1..366). Writing 366 in a non-leap year raises `EConvertError` (`InvalidDayOfYear`).

**`Quarter: TQuarter`** — The quarter (read-only). **`QuarterOfYear: TQuarterOfYear`** — Year and quarter (read-only).

**`MonthOfYear: TMonthOfYear`** — Read/write. Writing replaces year and month together and clamps the day in the target month.

**`DayOfMonth: TDayOfMonth`** — The month/day pair without the year (read-only).

**`Weekday: TWeekday`** — The weekday (Sunday = 1). Writing moves the date to that weekday **within its week**, where the week starts on `Chrono.FirstDayOfWeek` — the same week `StartOfWeek` returns. It can therefore move the date backwards or forwards by up to six days.

**`ISO: string`** — `YYYY-MM-DD` with ASCII digits. Reading builds the text from `Decode`, so `TDate.Zero.ISO` is `0000-12-31`. Writing requires exactly that shape (4-digit year, 2-digit month and day, hyphens) and a valid date; otherwise raises `EConvertError` with the RTL message `SInvalidDate`.

### `Encode` / `Decode`

`Encode(Year, Month, Day)` sets the date, raising `EConvertError` for an impossible date. `Encode(Year, Month)` sets the first day of the month; `Encode(Year)` sets January 1. `Decode(var Year, Month, Day: Word)` splits the date; the shorter overloads return only the leading components. The `TYear/TMonth/TDay` overloads use typed variables. `Decode` accepts `TDate.Zero` and yields 0000-12-31.

### Text

**`ToString`** — The date in `ShortDateFormat` of the global `FormatSettings` (RTL `DateToStr`), with month and weekday names from `Chrono.Locale`. **`ToString(FormatSettings)`** — The same with the given `FormatSettings`, names unchanged.

**`Format(Mask)`** — `FormatDateTime` with the mask and the names of `Chrono.Locale`. When the mask places a day number next to a full month name (`d mmmm`), the month is rendered in the genitive case: `'d mmmm yyyy'` → `'27 октября 2026'`, `'mmmm yyyy'` → `'Октябрь 2026'`. **`Format(Mask, FormatSettings)`** — Names taken from `FormatSettings` as they are.

**`Parse(Value)`**, **`Parse(Value, FormatSettings)`** — RTL `StrToDate`. Raises `EConvertError` on failure. The result takes only the date part.

**`TryParse(Value)`**, **`TryParse(Value, FormatSettings)`** — RTL `TryStrToDate`; `False` and no change on failure.

**`TryParseISO(Value): Boolean`** — Strict `YYYY-MM-DD`. Returns `False` and leaves the date unchanged if the text has another shape or is not a valid date.

### Week navigation

**`StartOfWeek` / `EndOfWeek`** — The first and last day of the week that contains the date. Without an argument the week starts on `Chrono.FirstDayOfWeek`; with `FirstDayOfWeek` the given day is used. Raise `EConvertError` if the result leaves the supported range (week of 0001-01-01 or 9999-12-31).

**`NextWeekday(Day)`** — The nearest date with the given weekday on or after this date (the date itself when it already matches). **`PreviousWeekday(Day)`** — The nearest on or before.

**`WithYear`, `WithMonth`, `WithDay`** — Copies with one component replaced, following the rules of the writable properties above (`WithDay` raises for a day that does not exist).

### Arithmetic

**`Plus(Days: Integer)`** / **`Minus(Days: Integer)`** — Move by days. **`Plus(Period)`** / **`Minus(Period)`** — Move by a calendar [`TPeriod`](PeriodsAndDurations.md#5-tperiod): years and months first, the day clamped to the length of the target month, then the days. All four are equivalent to the `+` and `-` operators and raise `EConvertError` when the result leaves 0001-01-01..9999-12-31.

When scheduling "every month", add `N` months to the original date instead of adding one month repeatedly: January 31 + 2 months is March 31, but January 31 + 1 month + 1 month is March 29.

### Operators

| Operator | Behavior |
|---|---|
| `Date + Integer`, `Date - Integer` | Move by days. |
| `Date - Date` | Number of days between the dates (`Integer`, negative if the left date is earlier). |
| `Date + TPeriod`, `Date - TPeriod` | Calendar arithmetic as above. The named counts `TYears`, `TMonths`, `TDays` convert to `TPeriod` implicitly, so `Date + Chrono.TMonths(1)` works. |
| `Inc(Date)`, `Dec(Date)` | One day. |
| Comparisons | By day number. |
| `Implicit(TDate): System.TDateTime` | Lossless; the time part is zero. |
| `Implicit(TDate): TTimeStamp` | `Date` = day number, `Time` = 0. |
| `Explicit(System.TDateTime): TDate` | Truncates the time; range-checked. |
| `Explicit(TTimeStamp): TDate` | Range-checked. |
| `Explicit(Variant): TDate` | Via `VarToDateTime`, then range-checked. |
| `Explicit(TDate): Variant` | A `varDate` value. |
| `Explicit(Integer): TDate` | Takes a raw day number (`TTimeStamp.Date` scale); `0` gives `TDate.Zero`, anything else must be in range. |
| `Explicit(TDate): Integer` | The raw day number, **not** the `System.TDateTime` serial number. |
| `Explicit(TDate): string`, `Explicit(string): TDate` | `ToString` and `Parse`. |

Things that deliberately do **not** compile (verified by `Tests/CompileFail.dpr`): `Date + OtherDate`, `Date + Time`, `Date + DateTime`, `Count := Date`, `Text := Date`, and assigning `Now` directly to a `TDate`. Combine date and time with `TDateTime.Create(Date, Time)` and use `Date.ISO` or `Date.ToString` for text.

### Example

```pascal
var
  Date: Chrono.TDate;
begin
  Date := Chrono.TDate.Create(2024, 2, 29);
  Writeln(Date.ISO);                                   // 2024-02-29
  Writeln(Word(Date.Year), ' Q', Word(Date.Quarter));  // 2024 Q1
  Writeln(Date.DayOfYear);                             // 60
  Writeln(Date.WithYear(2025).ISO);                    // 2025-02-28
  Writeln(Date.NextWeekday(Chrono.Monday).ISO);        // 2024-03-04
  Writeln(Date.StartOfWeek(Chrono.Monday).ISO);        // 2024-02-26
  Writeln(Chrono.TDate.Create(2025, 1, 1) - Date);     // 307
  if not Chrono.TDate.TryCreate(2023, 2, 29, Date) then
    Writeln('2023-02-29 does not exist');
end;
```

---

## 13. Date sequences

Every range of dates, months, quarters, weekdays or quarters of a year is exposed as a small *sequence* record with `GetEnumerator`, so it works in `for … in` without allocating an array.

| Sequence type | Element | Produced by |
|---|---|---|
| `TDate.TSequence` (`TDates`) | `TDate` | `TDate.Sequence`, `TMonth.Sequence(Year)`, `TYear.Dates`, `TQuarter.Dates(Year)`, `TMonthOfYear.Dates`, `TQuarterOfYear.Dates` |
| `TMonth.TSequence` | `TMonth` | `TMonth.TSequence.Create`, `TQuarter.Months` |
| `TQuarter.TSequence` (`TQuarters`) | `TQuarter` | `TQuarter.Range` |
| `TMonthOfYear.TSequence` | `TMonthOfYear` | `TMonthOfYear.Sequence`, `TYear.Months`, `TQuarterOfYear.Months` |
| `TQuarterOfYear.TSequence` | `TQuarterOfYear` | `TQuarterOfYear.Sequence`, `TYear.Quarters` |
| `TWeek` | `TWeekday` | `Chrono.WeekDays` |

Common rules:

- Endpoints are **inclusive**. Reversed bounds give zero elements (`Count = 0`), for both lazy sequences and the array returned by `TDate.Range`.
- `Count` returns the number of elements without enumerating.
- `TDate.TSequence` has the extra helper properties `First` and `Last` (from `TDateSequenceHelper`): the first and last date of the range.
- The month and quarter sequences of a *single year* do not wrap; use `TMonthOfYear.Sequence(First, Last)` or `TQuarterOfYear.Sequence(First, Last)` for ranges across years.
- Pass a date sequence to `Chrono.CountWorkingDays` to count business days ([Calendar](Calendar.md)).

```pascal
for var Day in Chrono.February.Sequence(2024) do
  if Day.Weekday = Chrono.Friday then
    Writeln(Day.ISO);

for var M in Chrono.TQuarterOfYear.Create(2024, Chrono.Quarter4).Months do
  Writeln(M.Month.ToString, ': ', M.Days.Value, ' days');
```

---

## 14. Members of the `Chrono` namespace record that concern dates

| Member | Description |
|---|---|
| `Chrono.Today: TDate` | The current date (local time). |
| `Chrono.FirstDayOfWeek: TWeekday` | Class variable: default first day of the week for `StartOfWeek`, `EndOfWeek`, `WeekDays`, `TWeekday.Day`, `Chrono.Weekday(Day)` and for assigning `TDate.Weekday`. Initialized to Sunday when the unit starts; on Windows it is then read from the user locale (`LOCALE_IFIRSTDAYOFWEEK`). On POSIX it stays Sunday. Assign it to override; do not change it while other threads use week arithmetic. |
| `Chrono.Weekday(Day: TWeekdayNum; FirstDayOfWeek: TWeekday): TWeekday` | The weekday at position `Day` of a week that starts on `FirstDayOfWeek`. |
| `Chrono.Weekday(Day: TWeekdayNum): TWeekday` | Same, using `Chrono.FirstDayOfWeek`. |
| `Chrono.WeekDays` / `WeekDays(First)` | A `TWeek` for iteration. |
| `TMonthNum`, `TWeekdayNum`, `TQuarterNum`, `TMonthDay`, `TDayOfYear` | Subrange types 1..12, 1..7, 1..4, 1..31, 1..366. |
| `TSetOfWeekdays` | `set of TWeekdayNum`. |

---

## 15. Index of this page

`Add` (operators) — each type · `Arabic` — [4](#4-tquarter) · `Current` — [3](#3-tyear), [8](#8-tmonthofyear), [9](#9-tquarterofyear) · `Dates` — [3](#3-tyear), [4](#4-tquarter), [5](#5-tmonth), [8](#8-tmonthofyear), [9](#9-tquarterofyear) · `Day` — [6](#6-tday), [7](#7-tweekday-and-tweek), [12](#12-tdate) · `DayOfMonth` — [10](#10-tdayofmonth), [12](#12-tdate) · `DayOfWeek` — [7](#7-tweekday-and-tweek) · `DayOfYear` — [12](#12-tdate) · `Days` — [5](#5-tmonth), [8](#8-tmonthofyear) · `Decode`, `Encode` — [12](#12-tdate) · `EndOfWeek` — [12](#12-tdate) · `Each` — [4](#4-tquarter), [5](#5-tmonth) · `First`, `Last` — [3](#3-tyear), [4](#4-tquarter), [5](#5-tmonth), [8](#8-tmonthofyear), [9](#9-tquarterofyear) · `FirstDayOfWeek` — [14](#14-members-of-the-chrono-namespace-record-that-concern-dates) · `Format` — [12](#12-tdate) · `FromDate` — [11](#11-tisoweek) · `GetHashCode` — [3](#3-tyear), [6](#6-tday), [7](#7-tweekday-and-tweek), [8](#8-tmonthofyear), [10](#10-tdayofmonth) · `ISO` — [12](#12-tdate) · `ISOWeek` — [11](#11-tisoweek), [12](#12-tdate) · `IsLeap` — [3](#3-tyear) · `IsValid` — [12](#12-tdate) · `LongName` — [7](#7-tweekday-and-tweek) · `Minus`, `Plus` — [12](#12-tdate) · `Month` — [5](#5-tmonth), [8](#8-tmonthofyear), [10](#10-tdayofmonth), [12](#12-tdate) · `MonthOfYear` — [8](#8-tmonthofyear), [12](#12-tdate) · `Months` — [3](#3-tyear), [4](#4-tquarter), [9](#9-tquarterofyear) · `NextWeekday`, `PreviousWeekday` — [12](#12-tdate) · `Parse`, `TryParse` — [4](#4-tquarter), [5](#5-tmonth), [7](#7-tweekday-and-tweek), [12](#12-tdate) · `Quarter`, `QuarterOfYear` — [9](#9-tquarterofyear), [12](#12-tdate) · `Quarters` — [3](#3-tyear) · `Range` — [4](#4-tquarter), [12](#12-tdate) · `Roman` — [4](#4-tquarter) · `Sequence` — [5](#5-tmonth), [8](#8-tmonthofyear), [9](#9-tquarterofyear), [12](#12-tdate), [13](#13-date-sequences) · `ShortName` — [7](#7-tweekday-and-tweek) · `StartOfWeek` — [12](#12-tdate) · `Today` — [12](#12-tdate), [14](#14-members-of-the-chrono-namespace-record-that-concern-dates) · `ToString` — each type · `TryAtYear` — [10](#10-tdayofmonth) · `TryCreate` — [12](#12-tdate) · `TryParseISO` — [12](#12-tdate) · `Unicode` — [4](#4-tquarter) · `WeekDays` — [7](#7-tweekday-and-tweek) · `Weekday` — [7](#7-tweekday-and-tweek), [12](#12-tdate) · `WithDay`, `WithMonth`, `WithYear` — [12](#12-tdate) · `Year` — [3](#3-tyear), [8](#8-tmonthofyear), [9](#9-tquarterofyear), [12](#12-tdate) · `Zero` — [12](#12-tdate)
