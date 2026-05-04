# frozen_string_literal: true

require_relative '../logging'

module Nifi
  module Client
    class Service
      class ControllerServices
        # Maps short type names to fully-qualified NiFi component types.
        TYPE_MAP = {
          'DBCPConnectionPool' => 'org.apache.nifi.dbcp.DBCPConnectionPool',
          'JsonTreeReader' => 'org.apache.nifi.json.JsonTreeReader'
        }.freeze

        attr_reader :rest_client

        def initialize(rest_client:, logger: Logging.create)
          @rest_client = rest_client
          @logger = logger
        end

        def list(process_group_id: 'root', id: nil, name: nil)
          return rest_client.get("/nifi-api/controller-services/#{id}") if id

          response = rest_client.get("/nifi-api/flow/process-groups/#{process_group_id}/controller-services")
          services = response&.dig('controllerServices') || []
          services.select! { |s| s.dig('component', 'name')&.include?(name) } if name
          response&.merge('controllerServices' => services)
        end

        def enable(id:)
          set_run_status(id: id, state: 'ENABLED')
        end

        def disable(id:)
          set_run_status(id: id, state: 'DISABLED')
        end

        def update(id:, name: nil, properties: {})
          current = rest_client.get("/nifi-api/controller-services/#{id}")
          version = current.dig('revision', 'version')
          component = current.fetch('component', {})
          component['name'] = name if name
          unless properties.empty?
            component['properties'] =
              (component['properties'] || {}).merge(properties)
          end
          body = { revision: { version: version }, component: component }
          rest_client.put("/nifi-api/controller-services/#{id}", body)
        end

        def delete(id:)
          current = rest_client.get("/nifi-api/controller-services/#{id}")
          version = current.dig('revision', 'version')
          rest_client.delete("/nifi-api/controller-services/#{id}?version=#{version}")
        end

        def create(type:, name:, process_group_id: 'root')
          body = {
            revision: { version: 0 },
            component: {
              type: TYPE_MAP.fetch(type, type),
              name: name
            }
          }
          rest_client.post("/nifi-api/process-groups/#{process_group_id}/controller-services", body)
        end

        private

        def set_run_status(id:, state:)
          current = rest_client.get("/nifi-api/controller-services/#{id}")
          version = current.dig('revision', 'version')
          body = { revision: { version: version }, state: state }
          rest_client.put("/nifi-api/controller-services/#{id}/run-status", body)
        end
      end
    end
  end
end
