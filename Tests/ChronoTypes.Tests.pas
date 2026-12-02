{ DUnitX tests for ChronoTypes.
  The tests are platform neutral: they never depend on the OS locale or on the
  OS first day of week — format settings and Chrono.FirstDayOfWeek are set
  explicitly where they matter. Reference values come from the Delphi RTL
  (EncodeDate, DecodeDate, DayOfWeek, IsLeapYear). }
unit ChronoTypes.Tests;

interface

uses
  System.SysUtils, System.DateUtils, System.Variants, System.Generics.Collections,
  DUnitX.TestFramework,
  ChronoTypes;

type
  [TestFixture]
  TDateTests = class
  public
    [Test] procedure CalendarUnitsAndMonthAssignment;
    [Test] procedure MatchesRtlForEveryDayFrom0001To9999;
    [Test] procedure StampIsCompatibleWithTimeStamp;
    [Test] procedure ZeroDateDecodesToDayBeforeEra;
    [Test] procedure InvalidComponentsRaise;
    [Test] procedure IsValidAndTryCreate;
    [Test] procedure Components;
    [Test] procedure DayOfYear;
    [Test] procedure WithMonthClampsDay;
    [Test] procedure WithYearHandlesFebruary29;
    [Test] procedure WithDayValidates;
    [Test] procedure ISORoundTrip;
    [Test] procedure Arithmetic;
    [Test] procedure ArithmeticIsRangeChecked;
    [Test] procedure Comparison;
    [Test] procedure SystemDateTimeConversion;
    [Test] procedure VariantConversion;
    [Test] procedure VariantAssignmentReleasesPreviousValue;
    [Test] procedure RangeAndSequence;
    [Test] procedure YearMonthQuarterDates;
    [Test] procedure MonthOfYearAndQuarterOfYear;
    [Test] procedure DayOfMonthOrdering;
    [Test] procedure DayOfMonthValidation;
    [Test] procedure TodayMatchesRtl;
  end;

  [TestFixture]
  TWeekdayTests = class
  private
    FSavedFirstDayOfWeek: Chrono.TWeekday;
    FInvariant: TFormatSettings;
  public
    [Setup] procedure Setup;
    [TearDown] procedure TearDown;
    [Test] procedure MatchesRtlForEveryDayFrom0001To9999;
    [Test] procedure KnownDates;
    [Test] procedure DayOfWeekIsRelativeToFirstDay;
    [Test] procedure DayUsesGlobalFirstDayOfWeek;
    [Test] procedure WeekdayFromOrdinal;
    [Test] procedure WeekDaysEnumeration;
    [Test] procedure StartAndEndOfWeek;
    [Test] procedure NextAndPreviousWeekday;
    [Test] procedure SetWeekdayMovesWithinWeek;
    [Test] procedure ArithmeticWrapsAroundTheWeek;
    [Test] procedure NumbersAreValidated;
    [Test] procedure NamesAndParsing;
  end;

  [TestFixture]
  TPeriodTests = class
  public
    [Test] procedure AddMonthsClampsToEndOfMonth;
    [Test] procedure AddYearToFebruary29;
    [Test] procedure MonthsCarryAcrossYearBoundary;
    [Test] procedure AddCombinedPeriod;
    [Test] procedure Between;
    [Test] procedure BetweenThenAddRestoresTarget;
    [Test] procedure Operators;
    [Test] procedure ToStringUsesLocalizedUnits;
  end;

  [TestFixture]
  TDurationTests = class
  public
    [Test] procedure FullWidthArithmetic;
    [Test] procedure Components;
    [Test] procedure Negative;
    [Test] procedure Arithmetic;
    [Test] procedure BetweenCrossesMidnight;
  end;

  [TestFixture]
  TTimeTests = class
  public
    [Test] procedure SymmetricUnits;
    [Test] procedure StrictMIME;
    [Test] procedure Components;
    [Test] procedure ComponentsAreValidated;
    [Test] procedure ISO;
    [Test] procedure MIME;
    [Test] procedure SystemDateTimeRoundTrip;
    [Test] procedure NamedUnits;
    [Test] procedure ArithmeticWrapsAroundMidnight;
    [Test] procedure SubtractGivesDuration;
    [Test] procedure VariantConversion;
  end;

  /// <summary>
  ///  Regression tests for the compiler issue described next to
  ///  Chrono.TDateTime.Explicit(Chrono.TDateTime): Variant in ChronoTypes.pas —
  ///  conversion from System.TDateTime must add DateDelta exactly once.
  /// </summary>
  [TestFixture]
  TSystemDateTimeConversionTests = class
  public
    [Test] procedure ImplicitFromSystemDateTime;
    [Test] procedure ExplicitFromSystemDateTime;
    [Test] procedure ConstructorFromSystemDateTime;
    [Test] procedure RoundTripToSystemDateTime;
    [Test] procedure VariantRoundTrip;
    [Test] procedure TimeStampRoundTrip;
    [Test] procedure DateBefore1899;
    [Test] procedure JustBeforeMidnightRoundsIntoNextDay;
    [Test] procedure ExplicitDateAndTimeCasts;
  end;

  [TestFixture]
  TDateTimeTests = class
  public
    [Test] procedure ISOExchange;
    [Test] procedure ExtremeDurationsRaiseDateRange;
    [Test] procedure AddDurationCrossesMidnightForward;
    [Test] procedure SubtractDurationCrossesMidnightBackward;
    [Test] procedure AddNegativeDays;
    [Test] procedure SubtractGivesDuration;
    [Test] procedure AddPeriodKeepsTime;
    [Test] procedure StartAndEndOfDay;
    [Test] procedure CreateFromDateIsMidnight;
    [Test] procedure ArithmeticIsRangeChecked;
    [Test] procedure Comparison;
  end;

  [TestFixture]
  TCalendarUnitTests = class
  public
    [Test] procedure ISOWeekYears;
    [Test] procedure SequencesAndEmptyRanges;
    [Test] procedure ComponentParsingAndRecurringDate;
    [Test] procedure LeapYearsMatchRtl;
    [Test] procedure ComponentNumbersAreValidated;
    [Test] procedure MonthAndQuarterArithmeticWraps;
    [Test] procedure YearAndDayArithmeticIsRangeChecked;
    [Test] procedure MonthDays;
    [Test] procedure MonthNames;
    [Test] procedure QuarterParsing;
    [Test] procedure QuarterRangeAndMonths;
    [Test] procedure MonthOfYearArithmetic;
    [Test] procedure QuarterOfYearArithmetic;
    [Test] procedure DatePartNames;
  end;

  [TestFixture]
  TTimeZoneTests = class
  public
    [Test] procedure ApplyFixedOffset;
    [Test] procedure ParseOffsets;
    [Test] procedure BadOffsetRaises;
    [Test] procedure ParseNamedZones;
    [Test] procedure UnknownZoneRaises;
    [Test] procedure RegisterZone;
    [Test] procedure Subtract;
    [Test] procedure SystemZoneIsInRange;
  end;

  [TestFixture]
  TBasicCalendarTests = class
  public
    [Test] procedure WorkingDayArithmeticAndReset;
    [Test] procedure WeekendsAreNotWorkDays;
    [Test] procedure HolidaysAreNotWorkDays;
    [Test] procedure WorkDayOverrideWins;
    [Test] procedure DefaultCalendar;
    [Test] procedure DateFlagsMatchDictionary;
  end;

  [TestFixture]
  TLocaleTests = class
  public
    [TearDown] procedure TearDown;
    [Test] procedure KeysAreUnique;
    [Test] procedure EnglishTexts;
    [Test] procedure SystemFollowsFormatSettings;
    [Test] procedure LookupFallsBackToBase;
    [Test] procedure ErrorWithOtherArgumentsFallsBack;
    [Test] procedure EveryLanguageCoversEveryKey;
    [Test] procedure NamesParseBackInEveryLanguage;
    [Test] procedure LanguageSamples;
    [Test] procedure LocaleNamesParameterlessMethods;
    [Test] procedure FormatSettingsOverloadsKeepTheirNames;
    [Test] procedure ParsingUsesLocale;
    [Test] procedure ErrorsUseLocale;
    [Test] procedure GenitiveAfterDayNumber;
    [Test] procedure GenitiveInDefaultFormats;
    [Test] procedure NilAndFreedLocaleRestoreSystem;
  end;

implementation

uses
  ChronoTypes.Russian, ChronoTypes.Ukrainian, ChronoTypes.Belarusian, ChronoTypes.Polish,
  ChronoTypes.Czech, ChronoTypes.German, ChronoTypes.French, ChronoTypes.Italian,
  ChronoTypes.Spanish, ChronoTypes.Portuguese, ChronoTypes.Dutch, ChronoTypes.Danish,
  ChronoTypes.Swedish, ChronoTypes.Chinese, ChronoTypes.Hindi, ChronoTypes.Arabic,
  ChronoTypes.Bengali, ChronoTypes.Japanese, ChronoTypes.Turkish, ChronoTypes.Korean,
  ChronoTypes.Vietnamese, ChronoTypes.Indonesian, ChronoTypes.Persian, ChronoTypes.Urdu,
  ChronoTypes.Romanian, ChronoTypes.Hungarian, ChronoTypes.Greek, ChronoTypes.Finnish,
  ChronoTypes.Norwegian, ChronoTypes.Slovak, ChronoTypes.Bulgarian, ChronoTypes.Serbian,
  ChronoTypes.Croatian, ChronoTypes.Lithuanian, ChronoTypes.Latvian, ChronoTypes.Estonian,
  ChronoTypes.Slovenian, ChronoTypes.Catalan, ChronoTypes.Kazakh, ChronoTypes.Uzbek,
  ChronoTypes.Azerbaijani, ChronoTypes.Georgian, ChronoTypes.Armenian, ChronoTypes.Kyrgyz,
  ChronoTypes.Tajik, ChronoTypes.Turkmen;

function D(const Year, Month, Day: Word): Chrono.TDate;
begin
  Result := Chrono.TDate.Create(Year, Month, Day);
end;

function T(const Hour, Minute, Second: Word; const MSec: Word = 0): Chrono.TTime;
begin
  Result := Chrono.TTime.Create(Hour, Minute, Second, MSec);
end;

function WD(const Day: Chrono.TWeekday): Integer;
begin
  Result := Word(Day);
end;

function MSecs(const Hour, Minute, Second: Integer; const MSec: Integer = 0): Integer;
begin
  Result := ((Hour * 60 + Minute) * 60 + Second) * 1000 + MSec;
end;

function TimeOf(const Value: Chrono.TDateTime): string;
begin
  Result := Value.Time.ISO;
end;

procedure AssertInvalidDate(const Year, Month, Day: Integer);
var
  Y, M, Dd: Integer;
begin
  Y := Year;
  M := Month;
  Dd := Day;
  Assert.WillRaise(
    procedure
    var
      Date: Chrono.TDate;
    begin
      Date := Chrono.TDate.Create(Y, M, Dd);
    end, EConvertError, Format('%d-%d-%d', [Y, M, Dd]));
  Assert.IsFalse(Chrono.TDate.IsValid(Y, M, Dd), Format('IsValid(%d, %d, %d)', [Y, M, Dd]));
end;

procedure AssertInvalidTime(const Hour, Minute, Second, MSec: Integer);
var
  H, M, S, MS: Integer;
begin
  H := Hour;
  M := Minute;
  S := Second;
  MS := MSec;
  Assert.WillRaise(
    procedure
    var
      Time: Chrono.TTime;
    begin
      Time := Chrono.TTime.Create(H, M, S, MS);
    end, EConvertError, Format('%d:%d:%d.%d', [H, M, S, MS]));
  Assert.IsFalse(Chrono.TTime.IsValid(H, M, S, MS), Format('IsValid(%d, %d, %d, %d)', [H, M, S, MS]));
end;

type
  // Sets a flag when destroyed; used to check that a Variant releases what it held.
  TDestroyFlag = class(TInterfacedObject)
  private
    FDestroyed: PBoolean;
  public
    constructor Create(const Destroyed: PBoolean);
    destructor Destroy; override;
  end;

constructor TDestroyFlag.Create(const Destroyed: PBoolean);
begin
  inherited Create;
  FDestroyed := Destroyed;
end;

destructor TDestroyFlag.Destroy;
begin
  FDestroyed^ := True;
  inherited;
end;

{ TDateTests }

procedure TDateTests.CalendarUnitsAndMonthAssignment;
var
  Day: Chrono.TDate;
begin
  Day := D(2024, 2, 29);
  Assert.AreEqual('2024-03-29', (Day + Chrono.TMonths(1)).ISO);
  Assert.AreEqual('2023-02-28', (Day - Chrono.TYears(1)).ISO);
  Assert.AreEqual('2024-02-28', (Day + Chrono.TDays(-1)).ISO);
  Assert.WillRaise(procedure begin Day := Day - Chrono.TDays(Low(Integer)); end, EConvertError);
  Day.MonthOfYear := Chrono.TMonthOfYear.Create(2025, 3);
  Assert.AreEqual('2025-03-29', Day.ISO);
  Day.MonthOfYear := Chrono.TMonthOfYear.Create(2025, 2);
  Assert.AreEqual('2025-02-28', Day.ISO);
end;

procedure TDateTests.MatchesRtlForEveryDayFrom0001To9999;
var
  N, Last: Integer;
  Date: Chrono.TDate;
  Y, M, Dd, RY, RM, RD: Word;
  Mismatch: string;
begin
  // Covers both the fast path for 1900..2100 and the general arithmetic.
  Mismatch := '';
  Last := DateTimeToTimeStamp(EncodeDate(9999, 12, 31)).Date;
  for N := 1 to Last do
  begin
    DecodeDate(N - DateDelta, RY, RM, RD);
    Date := Chrono.TDate(N);
    Date.Decode(Y, M, Dd);
    if (Y <> RY) or (M <> RM) or (Dd <> RD) then
    begin
      Mismatch := Format('Decode(%d) = %d-%d-%d, expected %d-%d-%d', [N, Y, M, Dd, RY, RM, RD]);
      Break;
    end;
    if Integer(D(RY, RM, RD)) <> N then
    begin
      Mismatch := Format('Encode(%d-%d-%d) = %d, expected %d', [RY, RM, RD, Integer(D(RY, RM, RD)), N]);
      Break;
    end;
  end;
  Assert.AreEqual('', Mismatch);
end;

procedure TDateTests.StampIsCompatibleWithTimeStamp;
var
  TS: TTimeStamp;
begin
  Assert.AreEqual(1, Integer(D(1, 1, 1)));
  TS := D(2024, 3, 15);
  Assert.AreEqual(DateTimeToTimeStamp(EncodeDate(2024, 3, 15)).Date, TS.Date);
  Assert.AreEqual(0, TS.Time);
  TS.Date := DateTimeToTimeStamp(EncodeDate(1812, 9, 7)).Date;
  Assert.AreEqual('1812-09-07', Chrono.TDate(TS).ISO);
end;

procedure TDateTests.ZeroDateDecodesToDayBeforeEra;
var
  Y, M, Dd: Word;
begin
  Assert.AreEqual(0, Integer(Chrono.TDate.Zero));
  Assert.AreEqual(0, Integer(Default(Chrono.TDate)));
  Chrono.TDate.Zero.Decode(Y, M, Dd);
  Assert.AreEqual(0, Integer(Y));
  Assert.AreEqual(12, Integer(M));
  Assert.AreEqual(31, Integer(Dd));
  Assert.AreEqual('0000-12-31', Chrono.TDate.Zero.ISO, 'ISO agrees with Decode');
