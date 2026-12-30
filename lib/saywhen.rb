require 'time'
require 'date'
require 'numerizer'

require 'saywhen/version'

require 'saywhen/parser'
require 'saywhen/date'
require 'saywhen/time'

require 'saywhen/handler'
require 'saywhen/handlers'
require 'saywhen/mini_date'
require 'saywhen/span'
require 'saywhen/token'
require 'saywhen/tokenizer'
require 'saywhen/season'

require 'saywhen/tag'
require 'saywhen/tags/grabber'
require 'saywhen/tags/ordinal'
require 'saywhen/tags/pointer'
require 'saywhen/tags/scalar'
require 'saywhen/tags/separator'
require 'saywhen/tags/sign'
require 'saywhen/tags/time_zone'

require 'saywhen/tags/repeater'
require 'saywhen/repeaters/repeater_year'
require 'saywhen/repeaters/repeater_quarter'
require 'saywhen/repeaters/repeater_quarter_name'
require 'saywhen/repeaters/repeater_season'
require 'saywhen/repeaters/repeater_season_name'
require 'saywhen/repeaters/repeater_month'
require 'saywhen/repeaters/repeater_month_name'
require 'saywhen/repeaters/repeater_fortnight'
require 'saywhen/repeaters/repeater_week'
require 'saywhen/repeaters/repeater_weekend'
require 'saywhen/repeaters/repeater_weekday'
require 'saywhen/repeaters/repeater_day'
require 'saywhen/repeaters/repeater_day_name'
require 'saywhen/repeaters/repeater_day_portion'
require 'saywhen/repeaters/repeater_hour'
require 'saywhen/repeaters/repeater_minute'
require 'saywhen/repeaters/repeater_second'
require 'saywhen/repeaters/repeater_time'

# Parse natural language dates and times into Time or SayWhen::Span objects.
#
# Examples:
#
#   require 'saywhen'
#
#   Time.now   #=> Sun Aug 27 23:18:25 PDT 2006
#
#   SayWhen.parse('tomorrow')
#     #=> Mon Aug 28 12:00:00 PDT 2006
#
#   SayWhen.parse('monday', :context => :past)
#     #=> Mon Aug 21 12:00:00 PDT 2006
module SayWhen

  class << self

    # Returns true when debug mode is enabled.
    attr_accessor :debug

    # Examples:
    #
    #   require 'saywhen'
    #   require 'active_support/time'
    #
    #   Time.zone = 'UTC'
    #   SayWhen.time_class = Time.zone
    #   SayWhen.parse('June 15 2006 at 5:54 AM')
    #     # => Thu, 15 Jun 2006 05:45:00 UTC +00:00
    #
    # Returns The Time class SayWhen uses internally.
    attr_accessor :time_class
  end

  self.debug = false
  self.time_class = ::Time


  # Parses a string containing a natural language date or time.
  #
  # If the parser can find a date or time, either a Time or SayWhen::Span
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
    if SayWhen.time_class.name == 'Date'
      SayWhen.time_class.new(year, month, day)
    elsif not SayWhen.time_class.respond_to?(:new) or (RUBY_VERSION.to_f < 1.9 and SayWhen.time_class.name == 'Time')
      SayWhen.time_class.local(year, month, day, hour, minute, second)
    else
      offset = Time::normalize_offset(offset) if SayWhen.time_class.name == 'DateTime'
      SayWhen.time_class.new(year, month, day, hour, minute, second, offset)
    end
  end

end
