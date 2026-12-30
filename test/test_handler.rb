require 'helper'

class TestHandler < TestCase

  def setup
    # Wed Aug 16 14:00:00 UTC 2006
    @now = Time.local(2006, 8, 16, 14, 0, 0, 0)
  end

  def definitions
    @definitions ||= NeoChronic::SpanDictionary.new.definitions
  end

  def test_handler_class_1
    handler = NeoChronic::Handler.new([:repeater], :handler)

    tokens = [NeoChronic::Token.new('friday')]
    tokens[0].tag(NeoChronic::RepeaterDayName.new(:friday))

    assert handler.match(tokens, definitions)

    tokens << NeoChronic::Token.new('afternoon')
    tokens[1].tag(NeoChronic::RepeaterDayPortion.new(:afternoon))

    assert !handler.match(tokens, definitions)
  end

  def test_handler_class_2
    handler = NeoChronic::Handler.new([:repeater, :repeater?], :handler)

    tokens = [NeoChronic::Token.new('friday')]
    tokens[0].tag(NeoChronic::RepeaterDayName.new(:friday))

    assert handler.match(tokens, definitions)

    tokens << NeoChronic::Token.new('afternoon')
    tokens[1].tag(NeoChronic::RepeaterDayPortion.new(:afternoon))

    assert handler.match(tokens, definitions)

    tokens << NeoChronic::Token.new('afternoon')
    tokens[2].tag(NeoChronic::RepeaterDayPortion.new(:afternoon))

    assert !handler.match(tokens, definitions)
  end

  def test_handler_class_3
    handler = NeoChronic::Handler.new([:repeater, 'time?'], :handler)

    tokens = [NeoChronic::Token.new('friday')]
    tokens[0].tag(NeoChronic::RepeaterDayName.new(:friday))

    assert handler.match(tokens, definitions)

    tokens << NeoChronic::Token.new('afternoon')
    tokens[1].tag(NeoChronic::RepeaterDayPortion.new(:afternoon))

    assert !handler.match(tokens, definitions)
  end

  def test_handler_class_4
    handler = NeoChronic::Handler.new([:repeater_month_name, :scalar_day, 'time?'], :handler)

    tokens = [NeoChronic::Token.new('may')]
    tokens[0].tag(NeoChronic::RepeaterMonthName.new(:may))

    assert !handler.match(tokens, definitions)

    tokens << NeoChronic::Token.new('27')
    tokens[1].tag(NeoChronic::ScalarDay.new(27))

    assert handler.match(tokens, definitions)
  end

  def test_handler_class_5
    handler = NeoChronic::Handler.new([:repeater, 'time?'], :handler)

    tokens = [NeoChronic::Token.new('friday')]
    tokens[0].tag(NeoChronic::RepeaterDayName.new(:friday))

    assert handler.match(tokens, definitions)

    tokens << NeoChronic::Token.new('5:00')
    tokens[1].tag(NeoChronic::RepeaterTime.new('5:00'))

    assert handler.match(tokens, definitions)

    tokens << NeoChronic::Token.new('pm')
    tokens[2].tag(NeoChronic::RepeaterDayPortion.new(:pm))

    assert handler.match(tokens, definitions)
  end

  def test_handler_class_6
    handler = NeoChronic::Handler.new([:scalar, :repeater, :pointer], :handler)

    tokens = [NeoChronic::Token.new('3'),
              NeoChronic::Token.new('years'),
              NeoChronic::Token.new('past')]

    tokens[0].tag(NeoChronic::Scalar.new(3))
    tokens[1].tag(NeoChronic::RepeaterYear.new(:year))
    tokens[2].tag(NeoChronic::Pointer.new(:past))

    assert handler.match(tokens, definitions)
  end

  def test_handler_class_7
    handler = NeoChronic::Handler.new([[:separator_on, :separator_at], :scalar], :handler)

    tokens = [NeoChronic::Token.new('at'),
              NeoChronic::Token.new('14')]

    tokens[0].tag(NeoChronic::SeparatorAt.new('at'))
    tokens[1].tag(NeoChronic::Scalar.new(14))

    assert handler.match(tokens, definitions)

    tokens = [NeoChronic::Token.new('on'),
              NeoChronic::Token.new('15')]

    tokens[0].tag(NeoChronic::SeparatorOn.new('on'))
    tokens[1].tag(NeoChronic::Scalar.new(15))

    assert handler.match(tokens, definitions)
  end

end
