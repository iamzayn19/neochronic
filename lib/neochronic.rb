require 'time'
require 'date'
require 'numerizer'

require 'neochronic/version'

require 'neochronic/parser'
require 'neochronic/date'
require 'neochronic/time'

require 'neochronic/handler'
require 'neochronic/handlers'
require 'neochronic/mini_date'
require 'neochronic/span'
require 'neochronic/token'
require 'neochronic/tokenizer'
require 'neochronic/season'

require 'neochronic/tag'
require 'neochronic/tags/grabber'
require 'neochronic/tags/ordinal'
require 'neochronic/tags/pointer'
require 'neochronic/tags/scalar'
require 'neochronic/tags/separator'
require 'neochronic/tags/sign'
require 'neochronic/tags/time_zone'

require 'neochronic/tags/repeater'
require 'neochronic/repeaters/repeater_year'
require 'neochronic/repeaters/repeater_quarter'
require 'neochronic/repeaters/repeater_quarter_name'
require 'neochronic/repeaters/repeater_season'
require 'neochronic/repeaters/repeater_season_name'
require 'neochronic/repeaters/repeater_month'
require 'neochronic/repeaters/repeater_month_name'
require 'neochronic/repeaters/repeater_fortnight'
require 'neochronic/repeaters/repeater_week'
require 'neochronic/repeaters/repeater_weekend'
require 'neochronic/repeaters/repeater_weekday'
require 'neochronic/repeaters/repeater_day'
require 'neochronic/repeaters/repeater_day_name'
require 'neochronic/repeaters/repeater_day_portion'
require 'neochronic/repeaters/repeater_hour'
require 'neochronic/repeaters/repeater_minute'
require 'neochronic/repeaters/repeater_second'
require 'neochronic/repeaters/repeater_time'

# Parse natural language dates and times into Time or NeoChronic::Span objects.
#
# Examples:
#
#   require 'neochronic'
#
#   Time.now   #=> Sun Aug 27 23:18:25 PDT 2006
#
#   NeoChronic.parse('tomorrow')
#     #=> Mon Aug 28 12:00:00 PDT 2006
#
#   NeoChronic.parse('monday', :context => :past)
#     #=> Mon Aug 21 12:00:00 PDT 2006
module NeoChronic

  class << self

    # Returns true when debug mode is enabled.
    attr_accessor :debug

    # Examples:
    #
    #   require 'neochronic'
    #   require 'active_support/time'
    #
    #   Time.zone = 'UTC'
    #   NeoChronic.time_class = Time.zone
    #   NeoChronic.parse('June 15 2006 at 5:54 AM')
    #     # => Thu, 15 Jun 2006 05:45:00 UTC +00:00
    #
    # Returns The Time class NeoChronic uses internally.
    attr_accessor :time_class
  end

  self.debug = false
  self.time_class = ::Time


  # Parses a string containing a natural language date or time.
  #
  # If the parser can find a date or time, either a Time or NeoChronic::Span
  # will be returned (depending on the value of `:guess`). If no
  # date or time can be found, `nil` will be returned.
  #
  # text - The String text to parse.
  # opts - An optional Hash of configuration options passed to Parser::new.
  def self.parse(text, options = {})
    Parser.new(options).parse(text)
  end

  # Move a time by a number of seconds on the clock, so that adding a day gives
  # the same time of day when daylight saving starts or ends in between.
  def self.shift(time, seconds)
    moved = time + seconds
    return moved unless moved.respond_to?(:utc_offset)

    adjusted = moved + (time.utc_offset - moved.utc_offset)
    # Not the same offset: that time of day is skipped by the clock change.
    adjusted.utc_offset == moved.utc_offset ? adjusted : moved
  end

  # Construct a new time object determining possible month overflows
  # and leap years.
  #
  # year   - Integer year.
  # month  - Integer month.
  # day    - Integer day.
  # hour   - Integer hour.
  # minute - Integer minute.
  # second - Integer second.
  #
  # Returns a new Time object constructed from these params.
  def self.construct(year, month = 1, day = 1, hour = 0, minute = 0, second = 0, offset = nil)
    if second >= 60
      minute += second / 60
      second = second % 60
    end

    if minute >= 60
      hour += minute / 60
      minute = minute % 60
    end

    if hour >= 24
      day += hour / 24
      hour = hour % 24
    end

    # determine if there is a day overflow. this is complicated by our crappy calendar
    # system (non-constant number of days per month)
    day <= 56 || raise('day must be no more than 56 (makes month resolution easier)')
    if day > 28 # no month ever has fewer than 28 days, so only do this if necessary
      days_this_month = ::Date.leap?(year) ? Date::MONTH_DAYS_LEAP[month] : Date::MONTH_DAYS[month]
      if day > days_this_month
        month += day / days_this_month
        day = day % days_this_month
      end
    end

    if month > 12
      if month % 12 == 0
        year += (month - 12) / 12
        month = 12
      else
        year += month / 12
        month = month % 12
      end
    end
    if NeoChronic.time_class.name == 'Date'
      NeoChronic.time_class.new(year, month, day)
    elsif not NeoChronic.time_class.respond_to?(:new) or (RUBY_VERSION.to_f < 1.9 and NeoChronic.time_class.name == 'Time')
      NeoChronic.time_class.local(year, month, day, hour, minute, second)
    else
      offset = Time::normalize_offset(offset) if NeoChronic.time_class.name == 'DateTime'
      NeoChronic.time_class.new(year, month, day, hour, minute, second, offset)
    end
  end

end