end;

procedure TDateTests.InvalidComponentsRaise;
begin
  // The same rules inside the lookup tables (1970..2100) and outside them.
  AssertInvalidDate(2023, 2, 29);
  AssertInvalidDate(2024, 4, 31);
  AssertInvalidDate(2023, 13, 1);
  AssertInvalidDate(2023, 0, 1);
  AssertInvalidDate(2023, 1, 0);
  AssertInvalidDate(2023, 1, 32);
  AssertInvalidDate(2200, 2, 30);
  AssertInvalidDate(2200, 13, 1);
  AssertInvalidDate(1900, 2, 29);
  AssertInvalidDate(0, 1, 1);
  AssertInvalidDate(10000, 1, 1);
  AssertInvalidDate(-1, 1, 1);
  AssertInvalidDate(2024, 2, 65565); // would wrap to 29 if truncated to Word
  // The typed overload checks the combination as well.
  Assert.WillRaise(
    procedure
    var
      Date: Chrono.TDate;
    begin
      Date := Chrono.TDate.Create(Chrono.TYear(2023), Chrono.February, Chrono.TDay(29));
    end, EConvertError);
end;

procedure TDateTests.IsValidAndTryCreate;
var
  Date: Chrono.TDate;
begin
  Assert.IsTrue(Chrono.TDate.IsValid(2024, 2, 29));
  Assert.IsTrue(Chrono.TDate.IsValid(1, 1, 1));
  Assert.IsTrue(Chrono.TDate.IsValid(9999, 12, 31));
  Assert.IsFalse(Chrono.TDate.IsValid(2023, 2, 29));

  Assert.IsTrue(Chrono.TDate.TryCreate(2000, 2, 29, Date));
  Assert.AreEqual('2000-02-29', Date.ISO);
  Assert.IsFalse(Chrono.TDate.TryCreate(2100, 2, 29, Date));
  Assert.AreEqual(0, Integer(Date));
end;

procedure TDateTests.Components;
var
  Date: Chrono.TDate;
begin
  Date := D(2024, 12, 31);
  Assert.AreEqual(2024, Integer(Word(Date.Year)));
  Assert.AreEqual(12, Integer(Word(Date.Month)));
  Assert.AreEqual(31, Integer(Word(Date.Day)));
  Assert.AreEqual(4, Integer(Word(Date.Quarter)));
  Assert.AreEqual(366, Integer(Date.DayOfYear));

  Date := D(1600, 5, 17); // outside the lookup tables
  Assert.AreEqual(1600, Integer(Word(Date.Year)));
  Assert.AreEqual(5, Integer(Word(Date.Month)));
  Assert.AreEqual(17, Integer(Word(Date.Day)));
  Assert.AreEqual(2, Integer(Word(Date.Quarter)));
end;

procedure TDateTests.DayOfYear;
var
  Date: Chrono.TDate;
begin
  Assert.AreEqual(1, Integer(D(2023, 1, 1).DayOfYear));
  Assert.AreEqual(365, Integer(D(2023, 12, 31).DayOfYear));
  Date := D(2024, 1, 1);
  Date.DayOfYear := 60;
  Assert.AreEqual('2024-02-29', Date.ISO);
  Date := D(2023, 7, 4);
  Date.DayOfYear := 60;
  Assert.AreEqual('2023-03-01', Date.ISO);
  Date.DayOfYear := 365;
  Assert.AreEqual('2023-12-31', Date.ISO);
  Assert.WillRaise(
    procedure
    var
      Date: Chrono.TDate;
    begin
      Date := D(2023, 7, 4);
      Date.DayOfYear := 366;
    end, EConvertError);
end;

procedure TDateTests.WithMonthClampsDay;
begin
  Assert.AreEqual('2024-02-29', D(2024, 1, 31).WithMonth(Chrono.February).ISO);
  Assert.AreEqual('2023-02-28', D(2023, 1, 31).WithMonth(Chrono.February).ISO);
  Assert.AreEqual('1900-02-28', D(1900, 1, 31).WithMonth(Chrono.February).ISO);
  Assert.AreEqual('2024-06-30', D(2024, 3, 31).WithMonth(Chrono.June).ISO);
  Assert.AreEqual('2024-07-15', D(2024, 3, 15).WithMonth(Chrono.July).ISO);
end;

procedure TDateTests.WithYearHandlesFebruary29;
begin
  Assert.AreEqual('2023-02-28', D(2024, 2, 29).WithYear(2023).ISO);
  Assert.AreEqual('2028-02-29', D(2024, 2, 29).WithYear(2028).ISO);
  Assert.AreEqual('1900-02-28', D(2000, 2, 29).WithYear(1900).ISO);
  Assert.AreEqual('2031-08-09', D(2024, 8, 9).WithYear(2031).ISO);
end;

procedure TDateTests.WithDayValidates;
var
  Date: Chrono.TDate;
begin
  Assert.AreEqual('2024-03-01', D(2024, 3, 15).WithDay(1).ISO);
  Assert.AreEqual('2024-02-29', D(2024, 2, 10).WithDay(29).ISO);
  Assert.WillRaise(
    procedure
    var
      Date: Chrono.TDate;
    begin
      Date := D(2023, 2, 10).WithDay(29);
    end, EConvertError);
  // The setter leaves the date unchanged when it raises.
  Date := D(2023, 4, 10);
  try
    Date.Day := 31;
  except
    on EConvertError do ;
  end;
  Assert.AreEqual('2023-04-10', Date.ISO);
end;

procedure TDateTests.ISORoundTrip;
var
  Date: Chrono.TDate;
begin
  Assert.AreEqual('2024-03-15', D(2024, 3, 15).ISO);
  Assert.AreEqual('0001-01-01', D(1, 1, 1).ISO);
  Date.ISO := '1600-02-29';
  Assert.AreEqual(1600, Integer(Word(Date.Year)));
  Assert.AreEqual(2, Integer(Word(Date.Month)));
  Assert.AreEqual(29, Integer(Word(Date.Day)));
  Assert.AreEqual('1600-02-29', Date.ISO);
  Assert.WillRaise(
    procedure
    var
      Bad: Chrono.TDate;
    begin
      Bad.ISO := '2023-02-29';
    end, EConvertError);
end;

procedure TDateTests.Arithmetic;
var
  Date: Chrono.TDate;
begin
  Assert.AreEqual('2024-02-29', (D(2024, 2, 28) + 1).ISO);
  Assert.AreEqual('2023-12-31', (D(2024, 1, 1) - 1).ISO);
  Assert.AreEqual(29, D(2024, 3, 1) - D(2024, 2, 1));
  Assert.AreEqual(-366, D(2024, 1, 1) - D(2025, 1, 1));
  Assert.AreEqual('2101-01-01', D(2100, 12, 31).Plus(1).ISO); // leaves the table range
  Assert.AreEqual('1969-12-31', D(1970, 1, 1).Minus(1).ISO);
  Date := D(2024, 12, 31);
  Inc(Date);
  Assert.AreEqual('2025-01-01', Date.ISO);
  Dec(Date);
  Assert.AreEqual('2024-12-31', Date.ISO);
end;

procedure TDateTests.ArithmeticIsRangeChecked;
begin
  Assert.AreEqual('9999-12-31', Chrono.TDate(3652059).ISO);
  Assert.AreEqual(0, Integer(Chrono.TDate(0)), 'Chrono.TDate(0) is TDate.Zero');
  Assert.WillRaise(
    procedure
    var
      Date: Chrono.TDate;
    begin
      Date := D(9999, 12, 31) + 1;
    end, EConvertError);
  Assert.WillRaise(
    procedure
    var
      Date: Chrono.TDate;
    begin
      Date := D(1, 1, 1) - 1;
    end, EConvertError);
  Assert.WillRaise(
    procedure
    var
      Date: Chrono.TDate;
    begin
      Date := D(9999, 12, 31);
      Inc(Date);
    end, EConvertError);
  Assert.WillRaise(
    procedure
    var
      Date: Chrono.TDate;
    begin
      Date := D(9999, 6, 1) + Chrono.TPeriod.FromYears(1);
    end, EConvertError);
  Assert.WillRaise(
    procedure
    var
      Date: Chrono.TDate;
    begin
      Date := Chrono.TDate(-1);
    end, EConvertError);
  Assert.WillRaise(
    procedure
    var
      Date: Chrono.TDate;
    begin
      Date := Chrono.TDate(3652060);
    end, EConvertError);
end;

procedure TDateTests.Comparison;
begin
  Assert.IsTrue(D(2024, 1, 1) < D(2024, 1, 2));
  Assert.IsTrue(D(2024, 1, 2) > D(2023, 12, 31));
  Assert.IsTrue(D(2024, 1, 1) = D(2024, 1, 1));
  Assert.IsTrue(D(2024, 1, 1) <> D(2024, 1, 2));
  Assert.IsTrue(D(2024, 1, 1) <= D(2024, 1, 1));
  Assert.IsTrue(D(2024, 1, 1) >= D(2024, 1, 1));
end;

procedure TDateTests.SystemDateTimeConversion;
var
  Date: Chrono.TDate;
  Sys: System.TDateTime;
begin
  // System.TDateTime -> TDate drops the time, so it is an explicit conversion.
  Date := Chrono.TDate(EncodeDate(2024, 3, 15));
  Assert.AreEqual('2024-03-15', Date.ISO);
  Date := Chrono.TDate(EncodeDateTime(2024, 3, 15, 18, 30, 0, 0));
  Assert.AreEqual('2024-03-15', Date.ISO);
  Sys := D(2024, 3, 15);
  Assert.AreEqual(Double(EncodeDate(2024, 3, 15)), Double(Sys));
  Date := Chrono.TDate.Create(EncodeDate(1850, 6, 1));
  Assert.AreEqual('1850-06-01', Date.ISO);
  Assert.WillRaise(
    procedure
    var
      Date: Chrono.TDate;
    begin
      Date := Chrono.TDate(System.TDateTime(1E9));
    end, EConvertError);
end;

procedure TDateTests.VariantConversion;
var
  V: Variant;
  Date: Chrono.TDate;
begin
  V := Variant(D(2024, 3, 15));
  Assert.AreEqual(Integer(varDate), Integer(VarType(V)));
  Assert.AreEqual(Double(EncodeDate(2024, 3, 15)), Double(VarToDateTime(V)));
  Date := Chrono.TDate(V);
  Assert.AreEqual('2024-03-15', Date.ISO);
  // Without the cast the value goes through System.TDateTime, with the same result.
  V := D(2024, 3, 15);
  Assert.AreEqual(Integer(varDate), Integer(VarType(V)));
  Assert.AreEqual(Double(EncodeDate(2024, 3, 15)), Double(VarToDateTime(V)));
end;

procedure TDateTests.VariantAssignmentReleasesPreviousValue;
var
  V: Variant;
  Destroyed: Boolean;
begin
  Destroyed := False;
  V := IInterface(TDestroyFlag.Create(@Destroyed));
  V := Variant(D(2024, 3, 15));
  Assert.IsTrue(Destroyed, 'the interface held by the Variant must be released');
  Assert.AreEqual(Integer(varDate), Integer(VarType(V)));

  Destroyed := False;
  V := IInterface(TDestroyFlag.Create(@Destroyed));
  V := Variant(T(6, 30, 0));
  Assert.IsTrue(Destroyed, 'the interface held by the Variant must be released');
  Assert.AreEqual(Integer(varDate), Integer(VarType(V)));
end;

procedure TDateTests.RangeAndSequence;
var
  Dates: TArray<Chrono.TDate>;
  Seq: Chrono.TDate.TSequence;
  Day, Last: Chrono.TDate;
  Count: Integer;
begin
  Dates := Chrono.TDate.Range(D(2024, 1, 1), D(2024, 1, 31));
  Assert.AreEqual(31, Integer(Length(Dates)));
  Assert.AreEqual('2024-01-01', Dates[0].ISO);
  Assert.AreEqual('2024-01-31', Dates[30].ISO);

  Seq := Chrono.TDate.Sequence(D(2024, 2, 1), D(2024, 2, 29));
  Assert.AreEqual(29, Seq.Count);
  Assert.AreEqual('2024-02-01', Seq.First.ISO);
  Assert.AreEqual('2024-02-29', Seq.Last.ISO);
  Count := 0;
  Last := Chrono.TDate.Zero;
  for Day in Seq do
  begin
    Inc(Count);
    Last := Day;
  end;
  Assert.AreEqual(29, Count);
  Assert.AreEqual('2024-02-29', Last.ISO);
end;

procedure TDateTests.YearMonthQuarterDates;
begin
  Assert.AreEqual(366, Chrono.TYear(2024).Dates.Count);
  Assert.AreEqual(365, Chrono.TYear(2023).Dates.Count);
  Assert.AreEqual('2023-01-01', Chrono.TYear(2023).First.ISO);
  Assert.AreEqual('2023-12-31', Chrono.TYear(2023).Last.ISO);

  Assert.AreEqual(29, Chrono.February.Sequence(2024).Count);
  Assert.AreEqual('2023-02-01', Chrono.February.First(2023).ISO);
  Assert.AreEqual('2023-02-28', Chrono.February.Last(2023).ISO);
  Assert.AreEqual('2024-12-31', Chrono.December.Last(2024).ISO);

  Assert.AreEqual(91, Chrono.Quarter1.Dates(2024).Count);
  Assert.AreEqual(90, Chrono.Quarter1.Dates(2023).Count);
  Assert.AreEqual('2024-10-01', Chrono.Quarter4.Dates(2024).First.ISO);
  Assert.AreEqual('2024-12-31', Chrono.Quarter4.Dates(2024).Last.ISO);
end;

procedure TDateTests.MonthOfYearAndQuarterOfYear;
var
  Date: Chrono.TDate;
  MY: Chrono.TMonthOfYear;
  QY: Chrono.TQuarterOfYear;
begin
  Date := D(2024, 8, 20);
  MY := Date.MonthOfYear;
  Assert.AreEqual(2024, Integer(Word(MY.Year)));
  Assert.AreEqual(8, Integer(Word(MY.Month)));
  QY := Date.QuarterOfYear;
  Assert.AreEqual(2024, Integer(Word(QY.Year)));
  Assert.AreEqual(3, Integer(Word(QY.Quarter)));

  Date.MonthOfYear := Chrono.TMonthOfYear.Create(2023, Chrono.February);
  Assert.AreEqual('2023-02-20', Date.ISO);
end;

procedure TDateTests.DayOfMonthOrdering;
var
  A, B: Chrono.TDayOfMonth;
begin
  A := D(2024, 3, 15).DayOfMonth;
  B := D(2020, 4, 1).DayOfMonth;
  Assert.IsTrue(A < B, 'the month is compared first');
  Assert.IsTrue(D(2024, 3, 15).DayOfMonth = D(1999, 3, 15).DayOfMonth, 'the year is ignored');
  Assert.IsTrue(D(2024, 3, 16).DayOfMonth > A);
end;

procedure TDateTests.DayOfMonthValidation;
var
  DayOfMonth: Chrono.TDayOfMonth;
