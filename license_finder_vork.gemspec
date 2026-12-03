# frozen_string_literal: true

version = File.read(File.expand_path('VERSION', __dir__)).strip

Gem::Specification.new do |s|
  s.required_ruby_version = '>= 3.3.14'
  s.name        = 'license_finder_vork'
  s.version     = version

  s.authors = [
    'Ryan Collins',
    'Daniil Kouznetsov',
    'Andy Shen',
    'Shane Lattanzio',
    'Li Sheng Tai',
    'Vlad vassilovski',
    'Jacob Maine',
    'Matthew Kane Parker',
    'Ian Lesperance',
    'David Edwards',
    'Paul Meskers',
    'Brent Wheeldon',
    'Trevor John',
    'David Tengdin',
    'William Ramsey',
    'David Dening',
    'Geoff Pleiss',
    'Mike Chinigo',
    'Mike Dalessio',
    'Jeff Jun'
  ]

  s.email       = ['labs-commoncode@pivotal.io']
  s.homepage    = 'https://github.com/FistOfTheNorthStar/licence_finder_vork'
  s.summary     = "Maintained fork of license_finder. Audit the OSS licenses of your application's dependencies."
  s.metadata    = {
    'source_code_uri' => 'https://github.com/FistOfTheNorthStar/licence_finder_vork',
    'changelog_uri' => 'https://github.com/FistOfTheNorthStar/licence_finder_vork/blob/master/CHANGELOG.md',
    'bug_tracker_uri' => 'https://github.com/FistOfTheNorthStar/licence_finder_vork/issues'
  }

  s.description = <<-DESCRIPTION
    LicenseFinder works with your package managers to find
    dependencies, detect the licenses of the packages in them, compare
    those licenses against a user-defined list of permitted licenses,
    and give you an actionable exception report.
  DESCRIPTION

  s.license = 'MIT'

  s.add_dependency 'bundler', '>= 2.2.33'
  s.add_dependency 'csv', '~> 3.2'
  s.add_dependency 'logger', '~> 1.6'
  s.add_dependency 'rexml', '~> 3.4', '>= 3.4.2'
  s.add_dependency 'rubyzip', '~> 3.7', '>= 3.7.1'
  s.add_dependency 'thor', '~> 1.2'
  s.add_dependency 'with_env', '1.1.0'
  s.add_dependency 'xml-simple', '~> 1.1.9'

  s.add_development_dependency 'capybara', '~> 3.40'
  s.add_development_dependency 'fakefs', '~> 3.2'
  s.add_development_dependency 'nokogiri', '~> 1.19', '>= 1.19.5'
  s.add_development_dependency 'pry', '>= 0.15', '< 1'
  s.add_development_dependency 'rake', '~> 13.2'
  s.add_development_dependency 'rspec', '~> 3.13'
  s.add_development_dependency 'rspec-its', '~> 2.0'
  s.add_development_dependency 'rubocop', '~> 1.90'
  s.add_development_dependency 'rubocop-performance', '~> 1.26'
  s.add_development_dependency 'webmock', '>= 3.26', '< 5'

  # Transitive development dependencies, listed only to rule out versions with known vulnerabilities
  s.add_development_dependency 'addressable', '~> 2.9', '>= 2.9.1'
  s.add_development_dependency 'rack', '~> 3.2', '>= 3.2.8'

  s.files         = `git ls-files`.split("\n").reject { |f| f.start_with?('spec', 'features') }
  s.executables   = `git ls-files -- bin/*`.split("\n").map { |f| File.basename(f) }
end
