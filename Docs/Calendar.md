# Calendar

[Reference home](README.md) · [Dates](Date.md) · [Times](Time.md) · [Periods and durations](PeriodsAndDurations.md) · **Calendar** · [Internationalization](Internationalization.md)

This page describes business calendars: which days are working days, weekends or holidays, and how to move and count in working days. The types are the interface `ICalendarProvider`, the class `TBasicCalendar`, the sorted flag list `TDateFlags`, the default calendar (`DefaultCalendar`, `SetDefaultCalendar`) and the namespace functions `Chrono.AddWorkingDays` and `Chrono.CountWorkingDays`.

The calendar *structure* itself (leap years, month lengths, weekdays, ISO weeks, the first day of the week) is described in [Dates](Date.md).

## Contents

1. [Concepts](#1-concepts)
2. [RTL compatibility rules](#2-rtl-compatibility-rules)
3. [`ICalendarProvider`](#3-icalendarprovider)
4. [`TBasicCalendar`](#4-tbasiccalendar)
5. [`TDateFlags`](#5-tdateflags)
6. [The default calendar](#6-the-default-calendar)
7. [`Chrono.AddWorkingDays` and `Chrono.CountWorkingDays`](#7-chronoaddworkingdays-and-chronocountworkingdays)
8. [Writing your own calendar](#8-writing-your-own-calendar)
9. [Index of this page](#9-index-of-this-page)

---

## 1. Concepts

A **working day** is a date on which work happens. Three questions are asked about a date:

| Question | Method | Meaning |
|---|---|---|
| Is it a weekend? | `IsWeekEnd` | Falls on a non-working day of the week. |
| Is it a holiday? | `IsHoliday` | A public or company holiday. |
| Is it a working day? | `IsWorkDay` | The final answer: normally "not a weekend and not a holiday", but a calendar may override it for particular dates (a working Saturday, a day off between holidays). |

The default rules are Saturday and Sunday as weekends. The weekend is **not** derived from `Chrono.FirstDayOfWeek` or from the OS locale.

The calendar is queried through the interface `ICalendarProvider`. The library ships the implementation `TBasicCalendar`; you can derive from it or implement the interface yourself.

---

## 2. RTL compatibility rules

> The same section appears on every page; each lists the rules that apply to the types described there.

**Reference counting.** `TBasicCalendar` descends from `System.TInterfacedObject`, so it follows the RTL rules for interface-reference-counted objects:

- Once an interface reference to the object exists, the object is destroyed when the last interface reference goes away. **Never call `Free`** on a `TBasicCalendar` that has been assigned to an `ICalendarProvider` variable.
- If you keep both an object reference (to configure holidays) and an interface reference (to pass around), keep the interface reference alive for as long as you use the object reference; the object is owned by the interface. The usual pattern is:

  ```pascal
  Company := Chrono.TBasicCalendar.Create;      // object reference for configuration
  Calendar := Company;                          // interface reference owns the object
  ```
- Do not mix: creating an object, assigning it to an interface variable, letting that variable go out of scope, and then using the object reference leads to a dangling pointer.
- `SetDefaultCalendar(nil)` creates a fresh `TBasicCalendar` held by the module-level interface variable.

**GUID.** The interface has the GUID `{12C1FBB9-A4DC-439B-B39F-5ACB6B3210F6}`, so `Supports(Obj, ICalendarProvider)` and `as` casts work as for any RTL interface.

**No generic collections.** `TDateFlags` has the method names of `System.Generics.Collections.TDictionary<Integer, Boolean>` (`TryGetValue`, `AddOrSetValue`, `ContainsKey`, `Remove`, `Clear`, `Count`) but is **not** a `TDictionary`. It does not use `System.Generics.Collections`, does not support enumeration with `for … in`, has no `Items[]`, `Keys` or `Values`, and does not implement `TEnumerable`. Code that cast `Holidays` to `TDictionary<Integer, Boolean>` must be changed.

**Date type.** The calendar methods take `Chrono.TDate`. A `System.TDateTime` is converted explicitly: `Calendar.IsWorkDay(Chrono.TDate(SomeDateTime))`; the time part is discarded.

**Threads.** Querying a calendar from several threads is safe if nobody changes it at the same time: `TBasicCalendar` and `TDateFlags` have no locking. Configure the calendar before sharing it, or guard modification with your own lock. `DefaultCalendar` and `SetDefaultCalendar` read and write a plain module-level interface variable; set it once at startup.

**Exceptions.** Date arithmetic that leaves 0001-01-01..9999-12-31 raises `EConvertError` (see `AddWorkingDays`). The calendar classes do not raise by themselves.

**Units.** The calendar code uses only `ChronoTypes` and `System.SysUtils` (`FreeAndNil`). No `System.Classes`.

---

## 3. `ICalendarProvider`

```pascal
ICalendarProvider = interface
  ['{12C1FBB9-A4DC-439B-B39F-5ACB6B3210F6}']
  function IsWorkDay(const Date: Chrono.TDate): Boolean;
  function IsWeekEnd(const Date: Chrono.TDate): Boolean;
  function IsHoliday(const Date: Chrono.TDate): Boolean;
end;
```

A provider of calendar information. Implement it to plug in your own business calendar, for example one that knows regional holidays and moved working days.

**`IsWorkDay(Date)`** — `True` if `Date` is a working day. This is the method used by `AddWorkingDays` and `CountWorkingDays`; the other two are informational.

**`IsWeekEnd(Date)`** — `True` if the date falls on a regular weekly day off.

**`IsHoliday(Date)`** — `True` if the date is a holiday.

The three methods are independent: a provider is free to define `IsWorkDay` without consulting the other two.

---

## 4. `TBasicCalendar`

The basic calendar: weekends are Saturday and Sunday; holidays and explicit working-day overrides are stored in `TDateFlags` lists and set through the indexed properties `Holiday[]` and `WorkDay[]`.

### Interface

```pascal
TBasicCalendar = class(TInterfacedObject, ICalendarProvider)
protected
  property  Holidays: TDateFlags read;
  property  WorkDays: TDateFlags read;
public
  constructor Create;
  destructor Destroy; override;
  function  IsWorkDay(const Date: Chrono.TDate): Boolean; virtual;
  function  IsWeekEnd(const Date: Chrono.TDate): Boolean; virtual;
  function  IsHoliday(const Date: Chrono.TDate): Boolean; virtual;
  procedure ClearWorkDay(const Date: Chrono.TDate);
  property  Holiday[const Date: Chrono.TDate]: Boolean read write;
  property  WorkDay[const Date: Chrono.TDate]: Boolean read write;
end;
```

### Members

**`Create`** — Creates an empty calendar: no holidays, no overrides, Saturday and Sunday are weekends.

**`Destroy`** — Frees the two flag lists. Called by the reference counting of the interface; do not call `Free` yourself once an interface reference exists.

**`IsWorkDay(Date)`** *(virtual)* — The decision order matters:

1. If `WorkDay[Date]` has been set (to `True` or `False`), that value is returned. An explicit override takes precedence over both automatic checks.
2. Otherwise the result is `not IsWeekEnd(Date) and not IsHoliday(Date)`.

**`IsWeekEnd(Date)`** *(virtual)* — `True` for Saturday and Sunday. Override it for a different weekend (for example Friday and Saturday).

**`IsHoliday(Date)`** *(virtual)* — The value of `Holiday[Date]`: `True` only for dates marked as holidays.

**`Holiday[Date]: Boolean`** — Reads or sets the holiday flag of a date. Setting `True` marks a holiday. Setting `False` stores an explicit "not a holiday" entry, which has the same effect as no entry. Reading an unmarked date gives `False`.

**`WorkDay[Date]: Boolean`** — The explicit working-day override of a date. Setting `True` makes the date a working day even on a weekend or a holiday (a working Saturday). Setting `False` makes it a non-working day even on a regular Monday (a bridge day). **Reading** returns `False` when no override is stored, so the getter cannot tell "no override" from "overridden to non-working"; use `IsWorkDay` for the final answer, and `WorkDays.ContainsKey` inside a descendant when the difference matters.

**`ClearWorkDay(Date)`** — Removes the override of a date, restoring the usual weekday and holiday rules. Does nothing if there is none.

**`Holidays`, `WorkDays`** *(protected)* — The two `TDateFlags` lists, for descendants. Keys are day numbers: `Integer(Date)`.

### Example

```pascal
var
  Company: Chrono.TBasicCalendar;
  Calendar: Chrono.ICalendarProvider;
begin
  Company := Chrono.TBasicCalendar.Create;
  Calendar := Company;                                   // the interface owns the object
  Company.Holiday[Chrono.TDate.Create(2024, 12, 25)] := True;
  Company.WorkDay[Chrono.TDate.Create(2024, 12, 28)] := True;   // a working Saturday

  Writeln(Calendar.IsWorkDay(Chrono.TDate.Create(2024, 12, 25)));  // FALSE
  Writeln(Calendar.IsWorkDay(Chrono.TDate.Create(2024, 12, 28)));  // TRUE
end;
```

---

## 5. `TDateFlags`

A set of dates, each with a `Boolean` value, used by `TBasicCalendar`. The entries are kept in one sorted array, so a lookup is a binary search over contiguous memory. Keys are day numbers (`Integer(Date)`, the `TTimeStamp.Date` scale). `TDateFlags` is a class (`TObject` descendant) and must be freed by its owner.

### Interface

```pascal
TDateFlags = class
public
  function  TryGetValue(const Key: Integer; out Value: Boolean): Boolean;
  procedure AddOrSetValue(const Key: Integer; const Value: Boolean);
  function  ContainsKey(const Key: Integer): Boolean;
  procedure Remove(const Key: Integer);
  procedure Clear;
  property  Count: Integer read;
end;
```

### Members

**`TryGetValue(Key; out Value): Boolean`** — Returns `True` and the stored value if the key is present. Otherwise returns `False` and sets `Value` to `False`.

**`AddOrSetValue(Key, Value)`** — Inserts the key (keeping the array sorted) or replaces its value. Insertion costs a memory move of the entries after it; lookups are logarithmic.

**`ContainsKey(Key): Boolean`** — `True` if the key is present, whatever its value.

**`Remove(Key)`** — Deletes the key; does nothing if it is absent.

**`Clear`** — Deletes all entries and releases the array.

**`Count`** — The number of entries (including entries with the value `False`).

---

## 6. The default calendar

```pascal
function DefaultCalendar: Chrono.ICalendarProvider;
procedure SetDefaultCalendar(const Value: Chrono.ICalendarProvider);
```

Both are declared at unit level, outside the `Chrono` record.

**`DefaultCalendar`** — The calendar used by `Chrono.AddWorkingDays` and `Chrono.CountWorkingDays` when no calendar is passed. It is a plain `TBasicCalendar` (Saturday and Sunday weekends, no holidays) until replaced.

**`SetDefaultCalendar(Value)`** — Replaces the default calendar. Passing `nil` installs a fresh, empty `TBasicCalendar`. The previous calendar is released by reference counting.

To give the whole program one set of holidays, create a calendar at startup, fill it and pass it to `SetDefaultCalendar`.

---

## 7. `Chrono.AddWorkingDays` and `Chrono.CountWorkingDays`

```pascal
class function AddWorkingDays(const Date: Chrono.TDate; Count: Integer;
  const Calendar: ICalendarProvider = nil): Chrono.TDate; static;
class function CountWorkingDays(const Dates: Chrono.TDate.TSequence;
  const Calendar: ICalendarProvider = nil): Integer; static;
```

**`AddWorkingDays(Date, Count, Calendar)`** — Moves by `Count` working days: forward for a positive count, backward for a negative one. Counting starts on the next (or previous) day, so the starting date is never counted, whether or not it is itself a working day. A zero count returns `Date` unchanged. `Calendar = nil` means `DefaultCalendar`.

The routine steps one date at a time and asks `IsWorkDay` for each, so its cost is proportional to the number of calendar days crossed. A calendar that never reports a working day makes it loop until the date leaves the supported range, when `EConvertError` (`DateRange`) is raised.

**`CountWorkingDays(Dates, Calendar)`** — Counts the working dates in an inclusive date sequence (`TDate.Sequence(First, Last)`, `TMonth.Sequence(Year)`, `TYear.Dates`, …). Both endpoints are counted when they are working days. An empty (reversed) sequence gives 0.

```pascal
Writeln(Chrono.AddWorkingDays(Chrono.TDate.Create(2024, 12, 24), 1, Calendar).ISO);
Writeln(Chrono.CountWorkingDays(Chrono.TDate.Sequence(
  Chrono.TDate.Create(2024, 12, 1), Chrono.TDate.Create(2024, 12, 31)), Calendar));
```

---

## 8. Writing your own calendar

**Derive from `TBasicCalendar`** when the rules differ only in details: override `IsWeekEnd` (different weekend), `IsHoliday` (computed holidays such as "the last Monday of May"), or `IsWorkDay` (a completely different decision). The `Holidays` and `WorkDays` lists remain available to descendants.

```pascal
type
  TGulfCalendar = class(Chrono.TBasicCalendar)
  public
    function IsWeekEnd(const Date: Chrono.TDate): Boolean; override;
  end;

function TGulfCalendar.IsWeekEnd(const Date: Chrono.TDate): Boolean;
begin
  Result := (Date.Weekday = Chrono.Friday) or (Date.Weekday = Chrono.Saturday);
end;
```

**Implement `ICalendarProvider`** when the data comes from elsewhere (a service, a database). Derive from `TInterfacedObject` to get reference counting. Only `IsWorkDay` matters for `AddWorkingDays` and `CountWorkingDays`.

Because `IsWorkDay` of `TBasicCalendar` is virtual and calls the virtual `IsWeekEnd` and `IsHoliday`, overriding one of those changes the result of `IsWorkDay` as well, unless an explicit `WorkDay[]` override exists for the date.

---

## 9. Index of this page

`AddOrSetValue` — [5](#5-tdateflags) · `AddWorkingDays` — [7](#7-chronoaddworkingdays-and-chronocountworkingdays) · `Clear` — [5](#5-tdateflags) · `ClearWorkDay` — [4](#4-tbasiccalendar) · `ContainsKey` — [5](#5-tdateflags) · `Count` — [5](#5-tdateflags) · `CountWorkingDays` — [7](#7-chronoaddworkingdays-and-chronocountworkingdays) · `DefaultCalendar` — [6](#6-the-default-calendar) · `Holiday` — [4](#4-tbasiccalendar) · `Holidays` — [4](#4-tbasiccalendar) · `ICalendarProvider` — [3](#3-icalendarprovider) · `IsHoliday`, `IsWeekEnd`, `IsWorkDay` — [3](#3-icalendarprovider), [4](#4-tbasiccalendar) · `Remove` — [5](#5-tdateflags) · `SetDefaultCalendar` — [6](#6-the-default-calendar) · `TBasicCalendar` — [4](#4-tbasiccalendar) · `TDateFlags` — [5](#5-tdateflags) · `TryGetValue` — [5](#5-tdateflags) · `WorkDay`, `WorkDays` — [4](#4-tbasiccalendar)
