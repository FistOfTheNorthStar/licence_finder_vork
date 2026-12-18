# frozen_string_literal: true

require 'open3'

module LicenseFinder
  module SharedHelpers
    class Cmd
      class TimeoutError < StandardError; end

      TIMEOUT_ENV = 'LICENSE_FINDER_COMMAND_TIMEOUT'
      DEFAULT_TIMEOUT = 1800

      class << self
        attr_writer :logger

        def run(command)
          @logger&.debug self, "running '#{command}'"

          Open3.popen3(command) do |stdin, stdout, stderr, wait_thread|
            stdin.close
            readers = [stdout, stderr].map { |io| Thread.new { io.read } }
            begin
              wait_for([wait_thread, *readers], command)
              [*readers.map(&:value), wait_thread.value]
            ensure
              stop(wait_thread, readers)
            end
          end
        end

        private

        def wait_for(threads, command)
          limit = timeout
          deadline = limit && (now + limit)
          return if threads.all? { |thread| thread.join(deadline && [deadline - now, 0].max) }

          raise TimeoutError, "Command '#{command}' did not finish within #{limit} seconds. Set #{TIMEOUT_ENV} to change the limit, or to 0 to disable it"
        end

        def timeout
          seconds = Float(ENV.fetch(TIMEOUT_ENV, DEFAULT_TIMEOUT))
          seconds.positive? ? seconds : nil
        end

        def stop(wait_thread, readers)
          readers.each(&:kill)
          Process.kill('KILL', wait_thread.pid) if wait_thread.alive?
        rescue Errno::ESRCH
          nil
        end

        def now
          Process.clock_gettime(Process::CLOCK_MONOTONIC)
        end
      end
    end
  end
end
