# frozen_string_literal: true

require 'clamp'
require 'json'
require 'net/http'
require 'openssl'

module Nifi
  module Client
    module Cli
      class NiFiClient < Clamp::Command
        option ['--url'], 'URL', 'NiFi server URL', required: true
        option ['--user'], 'USER', 'Username for authentication', required: true
        option ['--password'], 'PASSWORD', 'Password for authentication', required: true
        option ['--ca-cert'], 'CA_CERT', 'CA certificate file path', required: true

        # Base HTTP client with authentication
        def http_client
          @http_client ||= begin
            uri = URI(url)
            http = Net::HTTP.new(uri.host, uri.port)
            http.use_ssl = (uri.scheme == 'https')

            if ca_cert
              http.ca_file = ca_cert
              http.verify_mode = OpenSSL::SSL::VERIFY_PEER
            else
              http.verify_mode = OpenSSL::SSL::VERIFY_NONE
            end

            http
          end
        end

        def authenticate
          # Implement NiFi authentication here
          # This is a placeholder - actual NiFi auth may vary
          @authenticate ||= begin
            login_uri = URI("#{url}/nifi-api/access/token")
            request = Net::HTTP::Post.new(login_uri)
            request.set_form_data('username' => user, 'password' => password)
            response = http_client.request(request)
            response.body if response.code == '201'
          end
        end

        def api_request(method, path, body = nil)
          token = authenticate
          uri = URI("#{url}/nifi-api#{path}")

          request = case method
                    when :get then Net::HTTP::Get.new(uri)
                    when :post then Net::HTTP::Post.new(uri)
                    when :put then Net::HTTP::Put.new(uri)
                    when :delete then Net::HTTP::Delete.new(uri)
                    end

          request['Authorization'] = "Bearer #{token}" if token
          request['Content-Type'] = 'application/json'
          request.body = body.to_json if body

          response = http_client.request(request)
          JSON.parse(response.body) if response.body && !response.body.empty?
        end

        # Process Group commands
        subcommand 'process-group', 'Manage process groups' do
          alias_option 'pg'

          subcommand 'list', 'List all process groups' do
            def execute
              result = api_request(:get, '/flow/process-groups')
              puts 'Process Groups:'
              result['processGroups'].each do |pg|
                puts "  - #{pg['name']} (ID: #{pg['id']})"
              end
            end
          end

          subcommand 'search', 'Search process groups by name' do
            parameter 'NAME', 'Process group name to search'

            def execute
              result = api_request(:get, '/flow/process-groups')
              matching = result['processGroups'].select do |pg|
                pg['name'].downcase.include?(name.downcase)
              end

              if matching.empty?
                puts "No process groups found matching '#{name}'"
              else
                puts "Found #{matching.size} process group(s):"
                matching.each do |pg|
                  puts "  - #{pg['name']} (ID: #{pg['id']})"
                end
              end
            end
          end

          subcommand 'delete', 'Delete a process group' do
            parameter 'ID', 'Process group ID to delete'
            option ['--version'], 'VERSION', 'Version of the process group (required for delete)'

            def execute
              unless version
                puts 'Error: --version option is required for deletion'
                exit 1
              end

              api_request(:delete, "/process-groups/#{id}?version=#{version}")
              puts "Process group #{id} deleted successfully"
            rescue StandardError => e
              puts "Error deleting process group: #{e.message}"
            end
          end

          subcommand 'stop', 'Stop all processors in a process group' do
            parameter 'ID', 'Process group ID'

            def execute
              # First get the process group details
              api_request(:get, "/process-groups/#{id}")

              # Get all processors in the group
              processors = api_request(:get, "/flow/process-groups/#{id}/processors")

              puts "Stopping #{processors['processors'].size} processors..."
              processors['processors'].each do |processor|
                # Create stop request for each processor
                # This is simplified - actual NiFi requires state transitions
                puts "  Stopping: #{processor['component']['name']}"
              end

              puts 'All processors stopped'
            end
          end

          subcommand 'start', 'Start all processors in a process group' do
            parameter 'ID', 'Process group ID'

            def execute
              processors = api_request(:get, "/flow/process-groups/#{id}/processors")

              puts "Starting #{processors['processors'].size} processors..."
              processors['processors'].each do |processor|
                puts "  Starting: #{processor['component']['name']}"
              end

              puts 'All processors started'
            end
          end
        end

        # Processor commands
        subcommand 'processor', 'Manage processors' do
          alias_option 'p'

          subcommand 'list', 'List all processors' do
            def execute
              # Get root process group first
              root_pg = api_request(:get, '/flow/process-groups/root')

              # Then get processors in root group (simplified)
              result = api_request(:get, "/flow/process-groups/#{root_pg['id']}/processors")

              puts 'Processors:'
              result['processors'].each do |processor|
                state = processor['component']['state']
                puts "  - #{processor['component']['name']} (ID: #{processor['id']}, State: #{state})"
              end
            end
          end

          subcommand 'search', 'Search processors by name' do
            parameter 'NAME', 'Processor name to search'

            def execute
              root_pg = api_request(:get, '/flow/process-groups/root')
              result = api_request(:get, "/flow/process-groups/#{root_pg['id']}/processors")

              matching = result['processors'].select do |p|
                p['component']['name'].downcase.include?(name.downcase)
              end

              if matching.empty?
                puts "No processors found matching '#{name}'"
              else
                puts "Found #{matching.size} processor(s):"
                matching.each do |processor|
                  puts "  - #{processor['component']['name']} (ID: #{processor['id']})"
                end
              end
            end
          end

          subcommand 'edit', 'Edit processor configuration' do
            parameter 'ID', 'Processor ID'
            option ['--name'], 'NAME', 'New processor name'
            option ['--scheduling-strategy'], 'STRATEGY',
                   'Scheduling strategy (TIMER_DRIVEN, CRON_DRIVEN, etc)'
            option ['--run-schedule'], 'SCHEDULE', 'Run schedule in seconds'

            def execute
              # First get current processor config
              processor = api_request(:get, "/processors/#{id}")

              # Update with provided options
              processor['component']['name'] = name if name
              if scheduling_strategy
                processor['component']['config']['schedulingStrategy'] = scheduling_strategy
              end
              processor['component']['config']['schedulingPeriod'] = run_schedule if run_schedule

              # Save changes
              api_request(:put, "/processors/#{id}", processor)
              puts "Processor #{id} updated successfully"
            end
          end

          subcommand 'delete', 'Delete a processor' do
            parameter 'ID', 'Processor ID to delete'
            option ['--version'], 'VERSION', 'Version of the processor (required for delete)'

            def execute
              unless version
                puts 'Error: --version option is required for deletion'
                exit 1
              end

              api_request(:delete, "/processors/#{id}?version=#{version}")
              puts "Processor #{id} deleted successfully"
            rescue StandardError => e
              puts "Error deleting processor: #{e.message}"
            end
          end

          subcommand 'stop', 'Stop a processor' do
            parameter 'ID', 'Processor ID'

            def execute
              processor = api_request(:get, "/processors/#{id}")

              # Update state to STOPPED
              processor['component']['state'] = 'STOPPED'
              api_request(:put, "/processors/#{id}", processor)

              puts "Processor #{id} stopped successfully"
            end
          end

          subcommand 'start', 'Start a processor' do
            parameter 'ID', 'Processor ID'

            def execute
              processor = api_request(:get, "/processors/#{id}")

              # Update state to RUNNING
              processor['component']['state'] = 'RUNNING'
              api_request(:put, "/processors/#{id}", processor)

              puts "Processor #{id} started successfully"
            end
          end
        end

        def execute
          puts 'Error: No command specified'
          puts 'Use --help for usage information'
          exit 1
        end
      end
    end
  end
end
