# frozen_string_literal: true

require_relative '../../support/feature_helper'
require_relative '../../../lib/license_finder/version'

describe 'Bundler Dependencies' do
  let(:bundler_developer) { LicenseFinder::TestingDSL::User.new }

  specify 'are shown in reports' do
    LicenseFinder::TestingDSL::BundlerProject.create
    puts 'bundler project created'
    bundler_developer.run_license_finder
    expect(bundler_developer).to be_seeing_something_like /bundler.*MIT/
  end

  specify 'works with vendored bundle' do
    LicenseFinder::TestingDSL::VendorBundlerProject.create
    puts 'bundler project created'
    bundler_developer.run_license_finder
    expect(bundler_developer).to be_seeing_something_like /rake.*MIT/
  end

  specify 'are installed by --prepare, without ignored groups' do
    # Otherwise --prepare would use the Gemfile and Bundler settings of license_finder itself
    ::Bundler.with_unbundled_env do
      ENV['RUBYOPT'] = "-I#{LicenseFinder::TestingDSL::Paths.root}/lib"
      ENV['PATH'] = "#{LicenseFinder::TestingDSL::Paths.root}/bin:#{ENV['PATH']}"
      project = LicenseFinder::TestingDSL::EmptyProject.create
      project.add_to_file('Gemfile', <<~GEMFILE)
        source 'https://rubygems.org'
        gem 'rake', '13.2.1'
        gem 'tilt', group: :dev
        gem 'jwt', group: :test
      GEMFILE
      bundler_developer.execute_command 'license_finder ignored_groups add dev'
      bundler_developer.execute_command 'license_finder ignored_groups add test'
      bundler_developer.execute_command 'license_finder report --prepare --format csv --columns name version install_path licenses'

      expect(bundler_developer).to be_receiving_exit_code(0)
      expect(bundler_developer).to be_seeing_something_like %r{rake,13\.2\.1,.*/lf-bundler-gems-.*/gems/rake-13\.2\.1,MIT}
      expect(bundler_developer).to_not be_seeing_something_like(/^(tilt|jwt),/)
    end
  end

  specify 'works with git dependency running outside of the bundle' do
    # Run license_finder outside any Bundler environment
    ::Bundler.with_unbundled_env do
      # Fake home to avoid polluting real home with git checkout
      ENV['HOME'] = LicenseFinder::TestingDSL::Paths.projects.to_s
      # Make running license_finder pick up the correct implementation
      ENV['RUBYOPT'] = "-I#{LicenseFinder::TestingDSL::Paths.root}/lib"
      # Allow the main executable to be found
      ENV['PATH'] = "#{LicenseFinder::TestingDSL::Paths.root}/bin:#{ENV['PATH']}"
      LicenseFinder::TestingDSL::GitBundlerProject.create
      puts 'bundler project created'
      bundler_developer.run_license_finder
      expect(bundler_developer).to be_seeing_something_like /bundler.*MIT/
    end
  end
end
