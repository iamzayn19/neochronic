require 'helper'

# Bugs reported against Chronic, see HISTORY.md for the issue numbers.
class TestFixes < TestCase
  def setup
    @tz = ENV['TZ']
  end

  def teardown
    ENV['TZ'] = @tz
  end

  def assert_parses(expected, text, now, options = {})
    actual = NeoChronic.parse(text, options.merge(:now => Time.local(*now)))
    assert_equal Time.local(*expected), actual, text
  end

  def test_clocks_go_forward
    ENV['TZ'] = 'America/Chicago' # 13 March 2016, 2am
    assert_parses [2016, 3, 13, 12], 'today at noon', [2016, 3, 13, 14]
    assert_parses [2016, 3, 13, 12], 'today', [2016, 3, 13, 0], :context => :none
    assert_parses [2016, 3, 13, 9], 'yesterday at 9am', [2016, 3, 14, 10]
    assert_parses [2016, 3, 13, 0, 35], '3/13/2016 12:35 AM', [2016, 1, 1]
    assert_parses [2016, 3, 10], '7 days ago at 00:00', [2016, 3, 16, 12]
    assert_parses [2016, 3, 15, 17], '2 weeks from today at 5pm', [2016, 3, 1, 12]
    assert_parses [2016, 3, 11, 12], 'last weekday', [2016, 3, 14, 12]
    assert_parses [2016, 3, 13, 3, 30], '3/13/2016 02:30', [2016, 1, 1] # skipped by the clock
  end

  def test_clocks_go_back
    ENV['TZ'] = 'Europe/London' # 30 October 2016, 2am
    assert_parses [2016, 10, 30, 9], 'yesterday at 9am', [2016, 10, 31, 10]
    assert_parses [2016, 10, 31, 9], 'tomorrow at 9am', [2016, 10, 30, 10]
    assert_parses [2016, 10, 29, 22], 'last night', [2016, 10, 30, 23, 10]
    assert_parses [2016, 3, 27, 0, 30], '27-03-2016 00:30', [2016, 1, 1]
  end

  def test_last_night_on_the_first_of_a_month
    assert_parses [2015, 12, 31, 22], 'last night', [2016, 1, 1, 14]
    assert_parses [2016, 2, 29, 22], 'last night', [2016, 3, 1, 14]
  end

  def test_ordinals_in_a_month
    assert_parses [2027, 1, 1, 12], 'the 1st of next month', [2026, 12, 30, 14]
    assert_parses [2026, 11, 5, 12], '5th of last month', [2026, 12, 30, 14]
    assert_parses [2026, 12, 7, 12], '1st monday this month', [2026, 12, 30, 14]
    assert_parses [2026, 12, 17, 12], '3rd thursday of the month', [2026, 12, 30, 14]
    assert_nil NeoChronic.parse('31st of next month', :now => Time.local(2026, 1, 5))
  end

  def test_formats
    now = [2026, 12, 30, 14]
    assert_parses [2025, 5, 30, 14], '1 year, 7 months ago', now
    assert_parses [2026, 12, 31, 9], '9am tomorrow', now
    assert_parses [2027, 1, 6, 14], 'in a week', now
    assert_parses [2027, 1, 1, 12], 'Jan 1, 12:00 noon', now
    assert_parses [2019, 3, 7, 12], 'Thursday 7 March 2019', now
    assert_parses [2019, 3, 7, 9], 'Thursday 7th March 2019 at 9am', now
    assert_parses [1932, 1, 1, 12], '1/1/32', [1950, 1, 1]
  end

  def test_text_without_a_date
    ['first', 'nineteenth', 'a cat', 'a ', '5th month'].each { |text| assert_nil NeoChronic.parse(text), text }
  end
end
