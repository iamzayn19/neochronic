require 'helper'

class TestMiniDate < TestCase
  def test_valid_month
    assert_raises(ArgumentError){ SayWhen::MiniDate.new(0,12) }
    assert_raises(ArgumentError){ SayWhen::MiniDate.new(13,1) }
  end

  def test_is_between
    m=SayWhen::MiniDate.new(3,2)
    assert m.is_between?(SayWhen::MiniDate.new(2,4), SayWhen::MiniDate.new(4,7))
    assert !m.is_between?(SayWhen::MiniDate.new(1,5), SayWhen::MiniDate.new(2,7))

    #There was a hang if date tested is in december and outside the testing range
    m=SayWhen::MiniDate.new(12,24)
    assert !m.is_between?(SayWhen::MiniDate.new(10,1), SayWhen::MiniDate.new(12,21))
  end

  def test_is_between_short_range
    m=SayWhen::MiniDate.new(5,10)
    assert m.is_between?(SayWhen::MiniDate.new(5,3), SayWhen::MiniDate.new(5,12))
    assert !m.is_between?(SayWhen::MiniDate.new(5,11), SayWhen::MiniDate.new(5,15))
  end

  def test_is_between_wrapping_range
    m=SayWhen::MiniDate.new(1,1)
    assert m.is_between?(SayWhen::MiniDate.new(11,11), SayWhen::MiniDate.new(2,2))
    m=SayWhen::MiniDate.new(12,12)
    assert m.is_between?(SayWhen::MiniDate.new(11,11), SayWhen::MiniDate.new(1,5))
  end

end
