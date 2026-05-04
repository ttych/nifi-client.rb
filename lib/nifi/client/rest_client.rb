# frozen_string_literal: true

require 'net/http'
require 'openssl'
require 'uri'
require 'json'
require_relative 'error'
require_relative 'logging'

module Nifi
  module Client
    class RestClient
      SSL_VERIFY_MODES = {
        'verify_peer' => OpenSSL::SSL::VERIFY_PEER,
        'verify_none' => OpenSSL::SSL::VERIFY_NONE
      }.freeze

      attr_reader :url, :user, :password, :ca_cert, :ca_verify_mode, :logger

      def initialize(url:, user:, password:, ca_cert: nil, ca_verify_mode: 'verify_peer', logger: Logging.create)
        @url = url
        @user = user
        @password = password
        @ca_cert = ca_cert
        @ca_verify_mode = ca_verify_mode
        @logger = logger
      end

      TOKEN_PATH = '/nifi-api/access/token'

      def get(path)
        request(:get, path)
      end

      def post(path, body = {})
        request(:post, path, body)
      end

      def put(path, body = {})
        request(:put, path, body)
      end

      def delete(path)
        request(:delete, path)
      end

      private

      def token
        @token ||= begin
          uri = URI.join(url, TOKEN_PATH)
          http = build_http(uri)
          req = Net::HTTP::Post.new(uri)
          req['Content-Type'] = 'application/x-www-form-urlencoded'
          req.body = URI.encode_www_form('username' => user, 'password' => password)
          res = http.request(req)
          unless res.is_a?(Net::HTTPSuccess)
            raise Nifi::Client::Error,
                  "Authentication failed - HTTP #{res.code}: #{res.body}"
          end

          res.body.strip
        end
      end

      def build_http(uri)
        http = Net::HTTP.new(uri.host, uri.port)
        http.use_ssl = uri.scheme == 'https'
        if http.use_ssl?
          http.verify_mode = SSL_VERIFY_MODES.fetch(ca_verify_mode, OpenSSL::SSL::VERIFY_PEER)
          http.ca_file = ca_cert if ca_cert
        end
        http
      end

      def request(method, path, body = nil)
        uri = URI.join(url, path)
        http = build_http(uri)
        req = case method
              when :get then Net::HTTP::Get.new(uri)
              when :post then Net::HTTP::Post.new(uri)
              when :put then Net::HTTP::Put.new(uri)
              when :delete then Net::HTTP::Delete.new(uri)
              end
        req['Content-Type'] = 'application/json'
        req['Authorization'] = "Bearer #{token}"
        req.body = body.to_json if body && %i[post put].include?(method)
        res = http.request(req)
        handle_response(res)
      end

      def handle_response(res)
        case res
        when Net::HTTPSuccess
          JSON.parse(res.body) unless res.body.nil? || res.body.empty?
        else
          raise Nifi::Client::Error, "HTTP #{res.code}: #{res.body}"
        end
      end
    end
  end
end
