# Internationalization

[Reference home](README.md) · [Dates](Date.md) · [Times](Time.md) · [Periods and durations](PeriodsAndDurations.md) · [Calendar](Calendar.md) · **Internationalization**

This page describes how Chrono produces text in different languages: the `Chrono.TLocale` class, the global `Chrono.Locale`, the key set, the 46 language units and how to write your own locale. It also explains which operations use `Chrono.Locale` and which use the RTL `FormatSettings`.

## Contents

1. [Concepts](#1-concepts)
2. [RTL compatibility rules](#2-rtl-compatibility-rules)
3. [`Chrono.TLocale`](#3-chronotlocale)
4. [The key set](#4-the-key-set)
5. [`Chrono.Locale`](#5-chronolocale)
6. [Genitive month names](#6-genitive-month-names)
7. [Which members use the locale and which use `FormatSettings`](#7-which-members-use-the-locale-and-which-use-formatsettings)
8. [Language units](#8-language-units)
9. [Building your own locale](#9-building-your-own-locale)
10. [Error messages](#10-error-messages)
11. [Index of this page](#11-index-of-this-page)

---

## 1. Concepts

The texts that Chrono produces itself are:

- full, genitive and short **month names**;
- full and short **weekday names**;
- full and short **names of date and time units** (year, quarter, month, week, day; hour, minute, second, millisecond);
- **error messages**.

All of them come from the current locale, `Chrono.Locale`. A locale never changes after it is created, so threads read it without locking, and switching the current locale is a single assignment.

By default `Chrono.Locale` is `Chrono.TLocale.System`: month and weekday names come from the RTL's global `FormatSettings` (that is, from the OS) and everything else is English. Other languages come in separate units, one per language, so a program only carries the languages it uses.

Number formats, date and time separators, the order of day, month and year in a date, and AM/PM markers are **not** part of a Chrono locale. They remain the business of the RTL `FormatSettings`.

---

## 2. RTL compatibility rules

> The same section appears on every page; each lists the rules that apply to the types described there.

**What the RTL still decides.** Chrono's locale supplies *names*. The following always come from `System.SysUtils.FormatSettings` (or from the `TFormatSettings` record you pass): `DateSeparator`, `TimeSeparator`, `ShortDateFormat`, `LongDateFormat`, `ShortTimeFormat`, `LongTimeFormat`, `TimeAMString`, `TimePMString`, `TwoDigitYearCenturyWindow`, the decimal separator, and so on.

**Names are injected into a copy of `FormatSettings`.** `TLocale.Apply` copies a `TFormatSettings` record and overwrites only `LongMonthNames`, `ShortMonthNames`, `LongDayNames` and `ShortDayNames`. The global `FormatSettings` is never modified, so other code (including other threads and the RTL's own `DateToStr`) is not affected by `Chrono.Locale`.

**Case-insensitive comparison.** Name parsing (`TMonth.Parse`, `TWeekday.Parse`) compares with the RTL function `AnsiSameText`, so the case mapping is the RTL's (the operating system's) and Chrono adds no rules of its own.

**`TLocale.System` follows `FormatSettings` dynamically.** If your program changes the global `FormatSettings` month or weekday names, `TLocale.System` reflects the change at once, because it reads the global record each time it is asked for a name. Its genitive month names equal the nominative names.

**Resource strings.** A few messages use RTL resource strings (`SInvalidDate`, `SInvalidTime`, `SInvalidDateTime`), so they follow the RTL's resource language and **not** `Chrono.Locale`. They are listed in [section 10](#10-error-messages).

**Exceptions.** Locale errors are `EConvertError` like the rest of the library. Creating a locale does not raise for a missing text; it falls back to the base locale and records the key in `MissingKeys`.

**`TFunc<string, string>`.** The lookup function passed to `TLocale.Create` has the type `System.SysUtils.TFunc<string, string>`. Anonymous methods and method references work; a plain procedure must have exactly the signature `function (Key: string): string` — **without `const`**, because that is the signature of `TFunc<string, string>`.

**Object lifetime.** `TLocale` is a regular class (`TObject`). The two built-in locales belong to the library and are freed in its `finalization`. Free your own locales yourself, but only after they stop being `Chrono.Locale` and no thread uses them. Freeing the current locale makes `Chrono.Locale` switch back to `TLocale.System`.

**Units.** A language unit uses only `ChronoTypes`. It creates its locale in `initialization` and frees it in `finalization`.

---

## 3. `Chrono.TLocale`

The texts of the library in one language. Declared inside the `Chrono` record: `Chrono.TLocale`.

### Interface

```pascal
TLocale = class
public type
  TError = (InvalidTimeZone, InvalidQuarter, InvalidMonthName, InvalidWeekdayName,
            InvalidYear, InvalidMonth, InvalidDay, InvalidQuarterNumber, InvalidWeekday,
            InvalidDate, InvalidDayOfYear, DateRange, InvalidTime, TimeRange);
public
  constructor Create(const Name: string; const Base: TLocale; const Lookup: TFunc<string, string>);
  destructor Destroy; override;
  class function Keys: TArray<string>; static;
  function  MissingKeys: TArray<string>;
  function  MonthName(const Month: TMonthNum): string;
  function  GenitiveMonthName(const Month: TMonthNum): string;
  function  ShortMonthName(const Month: TMonthNum): string;
  function  DayName(const Day: TWeekdayNum): string;
  function  ShortDayName(const Day: TWeekdayNum): string;
  function  PartName(const Part: TDatePart; const Short: Boolean = False): string; overload;
  function  PartName(const Part: TTimePart; const Short: Boolean = False): string; overload;
  function  ErrorText(const Error: TError): string;
  function  Apply(const FormatSettings: TFormatSettings; const Format: string): TFormatSettings;
  property  Name: string read;
  class property English: TLocale read;
  class property System: TLocale read;
end;
```

### Members

**`Create(Name, Base, Lookup)`** — Builds a locale. For each of the 82 keys the text is `Lookup(Key)`. The text of `Base` is used instead (and the key is recorded in `MissingKeys`) when:

- `Lookup` is `nil`;
- `Lookup` returns an empty string for the key; or
- the text is an error message whose `Format` arguments differ from those of the base text (the argument *types* are compared, in any order; see [section 10](#10-error-messages)).

`Base = nil` means `TLocale.English`. `Name` is a label you choose (the shipped locales use ISO 639 language codes such as `'de'`).

**`Destroy`** — If the locale being destroyed is the current `Chrono.Locale`, the current locale is switched back to `TLocale.System` first.

**`Keys`** — The keys of all 82 texts, in the fixed order given in [section 4](#4-the-key-set).

**`MissingKeys`** — A copy of the list of keys whose texts came from the base locale. It is empty when a translation is complete, which makes it a check for a table of your own: a forgotten or misspelt key shows up there.

**`MonthName(Month)`** — The full month name standing alone: `'October'`, `'Октябрь'`. `Month` is 1..12.

**`GenitiveMonthName(Month)`** — The full month name that follows a day number: `'27 октября'`. In languages without cases it equals `MonthName`.

**`ShortMonthName(Month)`** — The short month name: `'Oct'`.

**`DayName(Day)`**, **`ShortDayName(Day)`** — The full and short weekday names. `Day` uses Chrono numbering (1 = Sunday, 7 = Saturday), the same as the index of `LongDayNames`, whatever the first day of the week.

**`PartName(Part, Short = False)`** — The name of a date unit (`TDatePart`) or of a time unit (`TTimePart`): full (singular) or, when `Short` is `True`, abbreviated. `TDatePart.GetName`, `GetShortName` and `TPeriod.ToString` use it.

**`ErrorText(Error)`** — The `Format` string of an error message. Pass it to `Format` or `EConvertError.CreateFmt` with the arguments listed in [section 10](#10-error-messages).

**`Apply(FormatSettings, Format)`** — Returns a copy of `FormatSettings` whose month and weekday names are those of this locale, for use with `FormatDateTime` and the mask `Format`. When the mask puts a day number next to a full month name (`d mmmm`), `LongMonthNames` holds the genitive names; otherwise the nominative names. `ShortMonthNames`, `LongDayNames` and `ShortDayNames` are always replaced. Nothing else is changed.

**`Name`** — The name given at creation (`'en'`, `'system'` or your own).

**`English`** *(class property)* — The built-in English locale, independent of OS settings.

**`System`** *(class property)* — The default locale: month and weekday names of the global `FormatSettings`, nominative = genitive month names, English for everything else (unit names, errors).

---

## 4. The key set

There are 82 text keys. They are listed in this fixed order by `TLocale.Keys`.

| Group | Indexes | Key pattern | Example |
|---|---|---|---|
| Full month names | 0–11 | `month.<month>` | `month.october` |
| Genitive month names | 12–23 | `month.<month>.genitive` | `month.october.genitive` |
| Short month names | 24–35 | `month.<month>.short` | `month.october.short` |
| Full weekday names | 36–42 | `weekday.<day>` | `weekday.monday` |
| Short weekday names | 43–49 | `weekday.<day>.short` | `weekday.monday.short` |
| Date unit names | 50–54 | `part.<unit>` | `part.year` |
| Short date unit names | 55–59 | `part.<unit>.short` | `part.year.short` |
| Time unit names | 60–63 | `part.<unit>` | `part.hour` |
| Short time unit names | 64–67 | `part.<unit>.short` | `part.hour.short` |
| Error messages | 68–81 | `error.<error>` | `error.date-range` |

`<month>` is `january` … `december`; `<day>` is `sunday` … `saturday` (the order of `LongDayNames`); date units are `year`, `quarter`, `month`, `week`, `day`; time units are `hour`, `minute`, `second`, `millisecond`.

---

## 5. `Chrono.Locale`

```pascal
class property Locale: TLocale read write;   // member of Chrono
```

The locale used by every method that has no `FormatSettings` parameter.

- Until a program assigns another one it is `TLocale.System`.
- Assigning `nil` restores `TLocale.System`.
- Assignment is a single pointer write; readers never see a half-built locale.
- Chrono does not take ownership of the assigned locale. The language units own theirs.

```pascal
uses
  ChronoTypes, ChronoTypes.Russian;
...
  Chrono.Locale := RussianLocale;
  Writeln(Chrono.TDate.Create(2026, 10, 27).Format('d mmmm yyyy')); // 27 октября 2026
  Writeln(Chrono.TDate.Create(2026, 10, 27).Format('mmmm yyyy'));   // Октябрь 2026
  Writeln(Chrono.TPeriod.Create(1, 3, 10).ToString);                // 1г 3мес 10дн
  Chrono.TDate.Create(2023, 2, 29);        // EConvertError: Неверная дата: год 2023, месяц 2, день 29
```

---

## 6. Genitive month names

In many languages a month name changes when it follows a day number. Chrono applies the rule Windows uses:

- A mask that contains a day number (`d` or `dd`) and a full month name (`mmmm`) uses **genitive** names: `'d mmmm'` → `'27 октября'`.
- Any other mask uses the nominative: `'mmmm yyyy'` → `'Октябрь 2026'`.
- The specifiers `ddddd`, `dddddd` and `c` are checked through the `ShortDateFormat` or `LongDateFormat` they stand for.
- Text in quotes in the mask is ignored in the check.

The rule is applied by `TDate.Format`, `TDateTime.Format`, `TDate.ToString` and `TDateTime.ToString`. Month name *parsing* (`TMonth.Parse`) accepts the nominative, genitive and short names of the locale.

Locales of languages that change the month there provide the genitive form (`month.<month>.genitive`): `'27 октября'`, `'27 października'`, `'27 Οκτωβρίου'`, `'27 lokakuuta'`, `'27 d’octubre'`, `'27 қазан'`.

---

## 7. Which members use the locale and which use `FormatSettings`

| Member | Names (months, weekdays, units, errors) | Formats and separators |
|---|---|---|
| `TMonth.ToString`, `ToString(Short)` | `Chrono.Locale` | — |
| `TMonth.ToString(FormatSettings)`, `ToString(Short, FormatSettings)` | `FormatSettings` as is | — |
| `TMonth.Parse`, `TryParse` | `Chrono.Locale` (full, genitive, short) | — |
| `TMonth.Parse(…, FormatSettings)`, `TryParse(…, FormatSettings)` | `FormatSettings` (full, short) | — |
| `TWeekday.ToString`, `LongName`, `ShortName`, `Parse`, `TryParse` | `Chrono.Locale` | — |
| `TWeekday` overloads with `FormatSettings` | `FormatSettings` as is | — |
| `TMonthOfYear.ToString`, `TDayOfMonth.ToString` | `Chrono.Locale` (month name) | — |
| `TDate.ToString`, `TDateTime.ToString` | `Chrono.Locale` | `FormatSettings` (`ShortDateFormat`, …) |
| `TDate.Format(Mask)`, `TDateTime.Format(Mask)` | `Chrono.Locale` (genitive when the mask asks for it) | `FormatSettings` |
| `…ToString(FormatSettings)`, `…Format(Mask, FormatSettings)` | `FormatSettings` as is | `FormatSettings` |
| `TDate.Parse`, `TryParse`, `TDateTime.Parse`, `TryParse` | **not used** (RTL parser) | `FormatSettings` |
| `TTime.ToString`, `Format`, `Parse`, `TryParse` | **not used** | `FormatSettings` |
| `TPeriod.ToString`, `TDatePart.GetName`, `GetShortName`, `TTimePart.GetName`, `GetShortName` | `Chrono.Locale` | — |
| `TQuarter.Parse`, `TQuarter` to string | **not used** (Roman numerals, digits) | — |
| `TDate.ISO`, `TTime.ISO`, `TDateTime.ISO`, `TTime.MIME`, `TTimeZone` text | **not used** | Fixed ASCII shapes |
| `TDuration.ToString` | **not used** | Fixed `[D ]HH:MM:SS.mmm` |
| Chrono error messages (`InvalidDate`, `DateRange`, `InvalidTime`, …) | `Chrono.Locale` | — |
| `ISO` and `MIME` setter errors, `TISOWeek.Create` | RTL resource strings | — |

---

## 8. Language units

Each language is a unit named `ChronoTypes.<Language>` that exports one function, `<Language>Locale`, returning a `Chrono.TLocale`:

```pascal
function GermanLocale: Chrono.TLocale;
```

The locale is created when the unit is initialized and freed when it is finalized; after that `Chrono.Locale` is back to `TLocale.System`. Add the unit to your `uses` clause and assign:

```pascal
uses ChronoTypes, ChronoTypes.German;
...
Chrono.Locale := GermanLocale;
```

Month and weekday names are those of the Gregorian calendar of the Windows locale of the language, so a program prints the same names on every platform. They are in composed Unicode (NFC), with the slips of the Windows data fixed: Persian and Urdu are spelt with their own letters instead of Arabic ones, and Turkmen `Iýun` and `Iýul` are spelt with `I` instead of `l`.

| Language | Unit | Function | Locale name |
|---|---|---|---|
| Arabic | `ChronoTypes.Arabic` | `ArabicLocale` | `ar` |
| Armenian | `ChronoTypes.Armenian` | `ArmenianLocale` | `hy` |
| Azerbaijani (Latin) | `ChronoTypes.Azerbaijani` | `AzerbaijaniLocale` | `az` |
| Belarusian | `ChronoTypes.Belarusian` | `BelarusianLocale` | `be` |
| Bengali | `ChronoTypes.Bengali` | `BengaliLocale` | `bn` |
| Bulgarian | `ChronoTypes.Bulgarian` | `BulgarianLocale` | `bg` |
| Catalan | `ChronoTypes.Catalan` | `CatalanLocale` | `ca` |
| Chinese (simplified) | `ChronoTypes.Chinese` | `ChineseLocale` | `zh` |
| Croatian | `ChronoTypes.Croatian` | `CroatianLocale` | `hr` |
| Czech | `ChronoTypes.Czech` | `CzechLocale` | `cs` |
| Danish | `ChronoTypes.Danish` | `DanishLocale` | `da` |
| Dutch | `ChronoTypes.Dutch` | `DutchLocale` | `nl` |
| Estonian | `ChronoTypes.Estonian` | `EstonianLocale` | `et` |
| Finnish | `ChronoTypes.Finnish` | `FinnishLocale` | `fi` |
| French | `ChronoTypes.French` | `FrenchLocale` | `fr` |
| Georgian | `ChronoTypes.Georgian` | `GeorgianLocale` | `ka` |
| German | `ChronoTypes.German` | `GermanLocale` | `de` |
| Greek | `ChronoTypes.Greek` | `GreekLocale` | `el` |
| Hindi | `ChronoTypes.Hindi` | `HindiLocale` | `hi` |
| Hungarian | `ChronoTypes.Hungarian` | `HungarianLocale` | `hu` |
| Indonesian | `ChronoTypes.Indonesian` | `IndonesianLocale` | `id` |
| Italian | `ChronoTypes.Italian` | `ItalianLocale` | `it` |
| Japanese | `ChronoTypes.Japanese` | `JapaneseLocale` | `ja` |
| Kazakh | `ChronoTypes.Kazakh` | `KazakhLocale` | `kk` |
| Korean | `ChronoTypes.Korean` | `KoreanLocale` | `ko` |
| Kyrgyz | `ChronoTypes.Kyrgyz` | `KyrgyzLocale` | `ky` |
| Latvian | `ChronoTypes.Latvian` | `LatvianLocale` | `lv` |
| Lithuanian | `ChronoTypes.Lithuanian` | `LithuanianLocale` | `lt` |
| Norwegian (Bokmål) | `ChronoTypes.Norwegian` | `NorwegianLocale` | `nb` |
| Persian | `ChronoTypes.Persian` | `PersianLocale` | `fa` |
| Polish | `ChronoTypes.Polish` | `PolishLocale` | `pl` |
| Portuguese | `ChronoTypes.Portuguese` | `PortugueseLocale` | `pt` |
| Romanian | `ChronoTypes.Romanian` | `RomanianLocale` | `ro` |
| Russian | `ChronoTypes.Russian` | `RussianLocale` | `ru` |
| Serbian (Cyrillic) | `ChronoTypes.Serbian` | `SerbianLocale` | `sr` |
| Slovak | `ChronoTypes.Slovak` | `SlovakLocale` | `sk` |
| Slovenian | `ChronoTypes.Slovenian` | `SlovenianLocale` | `sl` |
| Spanish | `ChronoTypes.Spanish` | `SpanishLocale` | `es` |
| Swedish | `ChronoTypes.Swedish` | `SwedishLocale` | `sv` |
| Tajik | `ChronoTypes.Tajik` | `TajikLocale` | `tg` |
| Turkish | `ChronoTypes.Turkish` | `TurkishLocale` | `tr` |
| Turkmen | `ChronoTypes.Turkmen` | `TurkmenLocale` | `tk` |
| Ukrainian | `ChronoTypes.Ukrainian` | `UkrainianLocale` | `uk` |
| Urdu | `ChronoTypes.Urdu` | `UrduLocale` | `ur` |
| Uzbek (Latin) | `ChronoTypes.Uzbek` | `UzbekLocale` | `uz` |
| Vietnamese | `ChronoTypes.Vietnamese` | `VietnameseLocale` | `vi` |

All of them use `TLocale.English` as the base: a key missing from a table falls back to English. The Russian unit uses the abbreviations `дн` and `мин` for the short unit names and singular nouns for the time units (`Минута`).

Unit names never switch to Russian by themselves on a Russian version of Windows: add `ChronoTypes.Russian` and assign `Chrono.Locale := RussianLocale`.

---

## 9. Building your own locale

### From a dictionary at run time

```pascal
var
  Swahili: Chrono.TLocale;
begin
  Swahili := Chrono.TLocale.Create('sw', Chrono.TLocale.English,
    function(Key: string): string        // no const: the signature of TFunc<string, string>
    begin
      if not Dictionary.TryGetValue(Key, Result) then
        Result := '';                    // empty: the text of the base locale (English here)
    end);
  Chrono.Locale := Swahili;
  ...
  Chrono.Locale := nil;                  // back to TLocale.System
  Swahili.Free;
```

The lookup function is called once for each of the 82 keys during `Create`. The texts may come from a file, a database table or a hash table. After construction the locale holds its own copies and does not call the function again.

### As a language unit

`ChronoTypes.Russian.pas` lists every key and serves as a template. Copy it, translate the texts (keep the keys and the `%` arguments of the error messages), rename the function and the unit and change the locale name. Keys missing from the table fall back to English.

### Checking a translation

```pascal
if Length(Swahili.MissingKeys) > 0 then
  Writeln('Not translated: ', string.Join(', ', Swahili.MissingKeys));
```

`MissingKeys` also lists error messages whose `Format` arguments do not match the English text, so a bad translation cannot break raising an error.

---

## 10. Error messages

A translated message must take the same `Format` arguments as the English one, **in any order** (`%1:d`, `%0:s`). The comparison is by the sorted argument types. If they differ, the base text is used and the key appears in `MissingKeys`. This guarantees that raising an error never fails inside `Format`.

| `TError` | Key | English text | Arguments |
|---|---|---|---|
| `InvalidTimeZone` | `error.invalid-time-zone` | `Invalid time zone "%s"` | string |
| `InvalidQuarter` | `error.invalid-quarter` | `Invalid quarter format "%s"` | string |
| `InvalidMonthName` | `error.invalid-month-name` | `Invalid month name "%s"` | string |
| `InvalidWeekdayName` | `error.invalid-weekday-name` | `Invalid day of week name "%s"` | string |
| `InvalidYear` | `error.invalid-year` | `Invalid year %d (the valid range is %d..%d)` | year, minimum, maximum |
| `InvalidMonth` | `error.invalid-month` | `Invalid month %d (the valid range is 1..12)` | month |
| `InvalidDay` | `error.invalid-day` | `Invalid day of month %d (the valid range is 1..31)` | day |
| `InvalidQuarterNumber` | `error.invalid-quarter-number` | `Invalid quarter %d (the valid range is 1..4)` | quarter |
| `InvalidWeekday` | `error.invalid-weekday` | `Invalid day of week %d (the valid range is 1..7)` | weekday number |
| `InvalidDate` | `error.invalid-date` | `Invalid date: year %d, month %d, day %d` | year, month, day |
| `InvalidDayOfYear` | `error.invalid-day-of-year` | `Invalid day of year %d in year %d` | day of year, year |
| `DateRange` | `error.date-range` | `Date is outside the range 0001-01-01..9999-12-31` | — |
| `InvalidTime` | `error.invalid-time` | `Invalid time: hour %d, minute %d, second %d, millisecond %d` | hour, minute, second, millisecond |
| `TimeRange` | `error.time-range` | `Time of day %d ms is outside the range 00:00:00.000..23:59:59.999` | milliseconds (`Int64`) |

All of them are raised as `EConvertError`.

**Messages that do not come from the locale.** These use the RTL's resource strings and follow the RTL resource language:

| Where | RTL resource string |
|---|---|
| `TDate.ISO` setter | `SInvalidDate` |
| `TTime.ISO` setter, `TTime.MIME` setter | `SInvalidTime` |
| `TDateTime.ISO` setter | `SInvalidDateTime` |
| `TISOWeek.Create` | `SInvalidDate` |
| `TDate.Parse`, `TTime.Parse`, `TDateTime.Parse`, string casts | Whatever `StrToDate`, `StrToDateTime`, `StrToTime` raise |
| `TYear('abc')`, `TDay('abc')` | The RTL message of `StrToInt` |

---

## 11. Index of this page

`Apply` — [3](#3-chronotlocale) · `Create` — [3](#3-chronotlocale), [9](#9-building-your-own-locale) · `DayName`, `ShortDayName` — [3](#3-chronotlocale) · `English` — [3](#3-chronotlocale) · `ErrorText` — [3](#3-chronotlocale), [10](#10-error-messages) · `GenitiveMonthName` — [3](#3-chronotlocale), [6](#6-genitive-month-names) · `Keys` — [3](#3-chronotlocale), [4](#4-the-key-set) · `Locale` — [5](#5-chronolocale) · `MissingKeys` — [3](#3-chronotlocale), [9](#9-building-your-own-locale) · `MonthName`, `ShortMonthName` — [3](#3-chronotlocale) · `Name` — [3](#3-chronotlocale) · `PartName` — [3](#3-chronotlocale) · `System` (`TLocale`) — [3](#3-chronotlocale) · `TError` — [3](#3-chronotlocale), [10](#10-error-messages) · `TLocale` — [3](#3-chronotlocale)
