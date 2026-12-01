# frozen_string_literal: true

require 'json'
require 'open-uri'
require 'openssl'
require 'socket'
require 'timeout'

module LicenseFinder
  class BowerPackage < Package
    LOOKUP_ERRORS = [
      OpenURI::HTTPError, SocketError, SystemCallError, Timeout::Error,
      EOFError, OpenSSL::SSL::SSLError, JSON::ParserError
    ].freeze

    def initialize(bower_module, options = {})
      spec = bower_module.fetch('pkgMeta', {})

      if spec.empty?
        endpoint = bower_module.fetch('endpoint', {})
        name = endpoint['name']
        version = endpoint['target']
      else
        name = spec['name']
        version = spec['version']
      end

      super(
        name,
        version,
        options.merge(
          summary: spec['description'],
          description: spec['readme'],
          homepage: spec['homepage'],
          spec_licenses: Package.license_names_from_standard_spec(spec),
          install_path: bower_module['canonicalDir'],
          missing: bower_module['missing']
        )
      )
    end

    def package_manager
      'Bower'
    end

    def package_url
      meta = JSON.parse(URI.open("https://registry.bower.io/packages/#{CGI.escape(name)}").read)
      meta['url']
    rescue *LOOKUP_ERRORS
      # The URL is optional, so a failed lookup shouldn't stop the report
      nil
    end
  end
end
