# frozen_string_literal: true

require_relative 'base_command'
require_relative 'processor_command'
require_relative 'process_group_command'
require_relative 'controller_services_command'

module Nifi
  module Client
    module Cli
      class NiFiClient < BaseCommand
        subcommand %w[processor p], 'Processor operations', ProcessorCommand
        subcommand %w[process-group pg], 'Process group operations', ProcessGroupCommand
        subcommand %w[controller-services cs], 'Controller services operations',
                   ControllerServicesCommand

        def execute
          puts 'Error: No command specified'
          puts 'Use --help for usage information'
          exit 1
        end
      end
    end
  end
end
