# Periods and durations

[Reference home](README.md) · [Dates](Date.md) · [Times](Time.md) · **Periods and durations** · [Calendar](Calendar.md) · [Internationalization](Internationalization.md)

This page describes the types that express *how much* time: the named counts (`TYears` … `TMilliseconds`), the unit enumerations, the exact duration `TDuration` and the calendar interval `TPeriod`.

## Contents

1. [Concepts: duration or period?](#1-concepts-duration-or-period)
2. [`TDatePart` and `TTimePart`](#2-tdatepart-and-ttimepart)
3. [`TUnitCount` and the named counts](#3-tunitcount-and-the-named-counts)
4. [`TDuration`](#4-tduration)
5. [`TPeriod`](#5-tperiod)
6. [Where durations and periods are accepted](#6-where-durations-and-periods-are-accepted)
7. [RTL compatibility rules](#7-rtl-compatibility-rules)
8. [Index of this page](#8-index-of-this-page)

---

## 1. Concepts: duration or period?

| | `TDuration` | `TPeriod` |
|---|---|---|
| Measures | Physical time | Calendar distance |
| Stored as | One `Int64`: milliseconds | Three counts: years, months, days |
| "1 day" is | Always 86 400 000 ms | One calendar day |
| "1 month" | Does not exist | 28 to 31 days, depending on the date it is added to |
| Typical use | Timeouts, polling intervals, benchmarks, differences between instants | Business rules: "extend by 1 year", "defer by 3 months" |
| Added to | `TTime`, `TDateTime` | `TDate`, `TDateTime` |

A `TDateTime` can be shifted both ways, with different results ([Times](Time.md#4-tdatetime)). Daylight saving transitions do not exist in Chrono (it has no zones with rules), so "24 hours" and "1 day" differ only through the month/year arithmetic of `TPeriod`.

Both types are immutable value records with operators; neither has a `Create` constructor that takes plain integers except `TPeriod.Create`.

---

## 2. `TDatePart` and `TTimePart`

Enumerations of calendar and clock units. They are declared with `{$SCOPEDENUMS ON}`; write `Chrono.TDatePart.Year`.

| Type | Values |
|---|---|
| `TDatePart` | `Year`, `Quarter`, `Month`, `Week`, `Day` |
| `TTimePart` | `Hour`, `Minute`, `Second`, `Millisecond` |

The library has millisecond precision, so `TTimePart` has no microsecond or nanosecond value.

### Helpers

`TDatePartHelper` and `TTimePartHelper` add the same two methods to each enumeration:

```pascal
function GetName: string;        // 'Year', 'Month', 'Day' ... in Chrono.Locale
function GetShortName: string;   // 'y', 'm', 'd' ... in Chrono.Locale
```

**`GetName`** — The full unit name, singular, from `Chrono.Locale` (`'Minute'`, `'Минута'`). **`GetShortName`** — The short unit name from `Chrono.Locale` (`'y'`, `'m'`, `'d'`, `'ms'`; in Russian `'г'`, `'мес'`, `'дн'`). `TPeriod.ToString` uses the short names. These are the keys `part.<unit>` and `part.<unit>.short` ([Internationalization](Internationalization.md#4-the-key-set)).

---

## 3. `TUnitCount` and the named counts

`Chrono.TUnitCount<Tag>` is a signed 32-bit number that carries its unit in its type. Overload resolution therefore tells `THours(2)` from `TMinutes(2)` and a day count from a month count.

```pascal
TUnitCount<Tag> = record
  property Value: Integer read;
  class operator Implicit(Value: Integer): TUnitCount<Tag>;
  class operator Explicit(Count: TUnitCount<Tag>): Integer;
  class operator Add(A, B: TUnitCount<Tag>): TUnitCount<Tag>;
  class operator Subtract(A, B: TUnitCount<Tag>): TUnitCount<Tag>;
  class operator Negative(Count: TUnitCount<Tag>): TUnitCount<Tag>;
  class operator Equal / NotEqual / LessThan / LessThanOrEqual / GreaterThan / GreaterThanOrEqual;
end;
```

### Named counts

| Type | Unit | Accepted by |
|---|---|---|
| `Chrono.TYears` | years | `TPeriod` (implicit), `TDate`/`TDateTime` through `TPeriod` |
| `Chrono.TMonths` | months | same |
| `Chrono.TDays` | days | same; also returned by `TMonth.Days` and `TMonthOfYear.Days` |
| `Chrono.THours` | hours | `TDuration` (implicit), `TTime`, `TDateTime` |
| `Chrono.TMinutes` | minutes | same |
| `Chrono.TSeconds` | seconds | same |
| `Chrono.TMilliseconds` | milliseconds | same |

### Members

**`Value`** — The number without a unit.

**`Implicit(Integer)`** — A number becomes a count of the unit: `Chrono.TMonths(3)` or simply `3` where a `TMonths` is expected. No validation.

**`Explicit(Count): Integer`** — Back to a number, **explicit only**: `Integer(Count)` or `Count.Value`. The conversion is never implicit, so a count cannot silently be passed to `Writeln` or to a function that expects a plain number. Write `Writeln(Date.Day)` as `Writeln(Word(Date.Day))` and `Writeln(M.Days)` as `Writeln(M.Days.Value)`.

**`+`, `-`, unary `-`** — Arithmetic between counts of the **same** unit; the result keeps the unit. There is no multiplication, division or mixing of units.

**Comparisons** — Between counts of the same unit. (`TTime` additionally defines comparisons with the time units.)

### Rules that apply when counts meet other types

- A date accepts years, months and days. A time accepts hours, minutes, seconds and milliseconds. A date-time accepts both families.
- A plain integer added to a date means days; added to a time it means milliseconds.
- `TYears`, `TMonths` and `TDays` convert implicitly to `TPeriod`. `THours`, `TMinutes`, `TSeconds` and `TMilliseconds` convert implicitly to `TDuration`. There is no implicit conversion from days to `TDuration`; use `TDuration.FromDays`.

---

## 4. `TDuration`

An exact span of physical time in milliseconds, stored as one `Int64`. It does not depend on the calendar: "24 hours" is always exactly 86 400 000 ms. The default value is zero.

### Interface

```pascal
TDuration = record
  // construction
  class function FromMilliseconds(const Value: Int64): TDuration; overload; static;
  class function FromMilliseconds(const Value: TMilliseconds): TDuration; overload; static;
  class function FromSeconds(const Value: Int64): TDuration; overload; static;
  class function FromSeconds(const Value: TSeconds): TDuration; overload; static;
  class function FromMinutes(const Value: Int64): TDuration; overload; static;
  class function FromMinutes(const Value: TMinutes): TDuration; overload; static;
  class function FromHours(const Value: Int64): TDuration; overload; static;
  class function FromHours(const Value: THours): TDuration; overload; static;
  class function FromDays(const Value: Int64): TDuration; overload; static;
  class function FromDays(const Value: TDays): TDuration; overload; static;
  class function Zero: TDuration; static;
  // from TDurationHelper
  class function Between(const A, B: TDateTime): TDuration; static;

  // totals
  function  TotalMilliseconds: Int64;
  function  TotalSeconds: Double;
  function  TotalMinutes: Double;
  function  TotalHours: Double;
  function  TotalDays: Double;

  // breakdown
  property  Days: Int64 read;
  property  Hours: THours read;
  property  Minutes: TMinutes read;
  property  Seconds: TSeconds read;
  property  Milliseconds: TMilliseconds read;

  // tests and transformations
  function  IsZero: Boolean;
  function  IsNegative: Boolean;
  function  Negate: TDuration;
  function  Abs: TDuration;
  function  ToString: string;

  // operators
  class operator Implicit(const Count: THours / TMinutes / TSeconds / TMilliseconds): TDuration;
  class operator Add(const A, B: TDuration): TDuration;
  class operator Subtract(const A, B: TDuration): TDuration;
  class operator Multiply(const A: TDuration; const B: Int64): TDuration;
  class operator Multiply(const A: TDuration; const B: Double): TDuration;
  class operator IntDivide(const A: TDuration; const B: Int64): TDuration;
  class operator Negative(const A: TDuration): TDuration;
  class operator Equal / NotEqual / GreaterThan / GreaterThanOrEqual / LessThan / LessThanOrEqual;
end;
```

### Construction

**`FromMilliseconds`, `FromSeconds`, `FromMinutes`, `FromHours`, `FromDays`** — Each has two overloads: one takes an `Int64`, the other the matching named count. The result is `Value` times the unit length in milliseconds. A negative value gives a negative duration. A product that overflows `Int64` follows the overflow-check setting of the project (an `EIntOverflow` exception when overflow checking is on).

**`Zero`** — A zero-length duration.

**`Between(A, B: TDateTime): TDuration`** *(helper)* — The exact physical difference `B − A`: positive when `B` is later. It converts the difference of dates to milliseconds and adds the difference of the times, so there is no `Double` rounding. The operator `X - Y` on two `TDateTime` values is `TDuration.Between(Y, X)`.

### Totals

**`TotalMilliseconds: Int64`** — The length in whole milliseconds (the stored value).

**`TotalSeconds`, `TotalMinutes`, `TotalHours`, `TotalDays: Double`** — The length in that unit with a fractional part. Because they use `Double`, they are suitable for display and statistics; keep exact arithmetic in `TDuration`.

### Breakdown

The breakdown components describe the absolute value: sign is carried only by `IsNegative`.

| Property | Meaning |
|---|---|
| `Days: Int64` | Whole days (`ms div 86 400 000`, absolute). |
| `Hours: THours` | 0..23, what remains after removing days. |
| `Minutes: TMinutes` | 0..59. |
| `Seconds: TSeconds` | 0..59. |
| `Milliseconds: TMilliseconds` | 0..999. |

These properties return named counts; use `.Value` for a number.

### Tests and transformations

**`IsZero`** — `True` for zero length. **`IsNegative`** — `True` for a length below zero.

**`Negate`**, **unary `-`** — The same length with the opposite sign. **`Abs`** — The absolute value.

**`ToString`** — `[-][D ]HH:MM:SS.mmm`. The day count and its trailing space appear only when non-zero: `'01:30:00.000'`, `'2 03:00:00.000'`, `'-00:00:00.500'`. The text does not depend on `Chrono.Locale` or `FormatSettings`.

### Operators

| Operator | Behavior |
|---|---|
| `Duration + Duration`, `Duration - Duration` | Exact sum or difference. |
| `Duration * Int64` | Integer multiplication, exact over the whole `Int64` range of milliseconds. |
| `Duration * Double` | Multiplies the millisecond count in floating point and **rounds** (`Round`, banker's rounding as in the RTL) to whole milliseconds. |
| `Duration div Int64` | Integer division, truncating toward zero. `div 0` raises the RTL `EDivByZero`. |
| `-Duration` | Negation. |
| Comparisons | By millisecond count. |
| `Implicit(THours / TMinutes / TSeconds / TMilliseconds)` | Lets `Chrono.THours(2)` be used wherever a `TDuration` is expected, for example `DateTime + Chrono.TMinutes(90)`. There is no implicit conversion from `TDays`. |

```pascal
var
  Later: Chrono.TDateTime;
begin
  Later := Start + Chrono.TDuration.FromHours(36);
  Writeln((Later - Start).TotalHours:0:1);       // 36.0
  Writeln(Chrono.TDuration.FromSeconds(3725).ToString);  // 01:02:05.000
end;
```

---

## 5. `TPeriod`

A calendar interval of years, months and days. Its physical length varies: "1 month" is 28 to 31 days depending on the date it is added to. The default value is zero.

### Interface

```pascal
TPeriod = record
  class function Create(const Years: TYears; Months: TMonths; Days: TDays): TPeriod; static;
  class function FromYears(const Value: TYears): TPeriod; static;
  class function FromMonths(const Value: TMonths): TPeriod; static;
  class function FromDays(const Value: TDays): TPeriod; static;
  class function Zero: TPeriod; static;
  // from TPeriodHelper
  class function Between(const A, B: TDate): TPeriod; static;

  property  Years: TYears read;
  property  Months: TMonths read;
  property  Days: TDays read;
  function  IsZero: Boolean;
  function  Negate: TPeriod;
  function  ToString: string;

  class operator Implicit(const Count: TYears): TPeriod;
  class operator Implicit(const Count: TMonths): TPeriod;
  class operator Implicit(const Count: TDays): TPeriod;
  class operator Add(const A, B: TPeriod): TPeriod;
  class operator Subtract(const A, B: TPeriod): TPeriod;
  class operator Negative(const A: TPeriod): TPeriod;
  class operator Equal(const A, B: TPeriod): Boolean;
  class operator NotEqual(const A, B: TPeriod): Boolean;
end;
```

### Construction

**`Create(Years, Months, Days)`** — A period from the three counts. `Create` is a `class function`, not a constructor; plain integers convert implicitly to the counts, so `Chrono.TPeriod.Create(1, 3, 10)` is "1 year, 3 months, 10 days". Values may be negative and are **not normalized**: 14 months stays 14 months.

**`FromYears(Value)`**, **`FromMonths(Value)`**, **`FromDays(Value)`** — A period with only that component.

**`Zero`** — 0 years, 0 months, 0 days.

**`Between(A, B: TDate): TPeriod`** *(helper)* — The calendar difference `B − A` as years, months and days. It first computes the whole months between the month of `A` and the month of `B`, steps back or forward by a month if the day of the month does not fit, and counts the remaining days. Properties:

- For any two valid dates, `A + TPeriod.Between(A, B) = B`.
- The period is computed relative to `A` in **both directions**; reversing the endpoints may give a different year/month/day breakdown at the end of a month.
- Example: from 2024-01-31 to 2024-03-01 it is 0 years, 1 month, 1 day (31 January + 1 month = 29 February, then 1 day).
- When `B < A` all components are negative or zero.

### Properties

**`Years`, `Months`, `Days`** — The components as named counts; use `.Value` for the number. They are read-only; build a new period to change one.

### Methods

**`IsZero`** — `True` when all three components are zero.

**`Negate`**, **unary `-`** — Changes the sign of every component.

**`ToString`** — A short text built from the unit abbreviations of `Chrono.Locale`: non-zero years, then non-zero months, then days, separated by spaces. Days are shown when non-zero **or** when the period is otherwise empty, so a zero period is `'0d'`. English: `'1y 3m 10d'`; Russian: `'1г 3мес 10дн'`.

### Operators

| Operator | Behavior |
|---|---|
| `Implicit(TYears / TMonths / TDays): TPeriod` | A single-component period. This is why `Date + Chrono.TMonths(1)` works. |
| `Period + Period`, `Period - Period` | Component-wise; no normalization. |
| `-Period` | Negation. |
| `=`, `<>` | Component-wise equality. **12 months is not equal to 1 year.** There are no ordering comparisons: a period has no fixed length. |

### How a period is applied

`Date + Period` (and `DateTime + Period`) works in two steps:

1. Years and months are converted to a month offset and added to the year and month of the date. The day is **clamped** to the length of the target month (31 January + 1 month = 29 February in 2024).
2. The days are added to the result.

`Date - Period` subtracts the months first and then the days. Both steps raise `EConvertError` (`DateRange`) when the result leaves 0001-01-01..9999-12-31. Consequences:

- `(A + P1) + P2` is not always equal to `A + (P1 + P2)`. For a repeating "every month" schedule add `N` months to the original date: 31 January + 2 months is 31 March, but 31 January + 1 month + 1 month is 29 March.
- `A + P - P` is not always `A`.

---

## 6. Where durations and periods are accepted

| Left operand | `+ / -` `TDuration` | `+ / -` `TPeriod` | `+ / -` named counts | `+ / -` Integer |
|---|---|---|---|---|
| `TDate` | — | Yes (calendar) | `TYears`, `TMonths`, `TDays` | Days |
| `TTime` | Yes (wraps at midnight) | — | `THours`, `TMinutes`, `TSeconds`, `TMilliseconds` | Milliseconds |
| `TDateTime` | Yes (exact) | Yes (calendar) | Both families | — (no integer operator) |
| `TTimeZone` | — | — | `Zone - Zone` gives `TMinutes` | — |
| `TDuration` | Yes | — | `THours`, `TMinutes`, `TSeconds`, `TMilliseconds` (implicit) | — |
| `TPeriod` | — | Yes | `TYears`, `TMonths`, `TDays` (implicit) | — |

Differences:

| Expression | Result type |
|---|---|
| `TDate - TDate` | `Integer` (days) |
| `TTime - TTime` | `TDuration` |
| `TDateTime - TDateTime` | `TDuration` |
| `TDuration.Between(A, B)` | `TDuration` |
| `TPeriod.Between(DateA, DateB)` | `TPeriod` |

---

## 7. RTL compatibility rules

> The same section appears on every page; each lists the rules that apply to the types described there.

**No RTL types are used or converted.** `TDuration`, `TPeriod` and the counts do not convert implicitly or explicitly to `System.TDateTime`, `Double`, `System.TimeSpan.TTimeSpan`, `TTimeStamp` or `Variant`. To combine with the RTL use the totals, for example `System.TDateTime + Duration.TotalDays` (a `Double`, so beware of rounding at millisecond precision).

**RTL routines applied to Chrono values.** Passing a `TDateTime` or `TDate` to a `System.DateUtils` routine works through the implicit operators (see [Dates](Date.md#2-rtl-compatibility-rules)). Results are `System.TDateTime` and must be converted back explicitly. `System.DateUtils.IncMonth`, `IncDay`, `IncHour` and friends use `Double` arithmetic; `TPeriod`/`TDuration` arithmetic is exact and clamps the day of month the same way as `IncMonth` does.

**Integer overflow and division.** `TDuration` arithmetic is `Int64` arithmetic. Overflow follows the `{$Q}` setting of the compiling project. Dividing by zero raises the RTL `EDivByZero`. `TUnitCount` is a 32-bit `Integer` and overflows the same way.

**`Round` rule.** `Duration * Double` uses `System.Round` (round half to even).

**`ToString` is not locale-aware for `TDuration`** and is not affected by `FormatSettings`. `TPeriod.ToString` uses unit names of `Chrono.Locale` and no RTL formatting.

**Generic instantiation.** `TUnitCount<Tag>` is a generic record declared in `ChronoTypes`. The seven instantiations (`TYears` … `TMilliseconds`) use private empty tag records. It does not use `System.Generics.Collections`, so there is no dependency on the RTL's generic containers.

**Helpers.** `TDurationHelper`, `TPeriodHelper`, `TDatePartHelper` and `TTimePartHelper` are record helpers. Only one helper per type may be in scope; your own helper for `TDuration`, `TPeriod`, `TDatePart` or `TTimePart` hides `Between`, `GetName` and `GetShortName`.

**Exceptions.** Value errors are `EConvertError`. Arithmetic errors are the RTL's `EIntOverflow` (with overflow checking), `EDivByZero` and `ERangeError`.

---

## 8. Index of this page

`Abs` — [4](#4-tduration) · `Add`/`Subtract`/`Negative` — [3](#3-tunitcount-and-the-named-counts), [4](#4-tduration), [5](#5-tperiod) · `Between` — [4](#4-tduration), [5](#5-tperiod) · `Create` (`TPeriod`) — [5](#5-tperiod) · `Days` — [4](#4-tduration), [5](#5-tperiod) · `FromDays`, `FromHours`, `FromMilliseconds`, `FromMinutes`, `FromSeconds` — [4](#4-tduration) · `FromMonths`, `FromYears` — [5](#5-tperiod) · `GetName`, `GetShortName` — [2](#2-tdatepart-and-ttimepart) · `Hours`, `Minutes`, `Seconds`, `Milliseconds` — [4](#4-tduration) · `IsNegative` — [4](#4-tduration) · `IsZero` — [4](#4-tduration), [5](#5-tperiod) · `Months`, `Years` — [5](#5-tperiod) · `Negate` — [4](#4-tduration), [5](#5-tperiod) · `TDatePart`, `TTimePart` — [2](#2-tdatepart-and-ttimepart) · `THours`, `TMinutes`, `TSeconds`, `TMilliseconds`, `TYears`, `TMonths`, `TDays` — [3](#3-tunitcount-and-the-named-counts) · `TotalDays`, `TotalHours`, `TotalMilliseconds`, `TotalMinutes`, `TotalSeconds` — [4](#4-tduration) · `ToString` — [4](#4-tduration), [5](#5-tperiod) · `TUnitCount` — [3](#3-tunitcount-and-the-named-counts) · `Value` — [3](#3-tunitcount-and-the-named-counts) · `Zero` — [4](#4-tduration), [5](#5-tperiod)