begin
  DayOfMonth := D(2024, 3, 15).DayOfMonth;
  DayOfMonth.Day := 31;
  Assert.AreEqual(31, Integer(Word(DayOfMonth.Day)));
  // Setting the month clamps the day; without a year February has 29 days.
  DayOfMonth.Month := Chrono.February;
  Assert.AreEqual(29, Integer(Word(DayOfMonth.Day)));
  Assert.WillRaise(
    procedure
    var
      DayOfMonth: Chrono.TDayOfMonth;
    begin
      DayOfMonth := D(2024, 2, 1).DayOfMonth;
      DayOfMonth.Day := 30;
    end, EConvertError);
end;

procedure TDateTests.TodayMatchesRtl;
var
  Before, After: Chrono.TDate;
  Today: Chrono.TDate;
begin
  // Read the RTL date on both sides to stay correct if the test runs across midnight.
  Before := Chrono.TDate(System.SysUtils.Date());
  Today := Chrono.Today;
  After := Chrono.TDate(System.SysUtils.Date());
  Assert.IsTrue((Today >= Before) and (Today <= After));
  Assert.IsTrue(Chrono.TYear.Current = Today.Year);
end;

{ TWeekdayTests }

procedure TWeekdayTests.Setup;
begin
  FSavedFirstDayOfWeek := Chrono.FirstDayOfWeek;
  FInvariant := TFormatSettings.Invariant;
end;

procedure TWeekdayTests.TearDown;
begin
  Chrono.FirstDayOfWeek := FSavedFirstDayOfWeek;
end;

procedure TWeekdayTests.MatchesRtlForEveryDayFrom0001To9999;
var
  N, Last: Integer;
  Mismatch: string;
begin
  Mismatch := '';
  Last := DateTimeToTimeStamp(EncodeDate(9999, 12, 31)).Date;
  for N := 1 to Last do
    if WD(Chrono.TDate(N).Weekday) <> DayOfWeek(N - DateDelta) then
    begin
      Mismatch := Format('Weekday of day %d', [N]);
      Break;
    end;
  Assert.AreEqual('', Mismatch);
end;

procedure TWeekdayTests.KnownDates;
begin
  Assert.AreEqual(WD(Chrono.Monday), WD(D(1, 1, 1).Weekday));
  Assert.AreEqual(WD(Chrono.Monday), WD(D(2024, 1, 1).Weekday));
  Assert.AreEqual(WD(Chrono.Saturday), WD(D(2000, 1, 1).Weekday));
  Assert.AreEqual(WD(Chrono.Thursday), WD(D(1970, 1, 1).Weekday));
  Assert.AreEqual(WD(Chrono.Friday), WD(D(2100, 12, 31).Weekday));
end;

procedure TWeekdayTests.DayOfWeekIsRelativeToFirstDay;
begin
  Assert.AreEqual(1, Integer(Chrono.Monday.DayOfWeek[Chrono.Monday]));
  Assert.AreEqual(2, Integer(Chrono.Monday.DayOfWeek[Chrono.Sunday]));
  Assert.AreEqual(7, Integer(Chrono.Sunday.DayOfWeek[Chrono.Monday]));
  Assert.AreEqual(1, Integer(Chrono.Saturday.DayOfWeek[Chrono.Saturday]));
  Assert.AreEqual(2, Integer(Chrono.Sunday.DayOfWeek[Chrono.Saturday]));
end;

procedure TWeekdayTests.DayUsesGlobalFirstDayOfWeek;
var
  Day: Chrono.TWeekday;
begin
  Chrono.FirstDayOfWeek := Chrono.Monday;
  Assert.AreEqual(7, Integer(Chrono.Sunday.Day));
  Assert.AreEqual(1, Integer(Chrono.Monday.Day));
  Day := Chrono.Monday;
  Day.Day := 3;
  Assert.AreEqual(WD(Chrono.Wednesday), WD(Day));

  Chrono.FirstDayOfWeek := Chrono.Sunday;
  Assert.AreEqual(1, Integer(Chrono.Sunday.Day));
  Assert.AreEqual(2, Integer(Chrono.Monday.Day));
end;

procedure TWeekdayTests.WeekdayFromOrdinal;
begin
  Assert.AreEqual(WD(Chrono.Monday), WD(Chrono.Weekday(1, Chrono.Monday)));
  Assert.AreEqual(WD(Chrono.Sunday), WD(Chrono.Weekday(7, Chrono.Monday)));
  Assert.AreEqual(WD(Chrono.Friday), WD(Chrono.Weekday(7, Chrono.Saturday)));
  Chrono.FirstDayOfWeek := Chrono.Monday;
  Assert.AreEqual(WD(Chrono.Sunday), WD(Chrono.Weekday(7)));
end;

procedure TWeekdayTests.WeekDaysEnumeration;
var
  Day: Chrono.TWeekday;
  Order: string;
begin
  Order := '';
  for Day in Chrono.WeekDays(Chrono.Monday) do
    Order := Order + IntToStr(WD(Day));
  Assert.AreEqual('2345671', Order);
  Assert.AreEqual(WD(Chrono.Sunday), WD(Chrono.WeekDays(Chrono.Monday)[7]));

  Chrono.FirstDayOfWeek := Chrono.Saturday;
  Order := '';
  for Day in Chrono.WeekDays do
    Order := Order + IntToStr(WD(Day));
  Assert.AreEqual('7123456', Order);
end;

procedure TWeekdayTests.StartAndEndOfWeek;
var
  Thursday: Chrono.TDate;
begin
  Thursday := D(2024, 3, 14);
  Assert.AreEqual('2024-03-11', Thursday.StartOfWeek(Chrono.Monday).ISO);
  Assert.AreEqual('2024-03-17', Thursday.EndOfWeek(Chrono.Monday).ISO);
  Assert.AreEqual('2024-03-10', Thursday.StartOfWeek(Chrono.Sunday).ISO);
  Assert.AreEqual('2024-03-16', Thursday.EndOfWeek(Chrono.Sunday).ISO);
  // The first day of the week is its own start.
  Assert.AreEqual('2024-03-11', D(2024, 3, 11).StartOfWeek(Chrono.Monday).ISO);

  Chrono.FirstDayOfWeek := Chrono.Monday;
  Assert.AreEqual('2024-03-11', Thursday.StartOfWeek.ISO);
  Assert.AreEqual('2024-03-17', Thursday.EndOfWeek.ISO);
end;

procedure TWeekdayTests.NextAndPreviousWeekday;
var
  Thursday: Chrono.TDate;
begin
  Thursday := D(2024, 3, 14);
  Assert.AreEqual('2024-03-18', Thursday.NextWeekday(Chrono.Monday).ISO);
  Assert.AreEqual('2024-03-14', Thursday.NextWeekday(Chrono.Thursday).ISO);
  Assert.AreEqual('2024-03-15', Thursday.NextWeekday(Chrono.Friday).ISO);
  Assert.AreEqual('2024-03-11', Thursday.PreviousWeekday(Chrono.Monday).ISO);
  Assert.AreEqual('2024-03-14', Thursday.PreviousWeekday(Chrono.Thursday).ISO);
  Assert.AreEqual('2024-03-08', Thursday.PreviousWeekday(Chrono.Friday).ISO);
end;

procedure TWeekdayTests.SetWeekdayMovesWithinWeek;
var
  Saved: Chrono.TWeekday;
  Date: Chrono.TDate;
begin
  // The week is the one StartOfWeek sees, so Sunday depends on the first day.
  Saved := Chrono.FirstDayOfWeek;
  try
    Chrono.FirstDayOfWeek := Chrono.Monday;
    Date := D(2024, 3, 14); // a Thursday
    Date.Weekday := Chrono.Monday;
    Assert.AreEqual('2024-03-11', Date.ISO);
    Date.Weekday := Chrono.Saturday;
    Assert.AreEqual('2024-03-16', Date.ISO);
    Date.Weekday := Chrono.Sunday;
    Assert.AreEqual('2024-03-17', Date.ISO);

    Chrono.FirstDayOfWeek := Chrono.Sunday;
    Date := D(2024, 3, 14);
    Date.Weekday := Chrono.Sunday;
    Assert.AreEqual('2024-03-10', Date.ISO);
    Date.Weekday := Chrono.Saturday;
    Assert.AreEqual('2024-03-16', Date.ISO);
  finally
    Chrono.FirstDayOfWeek := Saved;
  end;
end;

procedure TWeekdayTests.ArithmeticWrapsAroundTheWeek;
begin
  Assert.AreEqual(WD(Chrono.Sunday), WD(Chrono.Saturday + 1));
  Assert.AreEqual(WD(Chrono.Saturday), WD(Chrono.Sunday - 1));
  Assert.AreEqual(WD(Chrono.Tuesday), WD(Chrono.Monday + 15));
  Assert.AreEqual(WD(Chrono.Sunday), WD(Chrono.Wednesday - 10));
  Assert.AreEqual(WD(Chrono.Monday), WD(Chrono.Monday + 7));
  Assert.AreEqual(WD(Chrono.Friday), WD(Chrono.Friday - 70));
  // The difference of two weekdays is not wrapped.
  Assert.AreEqual(5, Chrono.Saturday - Chrono.Monday);
  Assert.AreEqual(-5, Chrono.Monday - Chrono.Saturday);
end;

procedure TWeekdayTests.NumbersAreValidated;
begin
  Assert.AreEqual(WD(Chrono.Sunday), WD(Chrono.TWeekday(1)));
  Assert.AreEqual(WD(Chrono.Saturday), WD(Chrono.TWeekday(7)));
  Assert.WillRaise(
    procedure
    var
      Day: Chrono.TWeekday;
    begin
      Day := Chrono.TWeekday(8);
    end, EConvertError);
  Assert.WillRaise(
    procedure
    var
      Day: Chrono.TWeekday;
    begin
      Day := Chrono.TWeekday(0);
    end, EConvertError);
end;

procedure TWeekdayTests.NamesAndParsing;
var
  Day: Chrono.TWeekday;
begin
  Assert.AreEqual('Monday', Chrono.Monday.LongName(FInvariant));
  Assert.AreEqual('Mon', Chrono.Monday.ShortName(FInvariant));
  Assert.AreEqual('Sunday', Chrono.Sunday.ToString(FInvariant));

  Day.Parse('monday', FInvariant);
  Assert.AreEqual(WD(Chrono.Monday), WD(Day));
  Assert.IsTrue(Day.TryParse('TUE', FInvariant));
  Assert.AreEqual(WD(Chrono.Tuesday), WD(Day));
  Assert.IsFalse(Day.TryParse('Funday', FInvariant));
  Assert.WillRaiseWithMessage(
    procedure
    var
      Bad: Chrono.TWeekday;
    begin
      Bad.Parse('Funday', TFormatSettings.Invariant);
    end, EConvertError, 'Invalid day of week name "Funday"');
end;

{ TPeriodTests }

procedure TPeriodTests.AddMonthsClampsToEndOfMonth;
begin
  Assert.AreEqual('2024-02-29', (D(2024, 1, 31) + Chrono.TPeriod.FromMonths(1)).ISO);
  Assert.AreEqual('2023-02-28', (D(2023, 1, 31) + Chrono.TPeriod.FromMonths(1)).ISO);
  Assert.AreEqual('2024-04-30', (D(2024, 3, 31) + Chrono.TPeriod.FromMonths(1)).ISO);
  Assert.AreEqual('2024-03-31', (D(2024, 1, 31) + Chrono.TPeriod.FromMonths(2)).ISO);
end;

procedure TPeriodTests.AddYearToFebruary29;
begin
  Assert.AreEqual('2025-02-28', (D(2024, 2, 29) + Chrono.TPeriod.FromYears(1)).ISO);
  Assert.AreEqual('2028-02-29', (D(2024, 2, 29) + Chrono.TPeriod.FromYears(4)).ISO);
  Assert.AreEqual('2023-02-28', (D(2024, 2, 29) - Chrono.TPeriod.FromYears(1)).ISO);
end;

procedure TPeriodTests.MonthsCarryAcrossYearBoundary;
begin
  Assert.AreEqual('2025-01-15', (D(2024, 12, 15) + Chrono.TPeriod.FromMonths(1)).ISO);
  Assert.AreEqual('2024-12-15', (D(2025, 1, 15) - Chrono.TPeriod.FromMonths(1)).ISO);
  Assert.AreEqual('2026-03-15', (D(2024, 12, 15) + Chrono.TPeriod.FromMonths(15)).ISO);
  Assert.AreEqual('2023-09-15', (D(2024, 12, 15) - Chrono.TPeriod.FromMonths(15)).ISO);
end;

procedure TPeriodTests.AddCombinedPeriod;
begin
  Assert.AreEqual('2025-03-11', D(2024, 1, 1).Plus(Chrono.TPeriod.Create(1, 2, 10)).ISO);
  // Days are added after the month arithmetic (and its clamping).
  Assert.AreEqual('2024-03-01', D(2024, 1, 31).Plus(Chrono.TPeriod.Create(0, 1, 1)).ISO);
  Assert.AreEqual('2023-10-22', D(2024, 1, 1).Minus(Chrono.TPeriod.Create(0, 2, 10)).ISO);
  Assert.AreEqual('2024-01-11', D(2024, 1, 1).Plus(Chrono.TPeriod.FromDays(10)).ISO);
end;

procedure TPeriodTests.Between;
var
  P: Chrono.TPeriod;
begin
  P := Chrono.TPeriod.Between(D(2024, 1, 31), D(2024, 3, 1));
  Assert.AreEqual(0, Integer(P.Years));
  Assert.AreEqual(1, Integer(P.Months));
  Assert.AreEqual(1, Integer(P.Days));

  P := Chrono.TPeriod.Between(D(2024, 3, 1), D(2024, 1, 31));
  Assert.AreEqual(0, Integer(P.Years));
  Assert.AreEqual(-1, Integer(P.Months));
  Assert.AreEqual(-1, Integer(P.Days));

  P := Chrono.TPeriod.Between(D(2020, 2, 29), D(2024, 2, 28));
  Assert.AreEqual(3, Integer(P.Years));
  Assert.AreEqual(11, Integer(P.Months));
  Assert.AreEqual(30, Integer(P.Days));

  P := Chrono.TPeriod.Between(D(1990, 5, 20), D(2024, 5, 20));
  Assert.IsTrue(P = Chrono.TPeriod.FromYears(34));

  Assert.IsTrue(Chrono.TPeriod.Between(D(2024, 5, 20), D(2024, 5, 20)).IsZero);
end;

procedure TPeriodTests.BetweenThenAddRestoresTarget;
const
  Offsets: array[0..18] of Integer = (-1000, -366, -365, -59, -31, -28, -1, 0, 1, 27, 28, 29, 30, 31, 59, 365, 366, 400, 1000);
var
  N, Offset: Integer;
  A, B: Chrono.TDate;
  Mismatch: string;
begin
  Mismatch := '';
  for N := Integer(D(2023, 1, 1)) to Integer(D(2025, 12, 31)) do
  begin
    A := Chrono.TDate(N);
    for Offset in Offsets do
    begin
      B := A + Offset;
      if A + Chrono.TPeriod.Between(A, B) <> B then
      begin
        Mismatch := A.ISO + ' + Between(' + A.ISO + ', ' + B.ISO + ') = ' +
          (A + Chrono.TPeriod.Between(A, B)).ISO;
        Break;
      end;
    end;
    if Mismatch <> '' then
      Break;
  end;
  Assert.AreEqual('', Mismatch);
end;

procedure TPeriodTests.Operators;
var
  P: Chrono.TPeriod;
