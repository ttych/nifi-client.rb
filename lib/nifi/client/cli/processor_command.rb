# frozen_string_literal: true

require_relative 'base_command'

module Nifi
  module Client
    module Cli
      class ProcessorCommand < BaseCommand
        subcommand 'list', 'List processors' do
          parameter 'PROCESS_GROUP_ID', 'Process group ID'
          def execute
            # puts processor_service.list(process_group_id).to_json
          end
        end

        subcommand 'start', 'Start a processor' do
          parameter 'PROCESSOR_ID', 'Processor ID'
          def execute
            # puts processor_service.start(processor_id).to_json
          end
        end

        subcommand 'stop', 'Stop a processor' do
          parameter 'PROCESSOR_ID', 'Processor ID'
          def execute
            # puts processor_service.stop(processor_id).to_json
          end
        end
      end
    end
  end
end
