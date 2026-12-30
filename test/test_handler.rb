require 'helper'

class TestHandler < TestCase

  def setup
    # Wed Aug 16 14:00:00 UTC 2006
    @now = Time.local(2006, 8, 16, 14, 0, 0, 0)
  end

  def definitions
    @definitions ||= SayWhen::SpanDictionary.new.definitions
  end

  def test_handler_class_1
    handler = SayWhen::Handler.new([:repeater], :handler)

    tokens = [SayWhen::Token.new('friday')]
    tokens[0].tag(SayWhen::RepeaterDayName.new(:friday))

    assert handler.match(tokens, definitions)

    tokens << SayWhen::Token.new('afternoon')
    tokens[1].tag(SayWhen::RepeaterDayPortion.new(:afternoon))

    assert !handler.match(tokens, definitions)
  end

  def test_handler_class_2
    handler = SayWhen::Handler.new([:repeater, :repeater?], :handler)

    tokens = [SayWhen::Token.new('friday')]
    tokens[0].tag(SayWhen::RepeaterDayName.new(:friday))

    assert handler.match(tokens, definitions)

    tokens << SayWhen::Token.new('afternoon')
    tokens[1].tag(SayWhen::RepeaterDayPortion.new(:afternoon))

    assert handler.match(tokens, definitions)

    tokens << SayWhen::Token.new('afternoon')
    tokens[2].tag(SayWhen::RepeaterDayPortion.new(:afternoon))

    assert !handler.match(tokens, definitions)
  end

  def test_handler_class_3
    handler = SayWhen::Handler.new([:repeater, 'time?'], :handler)

    tokens = [SayWhen::Token.new('friday')]
    tokens[0].tag(SayWhen::RepeaterDayName.new(:friday))

    assert handler.match(tokens, definitions)

    tokens << SayWhen::Token.new('afternoon')
    tokens[1].tag(SayWhen::RepeaterDayPortion.new(:afternoon))

    assert !handler.match(tokens, definitions)
  end

  def test_handler_class_4
    handler = SayWhen::Handler.new([:repeater_month_name, :scalar_day, 'time?'], :handler)

    tokens = [SayWhen::Token.new('may')]
    tokens[0].tag(SayWhen::RepeaterMonthName.new(:may))

    assert !handler.match(tokens, definitions)

    tokens << SayWhen::Token.new('27')
    tokens[1].tag(SayWhen::ScalarDay.new(27))

    assert handler.match(tokens, definitions)
  end

  def test_handler_class_5
    handler = SayWhen::Handler.new([:repeater, 'time?'], :handler)

    tokens = [SayWhen::Token.new('friday')]
    tokens[0].tag(SayWhen::RepeaterDayName.new(:friday))

    assert handler.match(tokens, definitions)

    tokens << SayWhen::Token.new('5:00')
    tokens[1].tag(SayWhen::RepeaterTime.new('5:00'))

    assert handler.match(tokens, definitions)

    tokens << SayWhen::Token.new('pm')
    tokens[2].tag(SayWhen::RepeaterDayPortion.new(:pm))

    assert handler.match(tokens, definitions)
  end

  def test_handler_class_6
    handler = SayWhen::Handler.new([:scalar, :repeater, :pointer], :handler)

    tokens = [SayWhen::Token.new('3'),
              SayWhen::Token.new('years'),
              SayWhen::Token.new('past')]

    tokens[0].tag(SayWhen::Scalar.new(3))
    tokens[1].tag(SayWhen::RepeaterYear.new(:year))
    tokens[2].tag(SayWhen::Pointer.new(:past))

    assert handler.match(tokens, definitions)
  end

  def test_handler_class_7
    handler = SayWhen::Handler.new([[:separator_on, :separator_at], :scalar], :handler)

    tokens = [SayWhen::Token.new('at'),
              SayWhen::Token.new('14')]

    tokens[0].tag(SayWhen::SeparatorAt.new('at'))
    tokens[1].tag(SayWhen::Scalar.new(14))

    assert handler.match(tokens, definitions)

    tokens = [SayWhen::Token.new('on'),
              SayWhen::Token.new('15')]

    tokens[0].tag(SayWhen::SeparatorOn.new('on'))
    tokens[1].tag(SayWhen::Scalar.new(15))

    assert handler.match(tokens, definitions)
  end

end