begin
  P := Chrono.TPeriod.Create(1, 2, 3) + Chrono.TPeriod.Create(0, 1, 1);
  Assert.IsTrue(P = Chrono.TPeriod.Create(1, 3, 4));
  P := P - Chrono.TPeriod.FromYears(1);
  Assert.IsTrue(P = Chrono.TPeriod.Create(0, 3, 4));
  Assert.IsTrue(-P = Chrono.TPeriod.Create(0, -3, -4));
  Assert.IsTrue(P.Negate <> P);
  Assert.IsTrue(Chrono.TPeriod.Zero.IsZero);
end;

procedure TPeriodTests.ToStringUsesLocalizedUnits;
var
  Y, M, Dd: string;
begin
  Y := Chrono.TDatePart.Year.GetShortName;
  M := Chrono.TDatePart.Month.GetShortName;
  Dd := Chrono.TDatePart.Day.GetShortName;
  Assert.AreEqual('1' + Y + ' 2' + M + ' 3' + Dd, Chrono.TPeriod.Create(1, 2, 3).ToString);
  Assert.AreEqual('5' + M, Chrono.TPeriod.FromMonths(5).ToString);
  Assert.AreEqual('0' + Dd, Chrono.TPeriod.Zero.ToString);
end;

{ TDurationTests }

procedure TDurationTests.FullWidthArithmetic;
const
  Big = Int64(9007199254740993);
begin
  var Span := Chrono.TDuration.FromMilliseconds(Big);
  Assert.AreEqual(Big, (Span * 1).TotalMilliseconds);
  Assert.AreEqual(-Big, (Span * Int64(-1)).TotalMilliseconds);
  Span := Chrono.TDuration.FromDays(Int64(4294967296));
  Assert.AreEqual(Int64(4294967296), Span.Days);
  Assert.AreEqual('4294967296 00:00:00.000', Span.ToString);
end;

procedure TDurationTests.Components;
var
  Dur: Chrono.TDuration;
begin
  Dur := Chrono.TDuration.FromHours(25) + Chrono.TDuration.FromMilliseconds(1234);
  Assert.AreEqual(1, Integer(Dur.Days));
  Assert.AreEqual(1, Integer(Dur.Hours));
  Assert.AreEqual(0, Integer(Dur.Minutes));
  Assert.AreEqual(1, Integer(Dur.Seconds));
  Assert.AreEqual(234, Integer(Dur.Milliseconds));
  Assert.AreEqual(Int64(90001234), Dur.TotalMilliseconds);
  Assert.AreEqual(25.00034277778, Dur.TotalHours, 1E-9);
  Assert.AreEqual('1 01:00:01.234', Dur.ToString);
  Assert.AreEqual('00:01:30.000', Chrono.TDuration.FromSeconds(90).ToString);
  Assert.AreEqual(Int64(86400000), Chrono.TDuration.FromDays(1).TotalMilliseconds);
end;

procedure TDurationTests.Negative;
var
  Dur: Chrono.TDuration;
begin
  Dur := Chrono.TDuration.FromMinutes(-90);
  Assert.IsTrue(Dur.IsNegative);
  Assert.AreEqual('-01:30:00.000', Dur.ToString);
  Assert.AreEqual(1, Integer(Dur.Hours));
  Assert.IsTrue(Dur.Abs = Chrono.TDuration.FromMinutes(90));
  Assert.IsTrue(-Dur = Chrono.TDuration.FromMinutes(90));
  Assert.IsTrue(Dur.Negate = Chrono.TDuration.FromMinutes(90));
end;

procedure TDurationTests.Arithmetic;
begin
  Assert.AreEqual(Int64(135000), (Chrono.TDuration.FromSeconds(90) * 1.5).TotalMilliseconds);
  Assert.AreEqual(Int64(150000), (Chrono.TDuration.FromMinutes(10) div 4).TotalMilliseconds);
  Assert.IsTrue(Chrono.TDuration.FromSeconds(60) = Chrono.TDuration.FromMinutes(1));
  Assert.IsTrue(Chrono.TDuration.FromSeconds(59) < Chrono.TDuration.FromMinutes(1));
  Assert.IsTrue(Chrono.TDuration.FromHours(2) > Chrono.TDuration.FromMinutes(119));
  Assert.IsTrue((Chrono.TDuration.FromHours(1) - Chrono.TDuration.FromMinutes(60)).IsZero);
  Assert.IsTrue(Chrono.TDuration.Zero.IsZero);
end;

procedure TDurationTests.BetweenCrossesMidnight;
var
  A, B: Chrono.TDateTime;
begin
  A := Chrono.TDateTime.Create(D(2024, 3, 15), T(23, 0, 0));
  B := Chrono.TDateTime.Create(D(2024, 3, 16), T(1, 30, 0));
  Assert.AreEqual(Int64(MSecs(2, 30, 0)), Chrono.TDuration.Between(A, B).TotalMilliseconds);
  Assert.AreEqual(Int64(-MSecs(2, 30, 0)), Chrono.TDuration.Between(B, A).TotalMilliseconds);
end;

{ TTimeTests }

procedure TTimeTests.SymmetricUnits;
var
  Time: Chrono.TTime;
begin
  Time := T(1, 0, 0);
  Assert.IsTrue(Chrono.THours(1) = Time);
  Assert.IsTrue(Chrono.TMinutes(60) = Time);
  Assert.IsTrue(Chrono.TSeconds(3600) = Time);
  Assert.IsTrue(Chrono.TMilliseconds(3600000) = Time);
  Assert.IsTrue(Chrono.TMilliseconds(0) <> Time);
  Assert.IsTrue(Time < Chrono.THours(1000));
  Assert.IsTrue(Chrono.TMinutes(Low(Integer)) < Time);
  Assert.IsTrue(Chrono.TSeconds(High(Integer)) > Time);
  Assert.IsTrue(Time + Chrono.TMilliseconds(500) = Time + 500);
  var DT := Chrono.TDateTime.Create(D(2024, 1, 31), Time);
  Assert.AreEqual('2024-02-29T01:00:00', DT.Plus(Chrono.TMonths(1)).ISO);
  Assert.AreEqual('2024-01-30T23:00:00', (DT - Chrono.THours(2)).ISO);
  Assert.AreEqual(Int64(7200000), Chrono.TDuration.FromHours(Chrono.THours(2)).TotalMilliseconds);
  Assert.IsTrue(Time - Chrono.TMilliseconds(1) = T(0, 59, 59, 999));
end;

procedure TTimeTests.StrictMIME;
var
  Time: Chrono.TTime;
begin
  Time := T(11, 22, 33);
  Assert.WillRaise(procedure begin Time.MIME := 'abc:15'; end, EConvertError);
  Assert.WillRaise(procedure begin Time.MIME := '12::34'; end, EConvertError);
  Assert.WillRaise(procedure begin Time.MIME := '12:'; end, EConvertError);
  Assert.WillRaise(procedure begin Time.MIME := '25 PM'; end, EConvertError);
  Assert.WillRaise(procedure begin Time.MIME := '12:00 PM extra'; end, EConvertError);
  Assert.WillRaise(procedure begin Time.MIME := '12:00:00:00'; end, EConvertError);
  Assert.AreEqual('11:22:33', Time.MIME);
end;

procedure TTimeTests.Components;
var
  Time: Chrono.TTime;
  H, M, S, MS: Word;
begin
  Time := T(13, 45, 30, 250);
  Assert.AreEqual(13, Integer(Time.Hour));
  Assert.AreEqual(45, Integer(Time.Minute));
  Assert.AreEqual(30, Integer(Time.Second));
  Assert.AreEqual(250, Integer(Time.Millisecond));
  Assert.AreEqual(MSecs(13, 45, 30, 250), Integer(Time));
  Time.Decode(H, M, S, MS);
  Assert.AreEqual(13, Integer(H));
  Assert.AreEqual(45, Integer(M));
  Assert.AreEqual(30, Integer(S));
  Assert.AreEqual(250, Integer(MS));
  Time.Minute := 5;
  Assert.AreEqual(MSecs(13, 5, 30, 250), Integer(Time));
  Assert.AreEqual(MSecs(23, 59, 59, 999), Integer(T(23, 59, 59, 999)));
end;

procedure TTimeTests.ComponentsAreValidated;
var
  Time: Chrono.TTime;
begin
  AssertInvalidTime(24, 0, 0, 0);
  AssertInvalidTime(23, 60, 0, 0);
  AssertInvalidTime(23, 59, 60, 0);
  AssertInvalidTime(23, 59, 59, 1000);
  AssertInvalidTime(-1, 0, 0, 0);
  Assert.IsTrue(Chrono.TTime.IsValid(23, 59, 59, 999));

  Assert.IsTrue(Chrono.TTime.TryCreate(7, 15, 0, Time));
  Assert.AreEqual(MSecs(7, 15, 0), Integer(Time));
  Assert.IsFalse(Chrono.TTime.TryCreate(7, 75, 0, Time));
  Assert.AreEqual(0, Integer(Time));

  // Raw values and named units outside one day are rejected as well.
  Assert.WillRaise(
    procedure
    var
      Time: Chrono.TTime;
    begin
      Time := Chrono.TTime(MSecsPerDay);
    end, EConvertError);
  Assert.WillRaise(
    procedure
    var
      Time: Chrono.TTime;
    begin
      Time := Chrono.TTime(-1);
    end, EConvertError);
  Assert.WillRaise(
    procedure
    var
      Time: Chrono.TTime;
    begin
      Time := Chrono.TTime(Chrono.THours(24));
    end, EConvertError);
  Assert.WillRaise(
    procedure
    var
      Time: Chrono.TTime;
    begin
      Time := T(10, 0, 0);
      Time.Hour := 24;
    end, EConvertError);
  Assert.WillRaise(
    procedure
    var
      Time: Chrono.TTime;
    begin
      Time.MIME := '25:00';
    end, EConvertError);
end;

procedure TTimeTests.ISO;
var
  Time: Chrono.TTime;
begin
  Assert.AreEqual('13:45:30.250', T(13, 45, 30, 250).ISO);
  Assert.AreEqual('00:00:00', Chrono.TTime.Zero.ISO);
  Time.ISO := '08:05:09';
  Assert.AreEqual(MSecs(8, 5, 9), Integer(Time));
end;

procedure TTimeTests.MIME;
var
  Time: Chrono.TTime;
begin
  Assert.AreEqual('13:45:30', T(13, 45, 30).MIME);
  Time.MIME := T(13, 45, 30).MIME; // reading and writing use the same format
  Assert.AreEqual(MSecs(13, 45, 30), Integer(Time));
  Time.MIME := '1:30 PM';
  Assert.AreEqual(MSecs(13, 30, 0), Integer(Time));
  Time.MIME := '12:00 AM';
  Assert.AreEqual(0, Integer(Time));
  Time.MIME := '12:15 pm';
  Assert.AreEqual(MSecs(12, 15, 0), Integer(Time));
  Time.MIME := '23:59:58';
  Assert.AreEqual(MSecs(23, 59, 58), Integer(Time));
end;

procedure TTimeTests.SystemDateTimeRoundTrip;
var
  Ms: Integer;
  Time: Chrono.TTime;
  Mismatch: string;
begin
  // System.TDateTime -> TTime drops the date, so it is an explicit conversion.
  Time := Chrono.TTime(EncodeTime(6, 0, 0, 0));
  Assert.AreEqual(6, Integer(Time.Hour));
  Assert.AreEqual(0.25, Double(System.TDateTime(Time)), 1E-12);
  Time := Chrono.TTime(EncodeDateTime(2024, 3, 15, 23, 59, 59, 999));
  Assert.AreEqual(MSecs(23, 59, 59, 999), Integer(Time));

  Mismatch := '';
  Ms := 0;
  while Ms < MSecsPerDay do
  begin
    Time := Chrono.TTime(Ms);
    if Integer(Chrono.TTime(System.TDateTime(Time))) <> Ms then
    begin
      Mismatch := 'Round trip of ' + IntToStr(Ms) + ' ms';
      Break;
    end;
    Inc(Ms, 997);
  end;
  Assert.AreEqual('', Mismatch);
end;

procedure TTimeTests.NamedUnits;
var
  Time: Chrono.TTime;
begin
  Time := T(13, 0, 30);
  Assert.AreEqual(MSecs(15, 0, 30), Integer(Time + Chrono.THours(2)));
  Assert.AreEqual(MSecs(12, 15, 30), Integer(Time - Chrono.TMinutes(45)));
  Assert.AreEqual(MSecs(13, 1, 0), Integer(Time + Chrono.TSeconds(30)));
  Assert.IsTrue(Time > Chrono.THours(13));
  Assert.IsTrue(Time < Chrono.THours(14));
  Assert.IsTrue(Chrono.THours(14) > Time);
  Assert.IsTrue(Time >= Chrono.TMinutes(13 * 60));
  Assert.IsTrue(T(8, 0, 0) = Chrono.THours(8));
  Assert.AreEqual(13, Integer(Chrono.THours(Time)));
  Assert.AreEqual(13 * 60, Integer(Chrono.TMinutes(Time)));
end;

procedure TTimeTests.ArithmeticWrapsAroundMidnight;
var
  Time: Chrono.TTime;
  ThreeDays: Integer;
begin
  // A plain Integer means milliseconds. It has to be typed: an untyped constant
  // fits the THours/TMinutes/TSeconds overloads equally well.
  ThreeDays := MSecsPerDay * 3;
  Assert.AreEqual('01:00:00', (T(23, 0, 0) + Chrono.THours(2)).ISO);
  Assert.AreEqual('23:30:00', (T(0, 30, 0) - Chrono.THours(1)).ISO);
  Assert.AreEqual('00:15:00', (T(23, 45, 0) + Chrono.TMinutes(30)).ISO);
  Assert.AreEqual('23:59:30', (T(0, 0, 10) - Chrono.TSeconds(40)).ISO);
  Assert.AreEqual('11:30:00', (T(12, 0, 0) + Chrono.TMinutes(-30)).ISO);
  Assert.AreEqual(MSecs(10, 0, 0), Integer(T(10, 0, 0) + ThreeDays));
  Assert.AreEqual(MSecs(23, 0, 0), Integer(T(22, 0, 0) + Chrono.TDuration.FromHours(25)));
  Assert.AreEqual(MSecs(23, 30, 0), Integer(T(1, 0, 0) - Chrono.TDuration.FromMinutes(90)));
  Assert.AreEqual(MSecs(1, 0, 0), Integer(T(1, 0, 0) + Chrono.TDuration.FromDays(1000)));

  Time := T(23, 59, 59, 999);
  Inc(Time);
  Assert.AreEqual(0, Integer(Time));
  Dec(Time);
  Assert.AreEqual(MSecs(23, 59, 59, 999), Integer(Time));
end;

procedure TTimeTests.SubtractGivesDuration;
begin
  Assert.AreEqual(Int64(MSecs(1, 30, 0)), (T(10, 0, 0) - T(8, 30, 0)).TotalMilliseconds);
  Assert.IsTrue((T(8, 30, 0) - T(10, 0, 0)).IsNegative);
end;

procedure TTimeTests.VariantConversion;
var
  V: Variant;
  Time: Chrono.TTime;
