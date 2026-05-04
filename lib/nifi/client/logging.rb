# frozen_string_literal: true

require 'logger'

module Nifi
  module Client
    module Logging
      def self.create(debug: false, verbose: false, logdev: $stdout)
        Logger.new(logdev).tap do |logger|
          logger.level = case
                         when debug then Logger::DEBUG
                         when verbose then Logger::INFO
                         else Logger::WARN
                         end
        end
      end
    end
  end
end
