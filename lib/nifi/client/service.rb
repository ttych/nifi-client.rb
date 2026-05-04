# frozen_string_literal: true

require_relative 'rest_client'
require_relative 'logging'
require_relative 'service/controller_services'

module Nifi
  module Client
    class Service
      attr_reader :url, :user, :password, :ca_cert, :ca_verify_mode, :logger

      def initialize(url: nil, user: nil, password: nil, ca_cert: nil, ca_verify_mode: 'verify_peer',
                     logger: Logging.create)
        @url = url
        @user = user
        @password = password
        @ca_cert = ca_cert
        @ca_verify_mode = ca_verify_mode
        @logger = logger
      end

      def controller_services
        @controller_services ||= Nifi::Client::Service::ControllerServices.new(
          rest_client: rest_client, logger: logger
        )
      end

      def rest_client
        @rest_client ||= Nifi::Client::RestClient.new(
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