begin
  V := Variant(T(6, 30, 0));
  Assert.AreEqual(Integer(varDate), Integer(VarType(V)));
  Time := Chrono.TTime(V);
  Assert.AreEqual(MSecs(6, 30, 0), Integer(Time));
  // Without the cast the value goes through System.TDateTime, with the same result.
  V := T(6, 30, 0);
  Assert.AreEqual(Integer(varDate), Integer(VarType(V)));
  Assert.AreEqual(MSecs(6, 30, 0), Integer(Chrono.TTime(V)));
end;

{ TSystemDateTimeConversionTests }

procedure TSystemDateTimeConversionTests.ImplicitFromSystemDateTime;
var
  Sys: System.TDateTime;
  Value: Chrono.TDateTime;
begin
  Sys := EncodeDateTime(2024, 3, 15, 10, 20, 30, 400);
  Value := Sys;
  Assert.AreEqual('2024-03-15', Value.Date.ISO);
  Assert.AreEqual(MSecs(10, 20, 30, 400), Integer(Value.Time));
end;

procedure TSystemDateTimeConversionTests.ExplicitFromSystemDateTime;
var
  Sys: System.TDateTime;
begin
  Sys := EncodeDateTime(2024, 3, 15, 10, 20, 30, 400);
  Assert.AreEqual('2024-03-15', Chrono.TDateTime(Sys).Date.ISO);
  Assert.AreEqual(MSecs(10, 20, 30, 400), Integer(Chrono.TDateTime(Sys).Time));
end;

procedure TSystemDateTimeConversionTests.ConstructorFromSystemDateTime;
var
  Value: Chrono.TDateTime;
begin
  Value := Chrono.TDateTime.Create(EncodeDateTime(2024, 3, 15, 10, 20, 30, 400));
  Assert.AreEqual('2024-03-15', Value.Date.ISO);
  Assert.AreEqual(MSecs(10, 20, 30, 400), Integer(Value.Time));
end;

procedure TSystemDateTimeConversionTests.RoundTripToSystemDateTime;
var
  Sys, Back: System.TDateTime;
  Value: Chrono.TDateTime;
begin
  Sys := EncodeDateTime(2024, 3, 15, 10, 20, 30, 400);
  Value := Sys;
  Back := Value;
  Assert.AreEqual(Int64(0), MilliSecondsBetween(Sys, Back));
  Assert.AreEqual(Double(Sys), Double(Back), 1E-9);
end;

procedure TSystemDateTimeConversionTests.VariantRoundTrip;
var
  V: Variant;
  Value, Back: Chrono.TDateTime;
begin
  Value := Chrono.TDateTime.Create(D(2024, 3, 15), T(10, 20, 30, 400));
  V := Variant(Value);
  Assert.AreEqual(Integer(varDate), Integer(VarType(V)));
  // The documented way back from a Variant goes through System.TDateTime.
  Back := Chrono.TDateTime(System.TDateTime(V));
  Assert.AreEqual('2024-03-15', Back.Date.ISO);
  Assert.AreEqual(MSecs(10, 20, 30, 400), Integer(Back.Time));
  // Without the cast the value goes through System.TDateTime, with the same result.
  V := Value;
  Assert.AreEqual(Integer(varDate), Integer(VarType(V)));
  Back := Chrono.TDateTime(System.TDateTime(V));
  Assert.AreEqual('2024-03-15', Back.Date.ISO);
  Assert.AreEqual(MSecs(10, 20, 30, 400), Integer(Back.Time));
end;

procedure TSystemDateTimeConversionTests.TimeStampRoundTrip;
var
  TS: TTimeStamp;
  Value: Chrono.TDateTime;
begin
  Value := Chrono.TDateTime.Create(D(2024, 3, 15), T(10, 20, 30, 400));
  TS := Value;
  Assert.AreEqual(Integer(D(2024, 3, 15)), TS.Date);
  Assert.AreEqual(MSecs(10, 20, 30, 400), TS.Time);
  Value := Chrono.TDateTime.Zero;
  Value := TS;
  Assert.AreEqual('2024-03-15', Value.Date.ISO);
  Assert.AreEqual(MSecs(10, 20, 30, 400), Integer(Value.Time));
end;

procedure TSystemDateTimeConversionTests.DateBefore1899;
var
  Sys, Back: System.TDateTime;
  Value: Chrono.TDateTime;
  TS: TTimeStamp;
begin
  // System.TDateTime is negative here; its fraction is a time of day whose sign is ignored.
  Sys := EncodeDateTime(1850, 6, 1, 18, 0, 0, 0);
  Value := Sys;
  Assert.AreEqual('1850-06-01', Value.Date.ISO);
  Assert.AreEqual('18:00:00', TimeOf(Value));
  Back := Value;
  Assert.AreEqual(DateTimeToStr(Sys, TFormatSettings.Invariant), DateTimeToStr(Back, TFormatSettings.Invariant));
  TS := Value;
  Assert.AreEqual(Integer(D(1850, 6, 1)), TS.Date);
  Assert.AreEqual(MSecs(18, 0, 0), TS.Time);
end;

procedure TSystemDateTimeConversionTests.JustBeforeMidnightRoundsIntoNextDay;
var
  Sys: System.TDateTime;
  Value: Chrono.TDateTime;
begin
  // 0.6 ms before midnight rounds to midnight of the NEXT day, not of the same day.
  Sys := EncodeDateTime(2024, 3, 15, 23, 59, 59, 999) + 0.6 / MSecsPerDay;
  Value := Sys;
  Assert.AreEqual('2024-03-16', Value.Date.ISO);
  Assert.AreEqual(0, Integer(Value.Time));
end;

procedure TSystemDateTimeConversionTests.ExplicitDateAndTimeCasts;
var
  Sys: System.TDateTime;
  V: Variant;
  TS: TTimeStamp;
begin
  // Each path must add DateDelta exactly once (see the compiler issue noted in
  // ChronoTypes.pas next to Chrono.TDateTime's Variant operator).
  Sys := EncodeDateTime(2024, 3, 15, 10, 20, 30, 400);
  Assert.AreEqual('2024-03-15', Chrono.TDate(Sys).ISO);
  Assert.AreEqual(MSecs(10, 20, 30, 400), Integer(Chrono.TTime(Sys)));
  V := Sys;
  Assert.AreEqual('2024-03-15', Chrono.TDate(V).ISO);
  Assert.AreEqual(MSecs(10, 20, 30, 400), Integer(Chrono.TTime(V)));
  TS := DateTimeToTimeStamp(Sys);
  Assert.AreEqual('2024-03-15', Chrono.TDate(TS).ISO);
  Assert.AreEqual(MSecs(10, 20, 30, 400), Integer(Chrono.TTime(TS)));
end;

{ TDateTimeTests }

procedure TDateTimeTests.ISOExchange;
var
  DT, Saved: Chrono.TDateTime;
  Date: Chrono.TDate;
  Time: Chrono.TTime;
  Sep: Char;
begin
  Sep := FormatSettings.TimeSeparator;
  try
    FormatSettings.TimeSeparator := '.';
    Saved := Chrono.TDateTime.Create(D(1, 1, 1), T(0, 0, 0, 7));
    Assert.AreEqual('0001-01-01T00:00:00.007', Saved.ISO);
    DT.ISO := Saved.ISO;
    Assert.IsTrue(DT = Saved);
    Assert.IsFalse(DT.TryParseISO('0001-01-01T24:00:00'));
    Assert.IsTrue(DT = Saved);
    Assert.IsFalse(DT.TryParseISO('2024-03-25T12:00:00Z'));
    Assert.IsTrue(Time.TryParseISO('12:00:00.1'));
    Assert.AreEqual(100, Integer(Time.Millisecond));
    Assert.IsTrue(Time.TryParseISO('12:00:00.01'));
    Assert.AreEqual(10, Integer(Time.Millisecond));
    Assert.IsFalse(Time.TryParseISO('12:00:00.0000'));
    Assert.IsFalse(Time.TryParseISO('2024-02-29'));
    Assert.IsFalse(Time.TryParseISO('12.00.00'));
    Assert.IsFalse(Date.TryParseISO('2024-2-29'));
    Assert.IsTrue(Date.TryParseISO('2024-02-29'));
    Assert.IsFalse(Date.TryParseISO('2025-02-29'));
    Assert.AreEqual('2024-02-29', Date.ISO);
  finally
    FormatSettings.TimeSeparator := Sep;
  end;
end;

procedure TDateTimeTests.ExtremeDurationsRaiseDateRange;
var
  DT: Chrono.TDateTime;
begin
  DT := Chrono.TDateTime.Create(D(2024, 2, 29), T(23, 59, 59, 999));
  Assert.WillRaise(procedure begin DT := DT + Chrono.TDuration.FromDays(Int64(4294967296)); end, EConvertError);
  Assert.WillRaise(procedure begin DT := DT + Chrono.TDuration.FromMilliseconds(High(Int64)); end, EConvertError);
  Assert.WillRaise(procedure begin DT := DT - Chrono.TDuration.FromMilliseconds(Low(Int64)); end, EConvertError);
end;

procedure TDateTimeTests.AddDurationCrossesMidnightForward;
var
  Value: Chrono.TDateTime;
begin
  Value := Chrono.TDateTime.Create(D(2024, 12, 31), T(23, 30, 0)) + Chrono.TDuration.FromHours(1);
  Assert.AreEqual('2025-01-01', Value.Date.ISO);
  Assert.AreEqual('00:30:00', TimeOf(Value));
  Value := Chrono.TDateTime.Create(D(2024, 3, 15), T(12, 0, 0)).Plus(Chrono.TDuration.FromHours(36));
  Assert.AreEqual('2024-03-17', Value.Date.ISO);
  Assert.AreEqual('00:00:00', TimeOf(Value));
end;

procedure TDateTimeTests.SubtractDurationCrossesMidnightBackward;
var
  Value: Chrono.TDateTime;
begin
  Value := Chrono.TDateTime.Create(D(2024, 3, 15), T(0, 30, 0)) - Chrono.TDuration.FromHours(1);
  Assert.AreEqual('2024-03-14', Value.Date.ISO);
  Assert.AreEqual('23:30:00', TimeOf(Value));
  Value := Chrono.TDateTime.Create(D(2024, 3, 15), T(0, 0, 0)).Minus(Chrono.TDuration.FromMilliseconds(1));
  Assert.AreEqual('2024-03-14', Value.Date.ISO);
  Assert.AreEqual(MSecs(23, 59, 59, 999), Integer(Value.Time));
end;

procedure TDateTimeTests.AddNegativeDays;
var
  Value: Chrono.TDateTime;
begin
  Value := Chrono.TDateTime.Create(D(2024, 3, 1), T(9, 15, 0)) + Chrono.TDuration.FromDays(-3);
  Assert.AreEqual('2024-02-27', Value.Date.ISO);
  Assert.AreEqual('09:15:00', TimeOf(Value));
end;

procedure TDateTimeTests.SubtractGivesDuration;
var
  A, B: Chrono.TDateTime;
begin
  A := Chrono.TDateTime.Create(D(2024, 3, 15), T(8, 0, 0));
  B := Chrono.TDateTime.Create(D(2024, 3, 17), T(9, 30, 0));
  Assert.AreEqual(Int64(2) * MSecsPerDay + MSecs(1, 30, 0), (B - A).TotalMilliseconds);
  Assert.AreEqual(49.5, (B - A).TotalHours, 1E-12);
end;

procedure TDateTimeTests.AddPeriodKeepsTime;
var
  Value: Chrono.TDateTime;
begin
  Value := Chrono.TDateTime.Create(D(2024, 1, 31), T(17, 45, 0)) + Chrono.TPeriod.FromMonths(1);
  Assert.AreEqual('2024-02-29', Value.Date.ISO);
  Assert.AreEqual('17:45:00', TimeOf(Value));
  Value := Value.Minus(Chrono.TPeriod.FromYears(1));
  Assert.AreEqual('2023-02-28', Value.Date.ISO);
  Assert.AreEqual('17:45:00', TimeOf(Value));
end;

procedure TDateTimeTests.StartAndEndOfDay;
var
  Value: Chrono.TDateTime;
begin
  Value := Chrono.TDateTime.Create(D(2024, 3, 15), T(17, 45, 12, 345));
  Assert.AreEqual(0, Integer(Value.StartOfDay.Time));
  Assert.AreEqual(MSecs(23, 59, 59, 999), Integer(Value.EndOfDay.Time));
  Assert.AreEqual('2024-03-15', Value.EndOfDay.Date.ISO);
  Assert.AreEqual('2024-03-16', Value.WithDate(D(2024, 3, 16)).Date.ISO);
  Assert.AreEqual('06:00:00', TimeOf(Value.WithTime(T(6, 0, 0))));
end;

procedure TDateTimeTests.CreateFromDateIsMidnight;
var
  Value: Chrono.TDateTime;
begin
  Value := Chrono.TDateTime.Create(D(2024, 1, 1));
  Assert.AreEqual('2024-01-01', Value.Date.ISO);
  Assert.AreEqual(0, Integer(Value.Time));
  Assert.IsTrue(Value = Chrono.TDateTime(D(2024, 1, 1)));
end;

procedure TDateTimeTests.ArithmeticIsRangeChecked;
begin
  Assert.WillRaise(
    procedure
    var
      Value: Chrono.TDateTime;
    begin
      Value := Chrono.TDateTime.Create(D(9999, 12, 31), T(23, 0, 0)) + Chrono.TDuration.FromHours(2);
    end, EConvertError);
  Assert.WillRaise(
    procedure
    var
      Value: Chrono.TDateTime;
    begin
      Value := Chrono.TDateTime.Create(D(1, 1, 1), T(1, 0, 0)) - Chrono.TDuration.FromHours(2);
    end, EConvertError);
end;

procedure TDateTimeTests.Comparison;
var
  A, B, C: Chrono.TDateTime;
begin
  A := Chrono.TDateTime.Create(D(2024, 3, 15), T(23, 0, 0));
  B := Chrono.TDateTime.Create(D(2024, 3, 16), T(1, 0, 0));
  C := Chrono.TDateTime.Create(D(2024, 3, 16), T(2, 0, 0));
  Assert.IsTrue(A < B);
  Assert.IsTrue(B < C);
  Assert.IsTrue(C > A);
  Assert.IsTrue(B <= B);
  Assert.IsTrue(B >= B);
  Assert.IsTrue(A <> B);
  Assert.IsTrue(A = Chrono.TDateTime.Create(D(2024, 3, 15), T(23, 0, 0)));
end;

{ TCalendarUnitTests }

procedure TCalendarUnitTests.ISOWeekYears;
var
  Week: Chrono.TISOWeek;
begin
  Week := D(2021, 1, 1).ISOWeek;
  Assert.AreEqual(2020, Integer(Week.Year));
  Assert.AreEqual(53, Integer(Week.Week));
  Assert.AreEqual('2021-01-01', Week.DateOf(Chrono.Friday).ISO);
  Week := Chrono.TISOWeek.Create(2019, 1);
  Assert.AreEqual('2018-12-31', Week.DateOf(Chrono.Monday).ISO);
  Assert.WillRaise(procedure begin Week := Chrono.TISOWeek.Create(2021, 53); end, EConvertError);
  // Cross-check one complete Gregorian cycle against the RTL.
  for var Stamp := Integer(D(2000, 1, 1)) to Integer(D(2399, 12, 31)) do
  begin
    var Date := Chrono.TDate(Stamp);
    var ISOYear: Word;
    Week := Date.ISOWeek;
    if (Week.Week <> WeekOfTheYear(System.TDateTime(Date), ISOYear)) or
       (Integer(Week.Year) <> ISOYear) or (Week.DateOf(Date.Weekday) <> Date) then
      Assert.Fail(Date.ISO);
  end;
  Assert.AreEqual('0001-01-01', D(1, 1, 1).ISOWeek.DateOf(Chrono.Monday).ISO);
  Assert.AreEqual('9999-12-31', D(9999, 12, 31).ISOWeek.DateOf(Chrono.Friday).ISO);
