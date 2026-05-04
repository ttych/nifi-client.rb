# frozen_string_literal: true

require 'clamp'

require 'nifi/client'

module Nifi
  module Client
    module Cli
      class BaseCommand < Clamp::Command
        CA_VERIFY_MODES = %w[verify_peer verify_none].freeze

        option ['--url'], 'URL', 'NiFi API base URL',
               default: 'https://localhost:8443/nifi/'
        option ['--user'], 'USER', 'Username for authentication', required: true
        option ['--password'], 'PASSWORD', 'Password for authentication', required: true
        option ['--ca-cert'], 'CA_CERT', 'Path to CA certificate', required: false
        option ['--ca-verify-mode'], 'CA_VERIFY_MODE',
               "SSL verification mode (#{CA_VERIFY_MODES.join('|')})",
               default: 'verify_peer' do |v|
          unless CA_VERIFY_MODES.include?(v)
            raise ArgumentError,
                  "Invalid ca-verify-mode: #{v}. Must be one of: #{CA_VERIFY_MODES.join(', ')}"
          end
          v
        end
        option ['--verbose', '-v'], :flag, "verbose"
        option ['--debug', '-X'], :flag, "debug"

        def logger
          @logger ||= Nifi::Client::Logging.create(debug: debug?, verbose: verbose?)
        end

        def nifi_client
          @nifi ||= Nifi::Client::Service.new(
            url: url,
            user: user,
            password: password,
            ca_cert: ca_cert,
            ca_verify_mode: ca_verify_mode,
            logger: logger
          )
        end
      end
    end
  end
end
