require 'helper'

class TestSayWhen < TestCase

  def setup
    # Wed Aug 16 14:00:00 UTC 2006
    @now = Time.local(2006, 8, 16, 14, 0, 0, 0)
  end

  def test_pre_normalize
    assert_equal SayWhen::Parser.new.pre_normalize('12:55 pm'), SayWhen::Parser.new.pre_normalize('12.55 pm')
  end

  def test_pre_normalize_numerized_string
    string = 'two and a half years'
    assert_equal Numerizer.numerize(string), SayWhen::Parser.new.pre_normalize(string)
  end

  def test_post_normalize_am_pm_aliases
    # affect wanted patterns

    tokens = [SayWhen::Token.new("5:00"), SayWhen::Token.new("morning")]
    tokens[0].tag(SayWhen::RepeaterTime.new("5:00"))
    tokens[1].tag(SayWhen::RepeaterDayPortion.new(:morning))

    assert_equal :morning, tokens[1].tags[0].type

    tokens = SayWhen::Handlers.dealias_and_disambiguate_times(tokens, {})

    assert_equal :am, tokens[1].tags[0].type
    assert_equal 2, tokens.size

    # don't affect unwanted patterns

    tokens = [SayWhen::Token.new("friday"), SayWhen::Token.new("morning")]
    tokens[0].tag(SayWhen::RepeaterDayName.new(:friday))
    tokens[1].tag(SayWhen::RepeaterDayPortion.new(:morning))

    assert_equal :morning, tokens[1].tags[0].type

    tokens = SayWhen::Handlers.dealias_and_disambiguate_times(tokens, {})

    assert_equal :morning, tokens[1].tags[0].type
    assert_equal 2, tokens.size
  end

  def test_guess
    span = SayWhen::Span.new(Time.local(2006, 8, 16, 0), Time.local(2006, 8, 17, 0))
    assert_equal Time.local(2006, 8, 16, 12), SayWhen::Parser.new.guess(span)

    span = SayWhen::Span.new(Time.local(2006, 8, 16, 0), Time.local(2006, 8, 17, 0, 0, 1))
    assert_equal Time.local(2006, 8, 16, 12), SayWhen::Parser.new.guess(span)

    span = SayWhen::Span.new(Time.local(2006, 11), Time.local(2006, 12))
    assert_equal Time.local(2006, 11, 16), SayWhen::Parser.new.guess(span)
  end

  def test_endian_definitions
    # middle, little
    endians = [
      SayWhen::Handler.new([:scalar_month, [:separator_slash, :separator_dash], :scalar_day, [:separator_slash, :separator_dash], :scalar_year, :separator_at?, 'time?'], :handle_sm_sd_sy),
      SayWhen::Handler.new([:scalar_month, [:separator_slash, :separator_dash], :scalar_day, :separator_at?, 'time?'], :handle_sm_sd),
      SayWhen::Handler.new([:scalar_day, [:separator_slash, :separator_dash], :scalar_month, :separator_at?, 'time?'], :handle_sd_sm),
      SayWhen::Handler.new([:scalar_day, [:separator_slash, :separator_dash], :scalar_month, [:separator_slash, :separator_dash], :scalar_year, :separator_at?, 'time?'], :handle_sd_sm_sy),
      SayWhen::Handler.new([:scalar_day, :repeater_month_name, :scalar_year, :separator_at?, 'time?'], :handle_sd_rmn_sy)
    ]

    assert_equal endians, SayWhen::SpanDictionary.new.definitions[:endian]

    defs = SayWhen::SpanDictionary.new(:endian_precedence => :little).definitions
    assert_equal endians.reverse, defs[:endian]

    defs = SayWhen::SpanDictionary.new(:endian_precedence => [:little, :middle]).definitions
    assert_equal endians.reverse, defs[:endian]

    assert_raises(ArgumentError) do
      SayWhen::SpanDictionary.new(:endian_precedence => :invalid).definitions
    end
  end

  def test_debug
    require 'stringio'
    $stdout = StringIO.new
    SayWhen.debug = true

    SayWhen.parse 'now'
    assert $stdout.string.include?('this(grabber-this)')
  ensure
    $stdout = STDOUT
    SayWhen.debug = false
  end

  # SayWhen.construct

  def test_normal
    assert_equal Time.local(2006, 1, 2, 0, 0, 0), SayWhen.construct(2006, 1, 2, 0, 0, 0)
    assert_equal Time.local(2006, 1, 2, 3, 0, 0), SayWhen.construct(2006, 1, 2, 3, 0, 0)
    assert_equal Time.local(2006, 1, 2, 3, 4, 0), SayWhen.construct(2006, 1, 2, 3, 4, 0)
    assert_equal Time.local(2006, 1, 2, 3, 4, 5), SayWhen.construct(2006, 1, 2, 3, 4, 5)
  end

  def test_second_overflow
    assert_equal Time.local(2006, 1, 1, 0, 1, 30), SayWhen.construct(2006, 1, 1, 0, 0, 90)
    assert_equal Time.local(2006, 1, 1, 0, 5, 0), SayWhen.construct(2006, 1, 1, 0, 0, 300)
  end

  def test_minute_overflow
    assert_equal Time.local(2006, 1, 1, 1, 30), SayWhen.construct(2006, 1, 1, 0, 90)
    assert_equal Time.local(2006, 1, 1, 5), SayWhen.construct(2006, 1, 1, 0, 300)
  end

  def test_hour_overflow
    assert_equal Time.local(2006, 1, 2, 12), SayWhen.construct(2006, 1, 1, 36)
    assert_equal Time.local(2006, 1, 7), SayWhen.construct(2006, 1, 1, 144)
  end

  def test_day_overflow
    assert_equal Time.local(2006, 2, 1), SayWhen.construct(2006, 1, 32)
    assert_equal Time.local(2006, 3, 5), SayWhen.construct(2006, 2, 33)
    assert_equal Time.local(2004, 3, 4), SayWhen.construct(2004, 2, 33)
    assert_equal Time.local(2000, 3, 4), SayWhen.construct(2000, 2, 33)

    assert_raises(RuntimeError) do
      SayWhen.construct(2006, 1, 57)
    end
  end

  def test_month_overflow
    assert_equal Time.local(2006, 1), SayWhen.construct(2005, 13)
    assert_equal Time.local(2005, 12), SayWhen.construct(2000, 72)
  end

  def test_time
    org = SayWhen.time_class
    begin
      SayWhen.time_class = ::Time
      assert_equal ::Time.new(2013, 8, 27, 20, 30, 40, '+05:30'), SayWhen.construct(2013, 8, 27, 20, 30, 40, '+05:30')
      assert_equal ::Time.new(2013, 8, 27, 20, 30, 40, '-08:00'), SayWhen.construct(2013, 8, 27, 20, 30, 40, -28800)
    ensure
      SayWhen.time_class = org
    end
  end

  def test_date
    org = SayWhen.time_class
    begin
      SayWhen.time_class = ::Date
      assert_equal Date.new(2013, 8, 27), SayWhen.construct(2013, 8, 27)
    ensure
      SayWhen.time_class = org
    end
  end

  def test_datetime
    org = SayWhen.time_class
    begin
      SayWhen.time_class = ::DateTime
      assert_equal DateTime.new(2013, 8, 27, 20, 30, 40, '+05:30'), SayWhen.construct(2013, 8, 27, 20, 30, 40, '+05:30')
      assert_equal DateTime.new(2013, 8, 27, 20, 30, 40, '-08:00'), SayWhen.construct(2013, 8, 27, 20, 30, 40, -28800)
    ensure
      SayWhen.time_class = org
    end
  end

  def test_valid_options
    options = {
      :context => :future,
      :now => nil,
      :hours24 => nil,
      :week_start => :sunday,
      :guess => true,
      :ambiguous_time_range => 6,
      :endian_precedence    => [:middle, :little],
      :ambiguous_year_future_bias => 50
    }
    refute_nil SayWhen.parse('now', options)
  end

  def test_invalid_options
    assert_raises(ArgumentError) { SayWhen.parse('now', foo: 'boo') }
    assert_raises(ArgumentError) { SayWhen.parse('now', time_class: Time) }
  end

  def test_activesupport
=begin
    # ActiveSupport needs MiniTest '~> 4.2' which conflicts with '~> 5.0'
    require 'active_support/time'
    org = SayWhen.time_class
    org_zone = ::Time.zone
    begin
      ::Time.zone = "Tokyo"
      SayWhen.time_class = ::Time.zone
      assert_equal Time.new(2013, 8, 27, 20, 30, 40, '+09:00'), SayWhen.construct(2013, 8, 27, 20, 30, 40)
      ::Time.zone = "Indiana (East)"
      SayWhen.time_class = ::Time.zone
      assert_equal Time.new(2013, 8, 27, 20, 30, 40, -14400), SayWhen.construct(2013, 8, 27, 20, 30, 40)
    ensure
      SayWhen.time_class = org
      ::Time.zone = org_zone
    end
=end
  end
end
