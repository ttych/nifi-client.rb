# frozen_string_literal: true

require_relative 'base_command'

module Nifi
  module Client
    module Cli
      class ControllerServicesCommand < BaseCommand
        COMMAND_NAME = 'controller-services'

        subcommand 'list', 'List controller services' do
          option ['--process-group-id'], 'PROCESS_GROUP_ID',
                 'Process group ID (default: root process group)',
                 default: 'root'
          option ['--id'], 'ID', 'Return a single controller service by ID'
          option ['--name'], 'NAME', 'Filter results by name (substring match)'

          def execute
            logger.debug("# execute #{COMMAND_NAME} list")
            result = nifi_client.controller_services.list(
              process_group_id: process_group_id,
              id: id,
              name: name
            )
            puts result.to_json
          end
        end

        subcommand 'enable', 'Enable a controller service' do
          parameter 'CONTROLLER_SERVICE_ID', 'Controller service ID'
          def execute
            logger.debug("# execute #{COMMAND_NAME} enable")
            result = nifi_client.controller_services.enable(id: controller_service_id)
            puts result.to_json
          end
        end

        subcommand 'disable', 'Disable a controller service' do
          parameter 'CONTROLLER_SERVICE_ID', 'Controller service ID'
          def execute
            logger.debug("# execute #{COMMAND_NAME} disable")
            result = nifi_client.controller_services.disable(id: controller_service_id)
            puts result.to_json
          end
        end

        subcommand 'create', 'Create a controller service' do
          option ['--process-group-id'], 'PROCESS_GROUP_ID',
                 'Process group ID (default: root process group)',
                 default: 'root'
          option ['--type'], 'TYPE',
                 'Controller service type (short name or fully-qualified, e.g. DBCPConnectionPool)',
                 required: true
          option ['--name'], 'NAME', 'Controller service name', required: true

          def execute
            logger.debug("# execute #{COMMAND_NAME} create")
            result = nifi_client.controller_services.create(
              process_group_id: process_group_id,
              type: type,
              name: name
            )
            puts result.to_json
          end
        end

        subcommand 'edit', 'Edit a controller service name or properties' do
          parameter 'CONTROLLER_SERVICE_ID', 'Controller service ID'
          option ['--name'], 'NAME', 'New name for the controller service'
          option ['--property'], 'KEY=VALUE', 'Property to set (repeatable)', multivalued: true

          def execute
            logger.debug("# execute #{COMMAND_NAME} edit")
            properties = property_list.each_with_object({}) do |pair, hash|
              key, value = pair.split('=', 2)
              hash[key] = value
            end
            result = nifi_client.controller_services.update(
              id: controller_service_id,
              name: name,
              properties: properties
            )
            puts result.to_json
          end
        end

        subcommand 'delete', 'Delete a controller service' do
          parameter 'CONTROLLER_SERVICE_ID', 'Controller service ID'
          def execute
            logger.debug("# execute #{COMMAND_NAME} delete")
            result = nifi_client.controller_services.delete(id: controller_service_id)
            puts result.to_json
          end
        end
      end
    end
  end
end
