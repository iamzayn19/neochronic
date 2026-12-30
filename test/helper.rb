unless defined? SayWhen
  $:.unshift File.expand_path('../../lib', __FILE__)
  require 'saywhen'
end

require 'minitest/autorun'

class TestCase < Minitest::Test
  def self.test(name, &block)
    define_method("test_#{name.gsub(/\W/, '_')}", &block) if block
  end
end
