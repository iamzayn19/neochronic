# NeoChronic

Turn text like "next friday 3pm" into a Ruby `Time`.

NeoChronic is a maintained fork of [Chronic](https://github.com/mojombo/chronic), whose last release
was in 2013. The API and options are the same. The bugs below are fixed.

## Install

```
$ gem install neochronic
```

Coming from Chronic, change the gem name and the constant:

```ruby
NeoChronic.parse('tomorrow at 9am')   # was Chronic.parse('tomorrow at 9am')
```

## What's fixed

| Text | Chronic 0.10.2 | NeoChronic |
|---|---|---|
| `today at noon`, on the day clocks go forward | midnight, the next day | noon today |
| `27-03-2016 00:30`, London | 28 March 2016 | 27 March 2016 |
| `yesterday at 9am`, the day after clocks go forward | `nil` | 9am yesterday |
| `last night`, on the 1st of any month | `ArgumentError` | last night |
| `the 1st of next month`, on 30 December 2026 | 1 December 2027 | 1 January 2027 |
| `1 year, 7 months ago` | `NoMethodError` | works |
| `first` | `ArgumentError` | `nil` |
| `a cat` | 1pm | `nil` |
| `9am tomorrow`, `in a week`, `Thursday 7 March 2019` | `nil` | works |

The full list is in [HISTORY.md](HISTORY.md).

## Usage

```ruby
require 'neochronic'

Time.now   #=> Sun Aug 27 23:18:25 PDT 2006

NeoChronic.parse('tomorrow')
  #=> Mon Aug 28 12:00:00 PDT 2006

NeoChronic.parse('monday', :context => :past)
  #=> Mon Aug 21 12:00:00 PDT 2006

NeoChronic.parse('this tuesday 5:00')
  #=> Tue Aug 29 17:00:00 PDT 2006

NeoChronic.parse('this tuesday 5:00', :ambiguous_time_range => :none)
  #=> Tue Aug 29 05:00:00 PDT 2006

NeoChronic.parse('may 27th', :now => Time.local(2000, 1, 1))
  #=> Sat May 27 12:00:00 PDT 2000

NeoChronic.parse('may 27th', :guess => false)
  #=> Sun May 27 00:00:00 PDT 2007..Mon May 28 00:00:00 PDT 2007

NeoChronic.parse('6/4/2012', :endian_precedence => :little)
  #=> Fri Apr 06 00:00:00 PDT 2012

NeoChronic.parse('INVALID DATE')
  #=> nil
```

If the parser can find a date or time, either a Time or NeoChronic::Span
will be returned (depending on the value of `:guess`). If no
date or time can be found, `nil` will be returned.

See `NeoChronic.parse` for detailed usage instructions.

## Examples

NeoChronic can parse a huge variety of date and time formats. Following is a
small sample of strings that will be properly parsed. Parsing is case
insensitive and will handle common abbreviations and misspellings.

#### Simple

* thursday
* november
* summer
* friday 13:00
* mon 2:35
* 4pm
* 10 to 8
* 10 past 2
* half past 2
* 6 in the morning
* friday 1pm
* sat 7 in the evening
* yesterday
* today
* tomorrow
* last week
* next week
* this tuesday
* next month
* last winter
* this morning
* last night
* this second
* yesterday at 4:00
* last friday at 20:00
* last week tuesday
* tomorrow at 6:45pm
* 9am tomorrow
* afternoon yesterday
* thursday last week

#### Complex

* 3 years ago
* a year ago
* 1 year, 7 months ago
* in a week
* 5 months before now
* 7 hours ago
* 7 days from now
* 1 week hence
* in 3 hours
* 1 year ago tomorrow
* 3 months ago saturday at 5:00 pm
* 7 hours before tomorrow at noon
* 3rd wednesday in november
* 3rd month next year
* 1st monday this month
* the 1st of next month
* 3rd thursday this september
* 4th day last week
* fourteenth of june 2010 at eleven o'clock in the evening
* may seventh '97 at three in the morning

#### Specific Dates

* January 5
* 22nd of june
* 5th may 2017
* February twenty first
* dec 25
* may 27th
* October 2006
* oct 06
* jan 3 2010
* february 14, 2004
* february 14th, 2004
* 3 jan 2000
* 17 april 85
* 5/27/1979
* 27/5/1979
* 05/06
* 1979-05-27
* Friday
* 5
* 4:00
* 17:00
* 0800

#### Specific Times (many of the above with an added time)

* January 5 at 7pm
* 22nd of june at 8am
* 1979-05-27 05:00:00
* 03/01/2012 07:25:09.234567
* 2013-08-01T19:30:00.345-07:00
* 2013-08-01T19:30:00.34-07:00
* etc


## Time Zones

NeoChronic allows you to set which Time class to use when constructing times. By
default, the built in Ruby time class creates times in your system's local
time zone. You can set this to something like ActiveSupport's
[TimeZone](http://api.rubyonrails.org/classes/ActiveSupport/TimeZone.html)
class to get full time zone support.

```
>> Time.zone = "UTC"
>> NeoChronic.time_class = Time.zone
>> NeoChronic.parse("June 15 2006 at 5:45 AM")
=> Thu, 15 Jun 2006 05:45:00 UTC +00:00
```

## Limitations

NeoChronic uses Ruby's built in Time class for all time storage and computation.
Because of this, only times that the Time class can handle will be properly
parsed. Parsing for times outside of this range will simply return `nil`.
Support for a wider range of times is planned for a future release.


## Contribute

Bug reports and pull requests are welcome. Include the text, the time it was parsed at and your
time zone. Run the tests in more than one zone:

```
$ bundle exec rake
$ TZ=America/Chicago bundle exec rake
```

## Credits

Chronic was written by Tom Preston-Werner, Lee Jarvis and its
[contributors](https://github.com/mojombo/chronic/graphs/contributors). MIT license, see [LICENSE](LICENSE).
