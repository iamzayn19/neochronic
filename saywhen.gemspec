require_relative 'lib/saywhen/version'

Gem::Specification.new do |s|
  s.name = 'saywhen'
  s.version = SayWhen::VERSION
  s.summary = 'Natural language date/time parsing'
  s.description = 'Turns text like "next friday 3pm" into a Time. A maintained fork of Chronic with the same API, ' \
                  'and with its daylight saving bugs and crashes fixed.'
  s.authors = ['Muhammad Zain Ul Abidin']
  s.homepage = 'https://github.com/iamzayn19/saywhen'
  s.license = 'MIT'
  s.required_ruby_version = '>= 3.0'
  s.metadata = {
    'source_code_uri' => s.homepage,
    'changelog_uri' => "#{s.homepage}/blob/main/HISTORY.md",
    'rubygems_mfa_required' => 'true'
  }
  s.files = Dir['lib/**/*.rb'] + %w[README.md HISTORY.md LICENSE]

  s.add_runtime_dependency 'numerizer', '~> 0.2'
end
