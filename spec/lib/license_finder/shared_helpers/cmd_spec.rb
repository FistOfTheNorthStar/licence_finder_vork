# frozen_string_literal: true

require 'spec_helper'
require 'rbconfig'
require 'tempfile'

describe LicenseFinder::SharedHelpers::Cmd do
  def stub_timeout(seconds)
    allow(ENV).to receive(:fetch).and_call_original
    allow(ENV).to receive(:fetch).with(described_class::TIMEOUT_ENV, anything).and_return(seconds)
  end

  def ruby_script(source)
    script = Tempfile.new(['cmd_spec', '.rb'])
    script.write(source)
    script.close
    "#{RbConfig.ruby} #{script.path}"
  end

  after { described_class.logger = nil }

  describe '.run' do
    it 'returns the output, the errors and the status of the command' do
      stdout, stderr, status = described_class.run(ruby_script('$stdout.puts "out"; $stderr.puts "err"; exit 3'))

      expect(stdout).to eq("out\n")
      expect(stderr).to eq("err\n")
      expect(status.exitstatus).to eq(3)
    end

    it 'reads output larger than a pipe buffer from both streams' do
      stdout, stderr, status = described_class.run(ruby_script('$stdout.write("o" * 300_000); $stderr.write("e" * 300_000)'))

      expect(stdout.size).to eq(300_000)
      expect(stderr.size).to eq(300_000)
      expect(status).to be_success
    end

    it 'stops a command that takes longer than the limit and names it' do
      stub_timeout('0.2')
      started_at = Process.clock_gettime(Process::CLOCK_MONOTONIC)

      expect { described_class.run('sleep 30') }
        .to raise_error(described_class::TimeoutError, /Command 'sleep 30' did not finish within 0.2 seconds/)
      expect(Process.clock_gettime(Process::CLOCK_MONOTONIC) - started_at).to be < 10
    end

    it 'waits without a limit when the limit is 0' do
      stub_timeout('0')

      _stdout, _stderr, status = described_class.run('sleep 0.3')

      expect(status).to be_success
    end

    it 'waits 30 minutes by default' do
      expect(described_class::DEFAULT_TIMEOUT).to eq(1800)
    end

    it 'logs the command for debugging' do
      logger = instance_double(LicenseFinder::Logger)
      described_class.logger = logger

      expect(logger).to receive(:debug).with(described_class, "running 'sleep 0'")

      described_class.run('sleep 0')
    end
  end
end
