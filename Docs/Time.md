# Times

[Reference home](README.md) · [Dates](Date.md) · **Times** · [Periods and durations](PeriodsAndDurations.md) · [Calendar](Calendar.md) · [Internationalization](Internationalization.md)

This page describes the time of day (`Chrono.TTime`), the combination of a date and a time (`Chrono.TDateTime`) and the fixed UTC offset (`Chrono.TTimeZone`).

## Contents

1. [Concepts](#1-concepts)
2. [RTL compatibility rules](#2-rtl-compatibility-rules)
3. [`TTime`](#3-ttime)
4. [`TDateTime`](#4-tdatetime)
5. [`TTimeZone`](#5-ttimezone)
6. [ISO 8601 and MIME exchange formats](#6-iso-8601-and-mime-exchange-formats)
7. [Members of the `Chrono` namespace record that concern time](#7-members-of-the-chrono-namespace-record-that-concern-time)
8. [Index of this page](#8-index-of-this-page)

---

## 1. Concepts

**Whole milliseconds.** `TTime` holds an `Integer` number of milliseconds since midnight (0..86 399 999), the scale of `TTimeStamp.Time`. `TDateTime` is a `TDate` plus a `TTime`. Neither uses `Double`, so there are no rounding errors at millisecond precision. The library has no microsecond or nanosecond precision.

**Time of day, not elapsed time.** `TTime` is a *clock reading* in `[00:00:00.000, 24:00:00.000)`. It wraps around midnight: 23:00 + 2 hours = 01:00. Elapsed time is a [`TDuration`](PeriodsAndDurations.md#4-tduration). `TTime - TTime` yields a `TDuration` without wrapping.

**Local time only.** `TTime` and `TDateTime` carry no time zone. `TTimeZone` is a separate value that converts a local date-time to UTC and back.

**Named units.** `THours`, `TMinutes`, `TSeconds` and `TMilliseconds` ([`TUnitCount`](PeriodsAndDurations.md#3-tunitcount-and-the-named-counts)) keep their unit through overload resolution: `Time + Chrono.THours(2)` adds two hours, `Time + 2` adds two *milliseconds*.

---

## 2. RTL compatibility rules

> The same section appears on every page; each lists the rules that apply to the types described there.

**Units used.** `System.SysUtils`, `System.Variants`, plus `Winapi.Windows` (Windows) or `Posix.SysTypes`, `Posix.Time`, `Posix.SysTime` (POSIX). Not used: `System.Classes`, `System.Generics.Collections`, `System.DateUtils`, `System.SyncObjs`.

**Types with RTL namesakes.** `Chrono.TTime` and `Chrono.TDateTime` are not `System.TTime` and `System.TDateTime`. Qualify them. `Chrono.Time` and `Chrono.Now` are class functions of the namespace record and do not replace the RTL's `Time` and `Now`.

**Conversions to the RTL are implicit and lossless.**

| From | To | Result |
|---|---|---|
| `TTime` | `System.TDateTime` | `Milliseconds / MSecsPerDay`, a value in `[0, 1)`. |
| `TTime` | `TTimeStamp` | `Time` = milliseconds, `Date` = 0. |
| `TDateTime` | `System.TDateTime` | Date number minus `DateDelta` plus the fraction. For dates before 1899-12-30 the fraction is **subtracted**, the same representation as `System.DateUtils.ComposeDateTime`. |
| `TDateTime` | `TTimeStamp` | Both fields copied without going through `Double`. |
| `System.TDateTime` | `TDateTime` | Implicit. Rounded to the millisecond *before* splitting (`DateTimeToTimeStamp`), so a value a fraction of a millisecond before midnight becomes 00:00:00.000 of the **next** day. |
| `TTimeStamp` | `TDateTime` | Implicit, range-checked. |

**Conversions from the RTL that lose a part are explicit.**

```pascal
T := Chrono.TTime(SomeSystemDateTime);        // the date is discarded
T := Chrono.TTime(Now());                     // parentheses are needed in a cast
D := Chrono.TDate(SomeChronoDateTime);        // the time is discarded
DT := Chrono.TDateTime(System.TDateTime(V));  // from a Variant: go through System.TDateTime
```

`Chrono.TTime(System.TDateTime)` takes `Abs(Round(Value * MSecsPerDay)) mod MSecsPerDay`: the sign of negative values is ignored, as it is for the time part of a `System.TDateTime` before 1899-12-30.

**No `Variant` → `Chrono.TDateTime` operator.** This is deliberate. Declaring any such operator triggers a code-generation bug of the Delphi compiler (reproduced with compiler version 37.0): because `System.TDateTime` converts implicitly to `Variant`, the compiler confuses two paths to `Chrono.TDateTime` and applies `DateDelta` twice. The regression is covered by the `TSystemDateTimeConversionTests` fixture. `TDate` and `TTime` do have `Explicit(Variant)` operators.

**Parsing and formatting use the RTL and its global `FormatSettings`.** `TTime.ToString`, `Format`, `Parse`, `TryParse`, `Explicit(string)` call `TimeToStr`, `FormatDateTime`, `StrToDateTime`, `TryStrToDateTime`, `StrToTime`. They honor the date and time separators, `TimeAMString`/`TimePMString`, `ShortTimeFormat` and `LongTimeFormat` of `System.SysUtils.FormatSettings` (or of the record you pass). They **do not** use `Chrono.Locale`. For `TDateTime` the month and weekday *names* come from `Chrono.Locale`, but separators and formats still come from `FormatSettings`. Note that `TTime.Parse` accepts a date-and-time string (it uses `StrToDateTime`) and keeps only the time.

**Exceptions.**

- Invalid components (`24:00`, `12:60`) and out-of-range values raise `EConvertError` with messages from `Chrono.Locale` (`InvalidTime`, `TimeRange`, `DateRange`).
- `ISO` setters and `TTime.MIME` setter raise `EConvertError` with the RTL resource strings `SInvalidTime` and `SInvalidDateTime`; they follow the RTL resource language.
- `Parse` raises what `StrToDateTime` raises.
- `TTimeZone` errors use `Chrono.Locale` (`InvalidTimeZone`).

**Variants and data sets.** `Variant(Time)`, `Variant(DateTime)` give `varDate` values; `V := Time` goes through `System.TDateTime` with the same result. `Chrono.TTime(V)` reads a `Variant` with `VarToDateTime` (strings are parsed with the global `FormatSettings`). `TField.AsDateTime := DateTime` works through the implicit operator; read with `Chrono.TDateTime(Field.AsDateTime)`.

**Time zone data.** `TTimeZone.System` calls `GetTimeZoneInformation` on Windows and `localtime_r` on POSIX. The bias is in minutes **west** of UTC, the same sign convention as the `Bias` field of `TIME_ZONE_INFORMATION`. `TTimeZone` offers fixed offsets only; there is no tz database, no daylight saving rule, and no conversion between named zones.

**Clock sources.** `TTime.Now` and `TDateTime.Now` read local time with `GetLocalTime` (Windows) or `gettimeofday` and `localtime_r` (POSIX); the millisecond comes from the OS clock, not from `System.SysUtils.Now`.

**Overflow checks.** Arithmetic in `Int64` and `Integer` follows the overflow-check setting of the compiling project.

---

## 3. `TTime`

Time of day with millisecond precision. Pointer type: `PTime`.

### Interface

```pascal
TTime = record
  // construction
  constructor Create(const Time: TTime); overload;
  constructor Create(const Time: System.TDateTime); overload;
  constructor Create(const Hour, Minute, Second: Integer; const MSec: Integer = 0); overload;
  class function IsValid(const Hour, Minute, Second: Integer; const MSec: Integer = 0): Boolean; static;
  class function TryCreate(const Hour, Minute, Second: Integer; out Time: TTime): Boolean; overload; static;
  class function TryCreate(const Hour, Minute, Second, MSec: Integer; out Time: TTime): Boolean; overload; static;
  class function Now: TTime; static;
  class function Zero: TTime; static;

  // components
  property  Hour: Word read write;
  property  Minute: Word read write;
  property  Second: Word read write;
  property  Millisecond: Word read write;
  procedure Encode(const Hour, Minute, Second: Integer; const MSec: Integer = 0);
  procedure Decode(var Hour, Min, Sec, MSec: Word); overload;
  procedure Decode(var Hour, Min, Sec: Word); overload;

  // text
  property  ISO: string read write;
  property  MIME: string read write;
  function  ToString: string; overload;
  function  ToString(const FormatSettings: TFormatSettings): string; overload;
  function  Format(const Format: string): string; overload;
  function  Format(const Format: string; const FormatSettings: TFormatSettings): string; overload;
  procedure Parse(const Value: string); overload;
  procedure Parse(const Value: string; const FormatSettings: TFormatSettings); overload;
  function  TryParse(const Value: string): Boolean; overload;
  function  TryParse(const Value: string; const FormatSettings: TFormatSettings): Boolean; overload;
  function  TryParseISO(const Value: string): Boolean;

  // operators: arithmetic, comparisons, conversions (tables below)
end;
```

### Construction

**`Create(Hour, Minute, Second; MSec = 0)`** — Builds the time. Raises `EConvertError` (`InvalidTime`, with all four numbers in the message) unless `0 ≤ Hour ≤ 23`, `0 ≤ Minute ≤ 59`, `0 ≤ Second ≤ 59`, `0 ≤ MSec ≤ 999`. In particular `24:00:00` is invalid.

**`Create(Time: TTime)`** — Copy.

**`Create(Time: System.TDateTime)`** — The time-of-day part, rounded to the millisecond; the date part and the sign are ignored.

**`IsValid(Hour, Minute, Second; MSec = 0): Boolean`** — Checks the ranges above without raising.

**`TryCreate(Hour, Minute, Second [, MSec]; out Time): Boolean`** — Builds without raising. On failure returns `False` and sets `Time` to midnight.

**`Now`** — The current local time of day, with milliseconds.

**`Zero`** — Midnight `00:00:00.000`, the value of an uninitialized `TTime`.

### Components

**`Hour`, `Minute`, `Second`, `Millisecond`** — Read/write `Word` properties. Each setter re-encodes the whole time and validates it; for example `T.Hour := 24` raises `EConvertError`.

**`Encode(Hour, Minute, Second; MSec = 0)`** — Same as `Create` but assigns into an existing variable; raises `EConvertError` for invalid components.

**`Decode(var Hour, Min, Sec, MSec: Word)`**, **`Decode(var Hour, Min, Sec: Word)`** — Split the time into components.

### Text and exchange formats

**`ISO: string`** — Reading gives `HH:MM:SS`, with `.mmm` appended **only when the milliseconds are non-zero** (`'08:30:00'`, `'08:30:00.007'`). Writing accepts `HH:MM:SS` or `HH:MM:SS.f`, `.ff`, `.fff` (one to three fractional digits, scaled to milliseconds: `.5` is 500 ms). Any other shape, invalid digits or invalid components raise `EConvertError` (RTL message `SInvalidTime`). The format uses ASCII digits and fixed separators regardless of `FormatSettings`.

**`MIME: string`** — The RFC 5322 (e-mail) time of day. Reading gives `HH:MM:SS` (milliseconds dropped). Writing also accepts `HH`, `HH:MM`, `HH:MM:SS`, each optionally followed by `AM` or `PM` (case-insensitive, `12 AM` is 00:00, `12 PM` is 12:00). Fields of more than two digits, non-digits or too many parts raise `EConvertError` (`SInvalidTime`).

**`ToString`**, **`ToString(FormatSettings)`** — RTL `TimeToStr`. The default format is `LongTimeFormat`. The text depends on the global `FormatSettings`, **not** on `Chrono.Locale`.

**`Format(Mask)`**, **`Format(Mask, FormatSettings)`** — RTL `FormatDateTime` with the time value.

**`Parse(Value)`**, **`Parse(Value, FormatSettings)`** — RTL `StrToDateTime`; the date part, if present, is ignored. Raises on failure.

**`TryParse(Value)`**, **`TryParse(Value, FormatSettings)`** — RTL `TryStrToDateTime`; `False` and no change on failure.

**`TryParseISO(Value): Boolean`** — The non-raising form of the `ISO` setter. On failure the previous value is preserved.

### Arithmetic

| Expression | Result |
|---|---|
| `Time + Integer`, `Time - Integer` | Add or subtract **milliseconds**; wraps around midnight. |
| `Time ± TMilliseconds` / `TSeconds` / `TMinutes` / `THours` | Add or subtract the named unit; wraps. |
| `Time ± TDuration` | Add or subtract the duration modulo one day; wraps. |
| `Time - Time` | `TDuration` between the two readings, signed, no wrapping (`-86399999 .. 86399999` ms). |
| `Inc(Time)`, `Dec(Time)` | One millisecond; wraps. |
| `Time + Time` | **Does not exist.** Two clock readings cannot be added; add a `TDuration` or a named unit. Use `TDateTime ± TDuration` when the date must change too. |

### Comparisons with named units

`=`, `<>`, `<`, `<=`, `>`, `>=` are defined between `TTime` and each of `THours`, `TMinutes`, `TSeconds`, `TMilliseconds`, in **both operand orders**. The count is interpreted as an offset from midnight: `Time >= Chrono.THours(8)` means "at or after 08:00:00.000", and `Chrono.TMinutes(90) < Time` means "after 01:30". Ordinary comparisons between two `TTime` values compare the millisecond counts.

### Conversions

| Operator | Behavior |
|---|---|
| `Implicit(TTime): System.TDateTime` | `FTime / MSecsPerDay`. |
| `Implicit(TTime): TTimeStamp` | `Time` = milliseconds, `Date` = 0. |
| `Explicit(System.TDateTime): TTime` | The time part (sign ignored for negative values). |
| `Explicit(TTimeStamp): TTime` | Range-checked: `Time` must be 0..86399999 or `TimeRange` is raised. |
| `Explicit(Variant): TTime` / `Explicit(TTime): Variant` | Via `VarToDateTime`; to a `varDate` value. |
| `Explicit(Integer): TTime` / `Explicit(TTime): Integer` | The raw millisecond count since midnight; range-checked on input. |
| `Explicit(TTime): string` / `Explicit(string): TTime` | `TimeToStr` and `StrToTime`. |
| `Explicit(THours/TMinutes/TSeconds/TMilliseconds): TTime` | The time at that many units after midnight; raises `TimeRange` if it is not within one day. |
| `Explicit(TTime): THours/TMinutes/TSeconds/TMilliseconds` | Whole units elapsed since midnight, truncated: for 08:30:15.250 `THours` is 8, `TMinutes` is 510, `TSeconds` is 30615, `TMilliseconds` is 30615250. |

Date-and-time operands do not combine silently. `Date + Time` and `Time + Time` do not compile.

### Example

```pascal
var
  Meeting: Chrono.TTime;
begin
  Meeting := Chrono.TTime.Create(7, 45, 0);
  if Meeting < Chrono.THours(8) then
    Writeln('Too early');
  Meeting := Meeting + Chrono.TMinutes(30);          // 08:15:00
  Writeln(Meeting.ISO);                              // 08:15:00
  Writeln((Chrono.TTime.Create(23, 0, 0) + Chrono.THours(2)).ISO);  // 01:00:00
  Writeln((Chrono.TTime.Create(9, 0, 0) - Chrono.TTime.Create(8, 30, 0)).ToString);  // 00:30:00.000
end;
```

---

## 4. `TDateTime`

A date and a time kept as two separate fields (`TDate` + `TTime`), unlike `System.TDateTime`, which is one floating-point number. Pointer type: `PDateTime`.

### Interface

```pascal
TDateTime = record
  // construction
  constructor Create(const Value: TDateTime); overload;
  constructor Create(const Date: TDate; const Time: TTime); overload;
  constructor Create(const Value: TDate); overload;
  constructor Create(const Value: TTime); overload;
  constructor Create(const Value: System.TDateTime); overload;
  class function Now: TDateTime; static;
  class function Zero: TDateTime; static;

  // parts
  property  Date: TDate read write;
  property  Time: TTime read write;
  function  WithDate(const Value: TDate): TDateTime;
  function  WithTime(const Value: TTime): TDateTime;
  function  StartOfDay: TDateTime;
  function  EndOfDay: TDateTime;

  // arithmetic
  function  Plus(const D: TDuration): TDateTime; overload;
  function  Plus(const P: TPeriod): TDateTime; overload;
  function  Minus(const D: TDuration): TDateTime; overload;
  function  Minus(const P: TPeriod): TDateTime; overload;
  // from TDurationHelper: TDuration.Between(A, B: TDateTime)

  // text
  property  ISO: string read write;
  function  ToString: string; overload;
  function  ToString(const FormatSettings: TFormatSettings): string; overload;
  function  Format(const Format: string): string; overload;
  function  Format(const Format: string; const FormatSettings: TFormatSettings): string; overload;
  procedure Parse(const Value: string); overload;
  procedure Parse(const Value: string; const FormatSettings: TFormatSettings); overload;
  function  TryParse(const Value: string): Boolean; overload;
  function  TryParse(const Value: string; const FormatSettings: TFormatSettings): Boolean; overload;
  function  TryParseISO(const Value: string): Boolean;

  // operators: arithmetic, comparisons, conversions (tables below)
end;
```

### Construction

**`Create(Date, Time)`** — The pair, with no validation beyond that of the parts.

**`Create(Value: TDate)`** — **Midnight** of the date (`Chrono.TDateTime(Date)` is the same).

**`Create(Value: TTime)`** — The time of day on **today's** date. Reads the system clock.

**`Create(Value: TDateTime)`** — Copy.

**`Create(Value: System.TDateTime)`** — Converts a floating-point date-time, rounding to the millisecond before splitting (see the RTL rules). Raises `EConvertError` outside the supported range.

**`Now`** — The current local date and time with milliseconds.

**`Zero`** — `TDate.Zero` and `TTime.Zero`; the value of an uninitialized `TDateTime`. Not a real moment.

### Parts

**`Date`, `Time`** — Read/write components.

**`WithDate(Value)`**, **`WithTime(Value)`** — Copies with one part replaced.

**`StartOfDay`** — `00:00:00.000` of the same date. **`EndOfDay`** — `23:59:59.999` of the same date; convenient for inclusive range queries.

### Arithmetic

**`Plus(Duration)`**, **`Minus(Duration)`** — Exact shifts. Whole days of the duration move the date, the remainder moves the time, carrying across midnight. Equivalent to `+` and `-`. Raises `EConvertError` (`DateRange`) if the date leaves 0001-01-01..9999-12-31.

**`Plus(Period)`**, **`Minus(Period)`** — Calendar shifts. The period is applied to the date by the [`TDate` rules](Date.md#12-tdate) (months clamp to month end); the time of day is unchanged.

| Expression | Result |
|---|---|
| `DateTime + TDuration`, `DateTime - TDuration` | Exact shift. Named units `THours`, `TMinutes`, `TSeconds`, `TMilliseconds` convert implicitly to `TDuration`. |
| `DateTime + TPeriod`, `DateTime - TPeriod` | Calendar shift. `TYears`, `TMonths`, `TDays` convert implicitly to `TPeriod`. |
| `DateTime - DateTime` | `TDuration`, the exact difference (`TDuration.Between(B, A)`). |
| Comparisons | By date, then by time. |

The two shifts differ:

```pascal
Start := Chrono.TDateTime.Create(Chrono.TDate.Create(2024, 3, 30), Chrono.TTime.Create(22, 0, 0));
Start + Chrono.TPeriod.FromMonths(1);    // 2024-04-30 22:00  (calendar)
Start + Chrono.TDuration.FromDays(30);   // 2024-04-29 22:00  (exact)
Start + Chrono.TDuration.FromHours(36);  // 2024-04-01 10:00
```

### Text

**`ISO: string`** — `YYYY-MM-DDTHH:MM:SS[.mmm]` of the **local** date and time, with a literal `T`. The offset is not part of the text; use `TTimeZone` to convert to or from UTC. Writing accepts exactly this shape (19..23 characters); anything else raises `EConvertError` (RTL message `SInvalidDateTime`).

**`TryParseISO(Value)`** — Non-raising form; on failure the previous value is preserved.

**`ToString`** — `DateTimeToStr` with the names of `Chrono.Locale`. **`ToString(FormatSettings)`** — Names unchanged.

**`Format(Mask)`** — `FormatDateTime` with the names of `Chrono.Locale`, genitive month names after a day number as for `TDate.Format`. **`Format(Mask, FormatSettings)`** — Names of `FormatSettings` as they are.

**`Parse`**, **`TryParse`** — RTL `StrToDateTime` / `TryStrToDateTime`, with or without `FormatSettings`. A string with only a date gives midnight.

### Conversions

| Operator | Behavior |
|---|---|
| `Implicit(System.TDateTime): TDateTime` | Rounds to the millisecond then splits; range-checked. |
| `Implicit(TDateTime): System.TDateTime` | See the RTL rules; dates before 1899-12-30 subtract the time fraction. |
| `Implicit(TTimeStamp): TDateTime` / `Implicit(TDateTime): TTimeStamp` | Range-checked / copied directly. |
| `Explicit(TDateTime): Variant` | A `varDate` value. There is **no** `Variant → TDateTime` operator. |
| `Explicit(TDateTime): string`, `Explicit(string): TDateTime` | `ToString` and `Parse`. |
| `Explicit(TDateTime): TDate` | Drops the time. |
| `Explicit(TDateTime): TTime` | Drops the date. |
| `Explicit(TDate): TDateTime` | Midnight of the date. |

---

## 5. `TTimeZone`

A fixed offset from UTC in minutes, between −24 and +24 hours. Type of the offset: `TTimeZoneBias = -24 * 60 .. 24 * 60`.

**The sign of `Bias` is inverted.** A positive `Bias` means a zone *west* of UTC (shown with a minus sign). `+03:00` has `Bias = -180`; `-05:00` has `Bias = 300`. Local time is `UTC - Bias`. This matches the Windows `TIME_ZONE_INFORMATION.Bias` field.

### Interface

```pascal
TTimeZone = record
  property  Bias: TTimeZoneBias read write;
  property  MIME: string read;
  function  TryParse(const Value: string): Boolean;
  function  ToUTC(const Local: TDateTime): TDateTime;
  function  FromUTC(const UTC: TDateTime): TDateTime;
  class function System: TTimeZone; static;
  class procedure Register(const Code: string; Bias: TTimeZoneBias); static;
  class operator Explicit(const A: TTimeZone): string;
  class operator Explicit(const A: string): TTimeZone;
  class operator Explicit(const A: TTimeZone): TTimeZoneBias;
  class operator Explicit(const A: TTimeZoneBias): TTimeZone;
  class operator Subtract(const L, R: TTimeZone): TMinutes;
end;
```

### Members

**`Bias`** — The offset in minutes west of UTC. Read/write; the setter does not range-check beyond the subrange type.

**`MIME`** — The RFC 5322 form `+HHMM` or `-HHMM` without a colon. Use `string(Zone)` for `+HH:MM`.

**`TryParse(Value): Boolean`** — Accepts the positional forms `+HH`, `+HHMM`, `+HH:MM` (also with `-`) and the registered names. An **empty string** sets `Bias` to 0 and returns `True`. Returns `False` and leaves the value unchanged for a non-digit, minutes above 59, a total above 24 hours, or an unknown name. Names are case-insensitive (`'utc'`, `'z'`).

**`ToUTC(Local): TDateTime`** — Converts a local date-time of this zone to UTC by adding `Bias` minutes. Carries across day boundaries; raises `EConvertError` if the result leaves the supported range.

**`FromUTC(UTC): TDateTime`** — The inverse: subtracts `Bias` minutes.

**`System`** — The zone of the current OS settings, including daylight saving time in effect now. Windows: `Bias` plus `StandardBias` or `DaylightBias`; POSIX: derived from `tm_gmtoff`.

**`Register(Code, Bias)`** — Adds or replaces a named zone. The registry is not protected against concurrent changes: register zones at program start. Predefined names: `UT`, `UTC`, `GMT`, `Z` (bias 0), the military letters `A..I`, `K..M` (east, `A` = +01:00 … `M` = +12:00) and `N..Y` (west, `N` = −01:00 … `Y` = −12:00); `J` is not used.

### Operators

| Operator | Behavior |
|---|---|
| `Explicit(TTimeZone): string` | `+HH:MM` / `-HH:MM`. |
| `Explicit(string): TTimeZone` | Same as `TryParse`, but raises `EConvertError` (`InvalidTimeZone`, argument: the text) on failure. |
| `Explicit(TTimeZone): TTimeZoneBias`, `Explicit(TTimeZoneBias): TTimeZone` | Convert to and from the raw bias. |
| `Zone - Zone` | `TMinutes`, the difference of the biases. |

```pascal
Local.ISO := '2025-01-01T00:15:30.007';
Offset := Chrono.TTimeZone('+05:30');
UTC := Offset.ToUTC(Local);       // 2024-12-31T18:45:30.007
Local := Offset.FromUTC(UTC);
```

Note that `ToUTC` of a `+05:30` zone has `Bias = -330`, so it *subtracts* 5 h 30 min from the local reading (the same result as the example, where the date moves to the previous day).

---

## 6. ISO 8601 and MIME exchange formats

| Type | Property | Shape | Locale-independent |
|---|---|---|---|
| `TDate` | `ISO` | `YYYY-MM-DD` | Yes |
| `TTime` | `ISO` | `HH:MM:SS`, `HH:MM:SS.f` … `.fff` on input; `.mmm` appended on output when milliseconds ≠ 0 | Yes |
| `TDateTime` | `ISO` | `YYYY-MM-DDTHH:MM:SS[.mmm]` (local) | Yes |
| `TTime` | `MIME` | RFC 5322 `HH:MM:SS` on output; `HH[:MM[:SS]][ AM|PM]` on input | Yes |
| `TTimeZone` | `MIME`, `string()` | `+HHMM` and `+HH:MM` | Yes |

All three `ISO` properties have a non-raising `TryParseISO` that preserves the previous value on failure.

---

## 7. Members of the `Chrono` namespace record that concern time

| Member | Description |
|---|---|
| `Chrono.Time: TTime` | The current time of day (`TTime.Now`). |
| `Chrono.Now: TDateTime` | The current local date and time (`TDateTime.Now`). |
| `Chrono.TTimePart` | Enumeration `Hour, Minute, Second, Millisecond`. Its helper `TTimePartHelper` adds `GetName` and `GetShortName`, the names in `Chrono.Locale`. See [Periods and durations](PeriodsAndDurations.md#2-tdatepart-and-ttimepart). |

---

## 8. Index of this page

`Bias` — [5](#5-ttimezone) · `Create` — [3](#3-ttime), [4](#4-tdatetime) · `Date` — [4](#4-tdatetime) · `Decode`, `Encode` — [3](#3-ttime) · `EndOfDay`, `StartOfDay` — [4](#4-tdatetime) · `Format` — [3](#3-ttime), [4](#4-tdatetime) · `FromUTC`, `ToUTC` — [5](#5-ttimezone) · `Hour`, `Minute`, `Second`, `Millisecond` — [3](#3-ttime) · `IsValid` — [3](#3-ttime) · `ISO` — [3](#3-ttime), [4](#4-tdatetime), [6](#6-iso-8601-and-mime-exchange-formats) · `MIME` — [3](#3-ttime), [5](#5-ttimezone) · `Minus`, `Plus` — [4](#4-tdatetime) · `Now` — [3](#3-ttime), [4](#4-tdatetime), [7](#7-members-of-the-chrono-namespace-record-that-concern-time) · `Parse`, `TryParse` — [3](#3-ttime), [4](#4-tdatetime), [5](#5-ttimezone) · `Register` — [5](#5-ttimezone) · `System` (`TTimeZone`) — [5](#5-ttimezone) · `Time` — [4](#4-tdatetime), [7](#7-members-of-the-chrono-namespace-record-that-concern-time) · `ToString` — [3](#3-ttime), [4](#4-tdatetime) · `TryCreate` — [3](#3-ttime) · `TryParseISO` — [3](#3-ttime), [4](#4-tdatetime) · `WithDate`, `WithTime` — [4](#4-tdatetime) · `Zero` — [3](#3-ttime), [4](#4-tdatetime)