end;

procedure TCalendarUnitTests.SequencesAndEmptyRanges;
var
  Y: Chrono.TYear;
  Q: Chrono.TQuarterOfYear;
  Visits: Integer;
begin
  Y := 9999;
  for Q in Default(Chrono.TQuarterOfYear.TSequence) do Assert.Fail('Default quarter sequence');
  for var Month in Default(Chrono.TMonthOfYear.TSequence) do Assert.Fail('Default month sequence');
  Assert.AreEqual(0, Chrono.CountWorkingDays(Default(Chrono.TDate.TSequence)));
  Assert.AreEqual(12, Y.Months.Count);
  Assert.AreEqual(4, Y.Quarters.Count);
  Visits := 0;
  for Q in Y.Quarters do
  begin
    Inc(Visits);
    Assert.IsTrue(Q.Year = Y);
    Assert.AreEqual(Visits, Integer(Q.Quarter));
  end;
  Assert.AreEqual(4, Visits);
  var Last := Chrono.TQuarterOfYear.Create(2024, 4);
  Visits := 0;
  for Q in Chrono.TQuarterOfYear.Sequence(Last, Last + 2) do
  begin
    Assert.IsTrue(Q = Last + Word(Visits));
    Inc(Visits);
  end;
  Assert.AreEqual(3, Visits);
  Assert.AreEqual(0, Chrono.TQuarterOfYear.Sequence(Last, Last - 2).Count);
  var M := Chrono.TMonthOfYear.Create(2024, 5);
  Assert.AreEqual(0, Chrono.TMonthOfYear.Sequence(M, M - 2).Count);
  Assert.AreEqual(0, Chrono.TQuarter.Range(Chrono.Quarter4, Chrono.Quarter1).Count);
  Assert.AreEqual(0, Chrono.TMonth.TSequence.Create(Chrono.March, Chrono.January).Count);
  var Date := D(2024, 1, 10);
  Assert.AreEqual(0, Chrono.TDate.Sequence(Date, Date - 3).Count);
  Assert.IsTrue(Length(Chrono.TDate.Range(Date, Date - 3)) = 0);
end;

procedure TCalendarUnitTests.ComponentParsingAndRecurringDate;
var
  M: Chrono.TMonth;
  Q: Chrono.TQuarter;
  Day, Earlier: Chrono.TDay;
  Date: Chrono.TDate;
begin
  var Settings := TFormatSettings.Invariant;
  Settings.LongMonthNames[2] := 'TestFebruary';
  M.Parse('TestFebruary', Settings);
  Assert.IsTrue(M = Chrono.February);
  Assert.IsTrue(M.TryParse(Chrono.March.ToString));
  Assert.IsFalse(M.TryParse(''));
  Assert.IsTrue(M = Chrono.March);
  Assert.IsTrue(Q.TryParse('IV'));
  Assert.IsFalse(Q.TryParse('12'));
  Assert.IsFalse(Q.TryParse('IVextra'));
  Assert.IsTrue(Q = Chrono.Quarter4);
  Day := 9;
  Earlier := 13;
  Assert.AreEqual(-4, Day - Earlier);
  var Anniversary := Chrono.TDayOfMonth.Create(2, 29);
  Assert.IsTrue(Anniversary.TryAtYear(2000, Date));
  Assert.AreEqual('2000-02-29', Date.ISO);
  Assert.IsFalse(Anniversary.TryAtYear(1900, Date));
  Assert.IsTrue(Date = Chrono.TDate.Zero);
  Assert.WillRaise(procedure begin Anniversary := Chrono.TDayOfMonth.Create(4, 31); end, EConvertError);
end;

procedure TCalendarUnitTests.LeapYearsMatchRtl;
var
  Year: Word;
begin
  for Year := 1 to 9999 do
    if Chrono.TYear(Year).IsLeap <> IsLeapYear(Year) then
      Assert.Fail('IsLeap(' + IntToStr(Year) + ')');
end;

procedure TCalendarUnitTests.ComponentNumbersAreValidated;
begin
  Assert.AreEqual(1, Integer(Word(Chrono.TYear(1))));
  Assert.AreEqual(9999, Integer(Word(Chrono.TYear(9999))));
  Assert.WillRaise(procedure var Y: Chrono.TYear; begin Y := Chrono.TYear(0); end, EConvertError);
  Assert.WillRaise(procedure var Y: Chrono.TYear; begin Y := Chrono.TYear(10000); end, EConvertError);
  Assert.WillRaise(procedure var Y: Chrono.TYear; begin Y := Chrono.TYear('0'); end, EConvertError);
  Assert.WillRaise(procedure var M: Chrono.TMonth; begin M := Chrono.TMonth(0); end, EConvertError);
  Assert.WillRaise(procedure var M: Chrono.TMonth; begin M := Chrono.TMonth(13); end, EConvertError);
  Assert.WillRaise(procedure var Day: Chrono.TDay; begin Day := Chrono.TDay(0); end, EConvertError);
  Assert.WillRaise(procedure var Day: Chrono.TDay; begin Day := Chrono.TDay(32); end, EConvertError);
  Assert.WillRaise(procedure var Day: Chrono.TDay; begin Day := Chrono.TDay('32'); end, EConvertError);
  Assert.WillRaise(procedure var Q: Chrono.TQuarter; begin Q := Chrono.TQuarter(0); end, EConvertError);
  Assert.WillRaise(procedure var Q: Chrono.TQuarter; begin Q := Chrono.TQuarter(5); end, EConvertError);
  // Comparing with a number goes through the same validated conversion.
  Assert.IsTrue(D(2024, 12, 1).Month = 12);
  Assert.WillRaise(
    procedure
    begin
      if D(2024, 12, 1).Month = 2024 then
        Assert.Fail('2024 is not a month');
    end, EConvertError);
end;

procedure TCalendarUnitTests.MonthAndQuarterArithmeticWraps;
begin
  Assert.AreEqual(1, Integer(Word(Chrono.December + 1)));
  Assert.AreEqual(12, Integer(Word(Chrono.January - 1)));
  Assert.AreEqual(4, Integer(Word(Chrono.March + 25)));
  Assert.AreEqual(3, Integer(Word(Chrono.March - 24)));
  Assert.AreEqual(1, Integer(Word(Chrono.Quarter4 + 1)));
  Assert.AreEqual(4, Integer(Word(Chrono.Quarter1 - 1)));
  Assert.AreEqual(1, Integer(Word(Chrono.Quarter2 + 7)));
  // Differences are plain numbers.
  Assert.AreEqual(-11, Chrono.January - Chrono.December);
  Assert.AreEqual(3, Chrono.Quarter4 - Chrono.Quarter1);
end;

procedure TCalendarUnitTests.YearAndDayArithmeticIsRangeChecked;
var
  Day: Chrono.TDay;
begin
  Assert.AreEqual(2025, Integer(Word(Chrono.TYear(2024) + 1)));
  Assert.AreEqual(2000, Integer(Word(Chrono.TYear(2024) - 24)));
  Day := 30;
  Inc(Day);
  Assert.AreEqual(31, Integer(Word(Day)));
  Assert.WillRaise(procedure var Y: Chrono.TYear; begin Y := Chrono.TYear(9999) + 1; end, EConvertError);
  Assert.WillRaise(procedure var Y: Chrono.TYear; begin Y := Chrono.TYear(1) - 1; end, EConvertError);
  Assert.WillRaise(procedure var Day: Chrono.TDay; begin Day := Chrono.TDay(31) + 1; end, EConvertError);
  Assert.WillRaise(procedure var Day: Chrono.TDay; begin Day := 1; Dec(Day); end, EConvertError);
end;

procedure TCalendarUnitTests.MonthDays;
var
  Year: Word;
  Month: Integer;
begin
  Assert.AreEqual(29, Integer(Chrono.February.Days(2024)));
  Assert.AreEqual(28, Integer(Chrono.February.Days(1900)));
  Assert.AreEqual(29, Integer(Chrono.February.Days(2000)));
  Assert.AreEqual(30, Integer(Chrono.April.Days(2023)));
  Assert.AreEqual(31, Integer(Chrono.TMonthOfYear.Create(2023, Chrono.December).Days));
  for Year := 1 to 9999 do
    for Month := 1 to 12 do
      if Integer(Chrono.TMonth(Month).Days(Year)) <> DaysInAMonth(Year, Month) then
        Assert.Fail(Format('Days of %d-%d', [Year, Month]));
end;

procedure TCalendarUnitTests.MonthNames;
var
  Invariant: TFormatSettings;
begin
  Invariant := TFormatSettings.Invariant;
  Assert.AreEqual('March', Chrono.March.ToString(Invariant));
  Assert.AreEqual('Mar', Chrono.March.ToString(True, Invariant));
  // Parsing uses the global FormatSettings, so build the input from it.
  Assert.AreEqual(3, Integer(Word(Chrono.TMonth(FormatSettings.LongMonthNames[3]))));
  Assert.AreEqual(11, Integer(Word(Chrono.TMonth(FormatSettings.ShortMonthNames[11]))));
  Assert.WillRaiseWithMessage(
    procedure
    var
      Month: Chrono.TMonth;
    begin
      Month := Chrono.TMonth('Smarch');
    end, EConvertError, 'Invalid month name "Smarch"');
end;

