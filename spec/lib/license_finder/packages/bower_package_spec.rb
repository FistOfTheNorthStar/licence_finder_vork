# frozen_string_literal: true

require 'spec_helper'

module LicenseFinder
  describe BowerPackage do
    let(:bower_module) { { pkgMeta: { name: 'a package', version: '1.1.1' } } }
    subject { described_class.new(JSON.parse(bower_module.to_json)) }

    before do
      stub_request(:get, 'https://registry.bower.io/packages/a+package')
        .to_return(status: 200, body: { url: 'https://github.com/owner/package' }.to_json, headers: {})
    end

    its(:package_url) { should == 'https://github.com/owner/package' }

    context 'when the registry lookup fails' do
      let(:registry) { stub_request(:get, 'https://registry.bower.io/packages/a+package') }

      it 'has no package url if the package is not found' do
        registry.to_return(status: 404)
        expect(subject.package_url).to be_nil
      end

      it 'has no package url if the response is not JSON' do
        registry.to_return(status: 200, body: '<html>')
        expect(subject.package_url).to be_nil
      end

      [SocketError, Errno::ECONNREFUSED, Net::OpenTimeout, OpenSSL::SSL::SSLError].each do |error|
        it "has no package url after #{error}" do
          registry.to_raise(error)
          expect(subject.package_url).to be_nil
        end
      end
    end
  end
end