procedure TCalendarUnitTests.QuarterParsing;
begin
  Assert.AreEqual(1, Integer(Word(Chrono.TQuarter('I'))));
  Assert.AreEqual(2, Integer(Word(Chrono.TQuarter('II'))));
  Assert.AreEqual(3, Integer(Word(Chrono.TQuarter('III'))));
  Assert.AreEqual(4, Integer(Word(Chrono.TQuarter('IV'))));
  Assert.AreEqual(3, Integer(Word(Chrono.TQuarter('3'))));
  Assert.AreEqual(3, Integer(Word(Chrono.TQuarter(#$2162))));
  Assert.AreEqual('IV', string(Chrono.Quarter4));
  Assert.WillRaise(
    procedure
    var
      Quarter: Chrono.TQuarter;
    begin
      Quarter := Chrono.TQuarter('X');
    end, EConvertError);
end;

procedure TCalendarUnitTests.QuarterRangeAndMonths;
var
  Q: Chrono.TQuarter;
  M: Chrono.TMonth;
  Order: string;
begin
  Assert.AreEqual(3, Chrono.TQuarter.Range(Chrono.Quarter1, Chrono.Quarter3).Count);
  Order := '';
  for Q in Chrono.TQuarter.Range(Chrono.Quarter2, Chrono.Quarter4) do
    Order := Order + string(Q) + ' ';
  Assert.AreEqual('II III IV ', Order);

  Assert.AreEqual(4, Integer(Word(Chrono.Quarter2.First)));
  Assert.AreEqual(6, Integer(Word(Chrono.Quarter2.Last)));
  Order := '';
  for M in Chrono.Quarter3.Months do
    Order := Order + IntToStr(Word(M)) + ' ';
  Assert.AreEqual('7 8 9 ', Order);
end;

procedure TCalendarUnitTests.MonthOfYearArithmetic;
var
  MY: Chrono.TMonthOfYear;
  Count: Integer;
begin
  MY := Chrono.TMonthOfYear.Create(2024, Chrono.December) + 1;
  Assert.AreEqual(2025, Integer(Word(MY.Year)));
  Assert.AreEqual(1, Integer(Word(MY.Month)));
  Dec(MY);
  Assert.AreEqual(2024, Integer(Word(MY.Year)));
  Assert.AreEqual(12, Integer(Word(MY.Month)));
  MY := MY - 13;
  Assert.AreEqual(2023, Integer(Word(MY.Year)));
  Assert.AreEqual(11, Integer(Word(MY.Month)));
  Assert.AreEqual(14, Chrono.TMonthOfYear.Create(2025, Chrono.January) - Chrono.TMonthOfYear.Create(2023, Chrono.November));
  Assert.IsTrue(Chrono.TMonthOfYear.Create(2023, Chrono.December) < Chrono.TMonthOfYear.Create(2024, Chrono.January));

  MY := Chrono.TMonthOfYear.Create(2024, Chrono.February);
  Assert.AreEqual('2024-02-01', MY.First.ISO);
  Assert.AreEqual('2024-02-29', MY.Last.ISO);
  Count := 0;
  for var Day in MY.Dates do
    Inc(Count);
  Assert.AreEqual(29, Count);

  Assert.WillRaise(
    procedure
    var
      MY: Chrono.TMonthOfYear;
    begin
      MY := Chrono.TMonthOfYear.Create(9999, Chrono.December) + 1;
    end, EConvertError);
  Assert.WillRaise(
    procedure
    var
      MY: Chrono.TMonthOfYear;
    begin
      MY := Chrono.TMonthOfYear.Create(1, Chrono.January) - 1;
    end, EConvertError);
end;

procedure TCalendarUnitTests.QuarterOfYearArithmetic;
var
  QY: Chrono.TQuarterOfYear;
  Order: string;
begin
  QY := Chrono.TQuarterOfYear.Create(2024, Chrono.Quarter4) + 1;
  Assert.AreEqual(2025, Integer(Word(QY.Year)));
  Assert.AreEqual(1, Integer(Word(QY.Quarter)));
  QY := QY - 2;
  Assert.AreEqual(2024, Integer(Word(QY.Year)));
  Assert.AreEqual(3, Integer(Word(QY.Quarter)));
  Assert.AreEqual(5, Chrono.TQuarterOfYear.Create(2025, Chrono.Quarter4) - Chrono.TQuarterOfYear.Create(2024, Chrono.Quarter3));

  QY := Chrono.TQuarterOfYear.Create(2024, Chrono.Quarter4);
  Assert.AreEqual(92, QY.Dates.Count);
  Assert.AreEqual('2024-10-01', QY.Dates.First.ISO);
  Assert.AreEqual('2024-12-31', QY.Dates.Last.ISO);
  Order := '';
  for var MY in QY.Months do
    Order := Order + IntToStr(Word(MY.Month)) + ' ';
  Assert.AreEqual('10 11 12 ', Order);

  QY := Chrono.TQuarterOfYear.Create(EncodeDate(2024, 5, 9));
  Assert.AreEqual(2, Integer(Word(QY.Quarter)));

  Assert.WillRaise(
    procedure
    var
      QY: Chrono.TQuarterOfYear;
    begin
      QY := Chrono.TQuarterOfYear.Create(9999, Chrono.Quarter4) + 1;
    end, EConvertError);
end;

procedure TCalendarUnitTests.DatePartNames;
var
  DatePart: Chrono.TDatePart;
  TimePart: Chrono.TTimePart;
begin
  for DatePart := Low(Chrono.TDatePart) to High(Chrono.TDatePart) do
  begin
    Assert.AreNotEqual('', DatePart.GetName);
    Assert.AreNotEqual('', DatePart.GetShortName);
  end;
  for TimePart := Low(Chrono.TTimePart) to High(Chrono.TTimePart) do
  begin
    Assert.AreNotEqual('', TimePart.GetName);
    Assert.AreNotEqual('', TimePart.GetShortName);
  end;
end;

{ TTimeZoneTests }

procedure TTimeZoneTests.ApplyFixedOffset;
begin
  var Local := Chrono.TDateTime.Create(D(2025, 1, 1), T(0, 15, 30, 100));
  var East := Chrono.TTimeZone('+05:30');
  var UTC := East.ToUTC(Local);
  Assert.AreEqual('2024-12-31T18:45:30.100', UTC.ISO);
  Assert.IsTrue(East.FromUTC(UTC) = Local);
  var West := Chrono.TTimeZone('-03:30');
  Assert.AreEqual('2025-01-01T03:45:30.100', West.ToUTC(Local).ISO);
  Assert.IsFalse(West.TryParse('+03:60'));
  Assert.AreEqual('-03:30', string(West));
  Assert.IsTrue(West.TryParse('Z'));
  Assert.IsTrue(West.FromUTC(Local) = Local);
end;

procedure TTimeZoneTests.ParseOffsets;
var
  Zone: Chrono.TTimeZone;
begin
  Zone := Chrono.TTimeZone('+03:00');
  Assert.AreEqual(-180, Integer(Zone.Bias));
  Assert.AreEqual('+03:00', string(Zone));
  Assert.AreEqual('+0300', Zone.MIME);

  Zone := Chrono.TTimeZone('-0530');
  Assert.AreEqual(330, Integer(Zone.Bias));
  Assert.AreEqual('-05:30', string(Zone));
  Assert.AreEqual('-0530', Zone.MIME);

  Assert.AreEqual(-300, Integer(Chrono.TTimeZone('+05').Bias));
  Assert.AreEqual(0, Integer(Chrono.TTimeZone('').Bias));
  Assert.AreEqual('+00:00', string(Chrono.TTimeZone('')));
  Assert.AreEqual(-1440, Integer(Chrono.TTimeZone('+24:00').Bias));
end;

procedure TTimeZoneTests.BadOffsetRaises;
begin
  // A sign, digits only, minutes up to 59, at most 24 hours
  for var Text in ['+0a', '+2x:00', '+03:75', '+2500', '-99:00'] do
    Assert.WillRaise(
      procedure
      var
        Zone: Chrono.TTimeZone;
      begin
        Zone := Chrono.TTimeZone(Text);
      end, EConvertError, Text);
end;

procedure TTimeZoneTests.ParseNamedZones;
begin
  Assert.AreEqual(0, Integer(Chrono.TTimeZone('UTC').Bias));
  Assert.AreEqual(0, Integer(Chrono.TTimeZone('GMT').Bias));
  Assert.AreEqual(0, Integer(Chrono.TTimeZone('Z').Bias));
  Assert.AreEqual(-60, Integer(Chrono.TTimeZone('A').Bias));
  Assert.AreEqual(-720, Integer(Chrono.TTimeZone('M').Bias));
  Assert.AreEqual(60, Integer(Chrono.TTimeZone('N').Bias));
  Assert.AreEqual(720, Integer(Chrono.TTimeZone('Y').Bias));
  // Names are not case-sensitive (RFC 5322).
  Assert.AreEqual(0, Integer(Chrono.TTimeZone('utc').Bias));
  Assert.AreEqual(720, Integer(Chrono.TTimeZone('y').Bias));
end;

procedure TTimeZoneTests.UnknownZoneRaises;
begin
  Assert.WillRaise(
    procedure
    var
      Zone: Chrono.TTimeZone;
    begin
      Zone := Chrono.TTimeZone('Mars/Olympus');
    end, EConvertError);
end;

procedure TTimeZoneTests.RegisterZone;
begin
  Chrono.TTimeZone.Register('TEST-MSK', -180);
  Assert.AreEqual(-180, Integer(Chrono.TTimeZone('TEST-MSK').Bias));
end;

procedure TTimeZoneTests.Subtract;
begin
  Assert.AreEqual(-120, Integer(Chrono.TTimeZone('+03:00') - Chrono.TTimeZone('+01:00')));
end;

procedure TTimeZoneTests.SystemZoneIsInRange;
var
  Bias: Integer;
begin
  Bias := Chrono.TTimeZone.System.Bias;
  Assert.IsTrue((Bias >= -24 * 60) and (Bias <= 24 * 60));
end;

{ TBasicCalendarTests }

procedure TBasicCalendarTests.WorkingDayArithmeticAndReset;
var
  Provider: Chrono.ICalendarProvider;
begin
  var Company := Chrono.TBasicCalendar.Create;
  Provider := Company;
  var Friday := D(2024, 12, 20);
  Company.WorkDay[Friday + 1] := True;
  Company.Holiday[Friday + 3] := True;
  Assert.IsTrue(Chrono.AddWorkingDays(Friday, 1, Provider) = Friday + 1);
  Assert.IsTrue(Chrono.AddWorkingDays(Friday + 4, -2, Provider) = Friday);
  Assert.IsTrue(Chrono.AddWorkingDays(Friday + 2, 0, Provider) = Friday + 2);
  Company.ClearWorkDay(Friday + 1);
  Assert.IsTrue(Chrono.AddWorkingDays(Friday, 1, Provider) = Friday + 4);
  Assert.AreEqual(2, Chrono.CountWorkingDays(Chrono.TDate.Sequence(Friday, Friday + 4), Provider));
  Company.WorkDay[Friday] := False;
  Company.ClearWorkDay(Friday);
  Assert.IsTrue(Provider.IsWorkDay(Friday));
end;

procedure TBasicCalendarTests.WeekendsAreNotWorkDays;
var
  Calendar: Chrono.ICalendarProvider;
begin
  Calendar := Chrono.TBasicCalendar.Create;
  Assert.IsTrue(Calendar.IsWeekEnd(D(2024, 3, 16)));   // Saturday
  Assert.IsTrue(Calendar.IsWeekEnd(D(2024, 3, 17)));   // Sunday
  Assert.IsFalse(Calendar.IsWeekEnd(D(2024, 3, 18)));  // Monday
  Assert.IsFalse(Calendar.IsWorkDay(D(2024, 3, 16)));
  Assert.IsTrue(Calendar.IsWorkDay(D(2024, 3, 18)));
end;

procedure TBasicCalendarTests.HolidaysAreNotWorkDays;
var
  Basic: Chrono.TBasicCalendar;
  Calendar: Chrono.ICalendarProvider;
begin
  Basic := Chrono.TBasicCalendar.Create;
  Calendar := Basic; // the interface reference owns the object
  Basic.Holiday[D(2024, 3, 8)] := True;
  Assert.IsTrue(Calendar.IsHoliday(D(2024, 3, 8)));
  Assert.IsFalse(Calendar.IsWorkDay(D(2024, 3, 8)));
  Assert.IsFalse(Calendar.IsHoliday(D(2024, 3, 7)));
  Basic.Holiday[D(2024, 3, 8)] := False;
  Assert.IsTrue(Calendar.IsWorkDay(D(2024, 3, 8)));
end;

procedure TBasicCalendarTests.WorkDayOverrideWins;
var
  Basic: Chrono.TBasicCalendar;
  Calendar: Chrono.ICalendarProvider;
begin
  Basic := Chrono.TBasicCalendar.Create;
  Calendar := Basic;
  Basic.WorkDay[D(2024, 4, 27)] := True;  // a working Saturday
  Basic.Holiday[D(2024, 4, 29)] := True;
  Basic.WorkDay[D(2024, 4, 29)] := True;  // the override beats the holiday
  Basic.WorkDay[D(2024, 4, 30)] := False; // a non-working Tuesday
  Assert.IsTrue(Calendar.IsWorkDay(D(2024, 4, 27)));
  Assert.IsTrue(Calendar.IsWorkDay(D(2024, 4, 29)));
  Assert.IsFalse(Calendar.IsWorkDay(D(2024, 4, 30)));
  Assert.IsTrue(Basic.WorkDay[D(2024, 4, 27)]);
  Assert.IsFalse(Basic.WorkDay[D(2024, 5, 2)], 'no override set');
end;

procedure TBasicCalendarTests.DefaultCalendar;
var
  Custom: Chrono.ICalendarProvider;
begin
  Assert.IsTrue(ChronoTypes.DefaultCalendar <> nil);
  Custom := Chrono.TBasicCalendar.Create;
  SetDefaultCalendar(Custom);
  try
    Assert.IsTrue(ChronoTypes.DefaultCalendar = Custom);
  finally
    SetDefaultCalendar(nil);
  end;
  Assert.IsTrue(ChronoTypes.DefaultCalendar <> nil);
  Assert.IsTrue(ChronoTypes.DefaultCalendar <> Custom);
end;

procedure TBasicCalendarTests.DateFlagsMatchDictionary;
var
  Flags: Chrono.TDateFlags;
  Reference: TDictionary<Integer, Boolean>;
  I, Key: Integer;
  Value, Expected: Boolean;
begin
  // Random inserts, overwrites and removals in a small key range, so that every
  // operation hits both present and absent keys; then every key is compared.
  RandSeed := 7;
  Flags := Chrono.TDateFlags.Create;
  Reference := TDictionary<Integer, Boolean>.Create;
  try
    for I := 1 to 5000 do
    begin
      Key := 738000 + Random(400);
      if Random(4) = 0 then
      begin
        Flags.Remove(Key);
        Reference.Remove(Key);
      end
      else
      begin
        Value := Random(2) = 0;
        Flags.AddOrSetValue(Key, Value);
        Reference.AddOrSetValue(Key, Value);
      end;
    end;
    Assert.AreEqual(Integer(Reference.Count), Flags.Count);
    for Key := 737990 to 738410 do
    begin
      Assert.AreEqual(Reference.TryGetValue(Key, Expected), Flags.TryGetValue(Key, Value), 'TryGetValue ' + IntToStr(Key));
      Assert.AreEqual(Expected, Value, 'value ' + IntToStr(Key)); // both False for a missing key
      Assert.AreEqual(Reference.ContainsKey(Key), Flags.ContainsKey(Key), 'ContainsKey ' + IntToStr(Key));
    end;
    Flags.Clear;
    Assert.AreEqual(0, Flags.Count);
    Assert.IsFalse(Flags.ContainsKey(738100));
  finally
    Reference.Free;
    Flags.Free;
  end;
end;

{ TLocaleTests }

// The message of the EConvertError that Proc raises; the test fails if it raises none.
function ConvertErrorMessage(const Proc: TProc): string;
begin
  try
    Proc;
  except
    on E: EConvertError do
      Exit(E.Message);
  end;
  Assert.Fail('EConvertError expected');
end;

// The locales of the language units, in the order of TLocaleTests.LanguageSamples.
function Languages: TArray<Chrono.TLocale>;
begin
  Result := [RussianLocale, UkrainianLocale, BelarusianLocale, PolishLocale, CzechLocale, GermanLocale,
    FrenchLocale, ItalianLocale, SpanishLocale, PortugueseLocale, DutchLocale, DanishLocale, SwedishLocale,
    ChineseLocale, HindiLocale, ArabicLocale, BengaliLocale, JapaneseLocale, TurkishLocale, KoreanLocale,
    VietnameseLocale, IndonesianLocale, PersianLocale, UrduLocale, RomanianLocale, HungarianLocale,
    GreekLocale, FinnishLocale, NorwegianLocale, SlovakLocale, BulgarianLocale, SerbianLocale,
    CroatianLocale, LithuanianLocale, LatvianLocale, EstonianLocale, SlovenianLocale, CatalanLocale,
    KazakhLocale, UzbekLocale, AzerbaijaniLocale, GeorgianLocale, ArmenianLocale, KyrgyzLocale,
    TajikLocale, TurkmenLocale];
end;

procedure TLocaleTests.TearDown;
begin
  Chrono.Locale := nil;
end;

procedure TLocaleTests.KeysAreUnique;
var
  Keys: TArray<string>;
  Seen: TDictionary<string, Boolean>;
  Key: string;
begin
  Keys := Chrono.TLocale.Keys;
  Assert.AreEqual(82, Integer(Length(Keys)));
  Seen := TDictionary<string, Boolean>.Create;
  try
    for Key in Keys do
    begin
      Assert.IsFalse(Seen.ContainsKey(Key), Key);
      Seen.Add(Key, True);
    end;
    Assert.IsTrue(Seen.ContainsKey('month.october.genitive'));
    Assert.IsTrue(Seen.ContainsKey('weekday.monday.short'));
    Assert.IsTrue(Seen.ContainsKey('part.millisecond'));
    Assert.IsTrue(Seen.ContainsKey('error.date-range'));
  finally
    Seen.Free;
  end;
end;

procedure TLocaleTests.EnglishTexts;
var
  English: Chrono.TLocale;
begin
  English := Chrono.TLocale.English;
  Assert.AreEqual('October', English.MonthName(10));
  Assert.AreEqual('October', English.GenitiveMonthName(10));
  Assert.AreEqual('Oct', English.ShortMonthName(10));
  Assert.AreEqual('Monday', English.DayName(2));
  Assert.AreEqual('Mon', English.ShortDayName(2));
  Assert.AreEqual('Year', English.PartName(Chrono.TDatePart.Year));
  Assert.AreEqual('y', English.PartName(Chrono.TDatePart.Year, True));
  Assert.AreEqual('Millisecond', English.PartName(Chrono.TTimePart.Millisecond));
  Assert.AreEqual('ms', English.PartName(Chrono.TTimePart.Millisecond, True));
  Assert.AreEqual('Date is outside the range 0001-01-01..9999-12-31', English.ErrorText(Chrono.TLocale.TError.DateRange));
end;

procedure TLocaleTests.SystemFollowsFormatSettings;
var
  Saved: string;
begin
  Assert.IsTrue(Chrono.Locale = Chrono.TLocale.System, 'the default locale');
  Saved := FormatSettings.LongMonthNames[10];
  try
    FormatSettings.LongMonthNames[10] := 'Tenth';
    Assert.AreEqual('Tenth', Chrono.October.ToString);
    Assert.AreEqual('Tenth', Chrono.TLocale.System.GenitiveMonthName(10));
    Assert.AreEqual('Tenth 2026', D(2026, 10, 27).Format('mmmm yyyy'));
    Assert.AreEqual('27 Tenth', D(2026, 10, 27).Format('d mmmm'));
  finally
    FormatSettings.LongMonthNames[10] := Saved;
  end;
end;

procedure TLocaleTests.LookupFallsBackToBase;
var
  Locale: Chrono.TLocale;
begin
  Locale := Chrono.TLocale.Create('xx', nil,
    function(Key: string): string
    begin
      if Key = 'month.january' then
        Result := 'Primo'
      else
        Result := '';
    end);
  try
    Assert.AreEqual('xx', Locale.Name);
    Assert.AreEqual('Primo', Locale.MonthName(1));
    Assert.AreEqual('February', Locale.MonthName(2), 'nil Base is English');
    Assert.AreEqual(81, Integer(Length(Locale.MissingKeys)));
    Assert.AreEqual('month.february', Locale.MissingKeys[0]);
  finally
    Locale.Free;
  end;

  Locale := Chrono.TLocale.Create('ru-xx', RussianLocale, nil);
  try
    Assert.AreEqual('Февраль', Locale.MonthName(2), 'a missing text comes from Base');
  finally
    Locale.Free;
  end;
end;

procedure TLocaleTests.ErrorWithOtherArgumentsFallsBack;
var
  Locale: Chrono.TLocale;
begin
  Locale := Chrono.TLocale.Create('xx', nil,
    function(Key: string): string
    begin
      if Key = 'error.invalid-year' then
        Result := 'Bad year %s'
      else if Key = 'error.invalid-date' then
        Result := 'Day %2:d, month %1:d, year %0:d'
      else if Key = 'error.date-range' then
        Result := 'Out of range, 100%%'
      else
        Result := '';
    end);
  try
    Assert.AreEqual(Chrono.TLocale.English.ErrorText(Chrono.TLocale.TError.InvalidYear),
      Locale.ErrorText(Chrono.TLocale.TError.InvalidYear), '%s instead of three %d');
    Assert.AreEqual('Day %2:d, month %1:d, year %0:d', Locale.ErrorText(Chrono.TLocale.TError.InvalidDate),
      'the same arguments in another order');
    Assert.AreEqual('Out of range, 100%%', Locale.ErrorText(Chrono.TLocale.TError.DateRange), '%% is not an argument');
    Assert.Contains(',' + string.Join(',', Locale.MissingKeys) + ',', ',error.invalid-year,', 'a rejected text is missing');
    Assert.DoesNotContain(',' + string.Join(',', Locale.MissingKeys) + ',', ',error.invalid-date,');
  finally
    Locale.Free;
  end;
end;

procedure TLocaleTests.EveryLanguageCoversEveryKey;
var
  Locale: Chrono.TLocale;
begin
  // A forgotten or misspelt key, or an error message with other Format arguments, would
  // silently be English. Comparing with the English texts cannot tell: German "Minute" and
  // "Jan", "ms" everywhere are the same.
  for Locale in Languages do
    Assert.AreEqual('', string.Join(', ', Locale.MissingKeys), Locale.Name);
end;

procedure TLocaleTests.NamesParseBackInEveryLanguage;
var
  Locale: Chrono.TLocale;
  Month: Chrono.TMonthNum;
  Day: Chrono.TWeekdayNum;
  Weekday: Chrono.TWeekday;
  Name: string;
begin
  // Parsing takes the first month or weekday with a matching name, in any case: a short name
  // equal to a name of another month would parse to the wrong one.
  for Locale in Languages do
  begin
    Chrono.Locale := Locale;
    for Month := Low(Chrono.TMonthNum) to High(Chrono.TMonthNum) do
      for Name in [Locale.MonthName(Month), Locale.GenitiveMonthName(Month), Locale.ShortMonthName(Month)] do
        Assert.AreEqual(Integer(Month), Integer(Word(Chrono.TMonth(Name))), Locale.Name + ' ' + Name);
    for Day := Low(Chrono.TWeekdayNum) to High(Chrono.TWeekdayNum) do
      for Name in [Locale.DayName(Day), Locale.ShortDayName(Day)] do
      begin
        Assert.IsTrue(Weekday.TryParse(Name), Locale.Name + ' ' + Name);
        Assert.AreEqual(Integer(Day), WD(Weekday), Locale.Name + ' ' + Name);
      end;
  end;
end;

procedure TLocaleTests.LanguageSamples;
const
  // The name of the locale; 2026-10-27 as "d mmmm yyyy" and as "mmmm yyyy"; TPeriod 1, 3, 10.
  Samples: array[0..45, 0..3] of string = (
    ('ru', '27 октября 2026', 'Октябрь 2026', '1г 3мес 10дн'),
    ('uk', '27 жовтня 2026', 'жовтень 2026', '1р 3міс 10дн'),
    ('be', '27 кастрычніка 2026', 'кастрычнік 2026', '1г 3мес 10дз'),
    ('pl', '27 października 2026', 'październik 2026', '1r 3mies 10dz'),
    ('cs', '27 října 2026', 'říjen 2026', '1r 3měs 10d'),
    ('de', '27 Oktober 2026', 'Oktober 2026', '1J 3M 10T'),
    ('fr', '27 octobre 2026', 'octobre 2026', '1a 3mois 10j'),
    ('it', '27 ottobre 2026', 'ottobre 2026', '1a 3m 10g'),
    ('es', '27 octubre 2026', 'octubre 2026', '1a 3m 10d'),
    ('pt', '27 outubro 2026', 'outubro 2026', '1a 3m 10d'),
    ('nl', '27 oktober 2026', 'oktober 2026', '1j 3mnd 10d'),
    ('da', '27 oktober 2026', 'oktober 2026', '1år 3md 10d'),
    ('sv', '27 oktober 2026', 'oktober 2026', '1år 3mån 10d'),
    ('zh', '27 十月 2026', '十月 2026', '1年 3个月 10天'),
    ('hi', '27 अक्तूबर 2026', 'अक्तूबर 2026', '1वर्ष 3माह 10दिन'),
    ('ar', '27 أكتوبر 2026', 'أكتوبر 2026', '1سنة 3شهر 10يوم'),
    ('bn', '27 অক্টোবর 2026', 'অক্টোবর 2026', '1বছর 3মাস 10দিন'),
    ('ja', '27 10月 2026', '10月 2026', '1年 3か月 10日'),
    ('tr', '27 Ekim 2026', 'Ekim 2026', '1yıl 3ay 10gün'),
    ('ko', '27 10월 2026', '10월 2026', '1년 3개월 10일'),
    ('vi', '27 Tháng Mười 2026', 'Tháng Mười 2026', '1năm 3tháng 10ngày'),
    ('id', '27 Oktober 2026', 'Oktober 2026', '1thn 3bln 10hr'),
    ('fa', '27 اکتبر 2026', 'اکتبر 2026', '1سال 3ماه 10روز'),
    ('ur', '27 اکتوبر 2026', 'اکتوبر 2026', '1سال 3ماہ 10دن'),
    ('ro', '27 octombrie 2026', 'octombrie 2026', '1a 3l 10z'),
    ('hu', '27 október 2026', 'október 2026', '1é 3hó 10n'),
    ('el', '27 Οκτωβρίου 2026', 'Οκτώβριος 2026', '1έτ 3μήν 10ημ'),
    ('fi', '27 lokakuuta 2026', 'lokakuu 2026', '1v 3kk 10pv'),
    ('nb', '27 oktober 2026', 'oktober 2026', '1år 3md 10d'),
    ('sk', '27 októbra 2026', 'október 2026', '1r 3mes 10d'),
    ('bg', '27 октомври 2026', 'октомври 2026', '1г 3мес 10д'),
    ('sr', '27 октобар 2026', 'октобар 2026', '1г 3мес 10д'),
    ('hr', '27 listopada 2026', 'listopad 2026', '1g 3mj 10d'),
    ('lt', '27 spalio 2026', 'spalis 2026', '1m 3mėn 10d'),
    ('lv', '27 oktobris 2026', 'oktobris 2026', '1g 3mēn 10d'),
    ('et', '27 oktoober 2026', 'oktoober 2026', '1a 3k 10p'),
    ('sl', '27 oktober 2026', 'oktober 2026', '1l 3mes 10d'),
    ('ca', '27 d’octubre 2026', 'octubre 2026', '1a 3m 10d'),
    ('kk', '27 қазан 2026', 'Қазан 2026', '1ж 3ай 10күн'),
    ('uz', '27 oktabr 2026', 'Oktabr 2026', '1yil 3oy 10kun'),
    ('az', '27 oktyabr 2026', 'oktyabr 2026', '1il 3ay 10gün'),
    ('ka', '27 ოქტომბერი 2026', 'ოქტომბერი 2026', '1წ 3თვ 10დღ'),
    ('hy', '27 հոկտեմբերի 2026', 'Հոկտեմբեր 2026', '1տ 3ամս 10օր'),
    ('ky', '27 октябрь 2026', 'Октябрь 2026', '1ж 3ай 10күн'),
    ('tg', '27 октябр 2026', 'октябр 2026', '1с 3моҳ 10рӯз'),
    ('tk', '27 oktýabr 2026', 'Oktýabr 2026', '1ý 3aý 10g')
  );
var
  Locales: TArray<Chrono.TLocale>;
  I: Integer;
begin
  Locales := Languages;
  Assert.AreEqual(Integer(Length(Samples)), Integer(Length(Locales)));
  for I := 0 to High(Locales) do
  begin
    Chrono.Locale := Locales[I];
    Assert.AreEqual(Samples[I, 0], Locales[I].Name);
    Assert.AreEqual(Samples[I, 1], D(2026, 10, 27).Format('d mmmm yyyy'), Samples[I, 0]);
    Assert.AreEqual(Samples[I, 2], D(2026, 10, 27).Format('mmmm yyyy'), Samples[I, 0]);
    Assert.AreEqual(Samples[I, 3], Chrono.TPeriod.Create(1, 3, 10).ToString, Samples[I, 0]);
  end;
end;

procedure TLocaleTests.LocaleNamesParameterlessMethods;
begin
  Chrono.Locale := RussianLocale;
  Assert.AreEqual('ru', Chrono.Locale.Name);
  Assert.AreEqual('Октябрь', Chrono.October.ToString);
  Assert.AreEqual('окт', Chrono.October.ToString(True));
  Assert.AreEqual('Октябрь', string(Chrono.October));
  Assert.AreEqual('понедельник', Chrono.Monday.LongName);
  Assert.AreEqual('понедельник', Chrono.Monday.ToString);
  Assert.AreEqual('Пн', Chrono.Monday.ShortName);
  Assert.AreEqual('Год', Chrono.TDatePart.Year.GetName);
  Assert.AreEqual('дн', Chrono.TDatePart.Day.GetShortName);
  Assert.AreEqual('мин', Chrono.TTimePart.Minute.GetShortName);
  Assert.AreEqual('1г 3мес 10дн', Chrono.TPeriod.Create(1, 3, 10).ToString);
  Assert.AreEqual('Октябрь 2026', Chrono.TMonthOfYear.Create(2026, Chrono.October).ToString);

  Chrono.Locale := Chrono.TLocale.English;
  Assert.AreEqual('October', Chrono.October.ToString);
  Assert.AreEqual('1y 3m 10d', Chrono.TPeriod.Create(1, 3, 10).ToString);
end;

procedure TLocaleTests.FormatSettingsOverloadsKeepTheirNames;
var
  Invariant: TFormatSettings;
begin
  Chrono.Locale := RussianLocale;
  Invariant := TFormatSettings.Invariant;
  Assert.AreEqual('October', Chrono.October.ToString(Invariant));
  Assert.AreEqual('Monday', Chrono.Monday.LongName(Invariant));
  Assert.AreEqual('27 October 2026', D(2026, 10, 27).Format('d mmmm yyyy', Invariant));
end;

procedure TLocaleTests.ParsingUsesLocale;
var
  Day: Chrono.TWeekday;
begin
  Chrono.Locale := RussianLocale;
  Assert.AreEqual(10, Integer(Word(Chrono.TMonth('Октябрь'))));
  Assert.AreEqual(10, Integer(Word(Chrono.TMonth('октября'))), 'genitive');
  Assert.AreEqual(10, Integer(Word(Chrono.TMonth('ОКТ'))), 'short, any case');
  Assert.IsTrue(Day.TryParse('пн'));
  Assert.AreEqual(WD(Chrono.Monday), WD(Day));
  Day.Parse('Пятница');
  Assert.AreEqual(WD(Chrono.Friday), WD(Day));
  Assert.IsFalse(Day.TryParse('Monday'), 'English names are not Russian');
  Assert.AreEqual('Неверное название месяца "Smarch"', ConvertErrorMessage(
    procedure
    var
      Month: Chrono.TMonth;
    begin
      Month := Chrono.TMonth('Smarch');
    end));
end;

procedure TLocaleTests.ErrorsUseLocale;
begin
  Chrono.Locale := RussianLocale;
  Assert.AreEqual('Неверная дата: год 2024, месяц 2, день 30', ConvertErrorMessage(
    procedure
    var
      Date: Chrono.TDate;
    begin
      Date := D(2024, 2, 30);
    end));
  Assert.AreEqual('Дата вне диапазона 0001-01-01..9999-12-31', ConvertErrorMessage(
    procedure
    var
      Date: Chrono.TDate;
    begin
      Date := D(9999, 12, 31) + 1;
    end));

  Chrono.Locale := Chrono.TLocale.English;
  Assert.AreEqual('Invalid date: year 2024, month 2, day 30', ConvertErrorMessage(
    procedure
    var
      Date: Chrono.TDate;
    begin
      Date := D(2024, 2, 30);
    end));
end;

procedure TLocaleTests.GenitiveAfterDayNumber;
var
  Date: Chrono.TDate;
begin
  Chrono.Locale := RussianLocale;
  Date := D(2026, 10, 27);
  Assert.AreEqual('27 октября 2026', Date.Format('d mmmm yyyy'));
  Assert.AreEqual('вторник, 27 октября', Date.Format('dddd, d mmmm'));
  Assert.AreEqual('Октябрь 2026', Date.Format('mmmm yyyy'), 'no day number - nominative');
  Assert.AreEqual('вторник, Октябрь', Date.Format('dddd, mmmm'), 'a weekday name is not a day number');
  Assert.AreEqual('d Октябрь', Date.Format('"d" mmmm'), 'quoted text is not a day number');
  Assert.AreEqual('27 окт', Date.Format('d mmm'));
  Assert.AreEqual('27 октября 2026 10:05',
    Chrono.TDateTime.Create(Date, T(10, 5, 0)).Format('d mmmm yyyy hh:nn'));
end;

procedure TLocaleTests.GenitiveInDefaultFormats;
var
  Saved: TFormatSettings;
  Date: Chrono.TDate;
begin
  Chrono.Locale := RussianLocale;
  Date := D(2026, 10, 27);
  Saved := FormatSettings;
  try
    FormatSettings.ShortDateFormat := 'd mmmm yyyy';
    FormatSettings.LongDateFormat := 'dddd, d mmmm yyyy';
    Assert.AreEqual('27 октября 2026', Date.ToString);
    Assert.AreEqual('вторник, 27 октября 2026', Date.Format('dddddd'));
    Assert.AreEqual('27 октября 2026', Chrono.TDateTime.Create(Date, Chrono.TTime.Zero).ToString);
  finally
    FormatSettings := Saved;
  end;
end;

procedure TLocaleTests.NilAndFreedLocaleRestoreSystem;
var
  Locale: Chrono.TLocale;
begin
  Chrono.Locale := RussianLocale;
  Chrono.Locale := nil;
  Assert.IsTrue(Chrono.Locale = Chrono.TLocale.System);

  Locale := Chrono.TLocale.Create('tmp', nil, nil);
  Chrono.Locale := Locale;
  Locale.Free;
  Assert.IsTrue(Chrono.Locale = Chrono.TLocale.System, 'freeing the current locale');
end;

initialization
  TDUnitX.RegisterTestFixture(TDateTests);
  TDUnitX.RegisterTestFixture(TWeekdayTests);
  TDUnitX.RegisterTestFixture(TPeriodTests);
  TDUnitX.RegisterTestFixture(TDurationTests);
  TDUnitX.RegisterTestFixture(TTimeTests);
  TDUnitX.RegisterTestFixture(TSystemDateTimeConversionTests);
  TDUnitX.RegisterTestFixture(TDateTimeTests);
  TDUnitX.RegisterTestFixture(TCalendarUnitTests);
  TDUnitX.RegisterTestFixture(TTimeZoneTests);
  TDUnitX.RegisterTestFixture(TBasicCalendarTests);
  TDUnitX.RegisterTestFixture(TLocaleTests);

end.
