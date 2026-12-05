# frozen_string_literal: true

module ApplicationCable
  class Connection < ActionCable::Connection::Base
    identified_by :current_user

    def connect
      self.current_user = find_verified_user
    end

    private

    def find_verified_user
      token = extract_token
      return reject_unauthorized_connection if token.blank?

      session = Session.ativas.includes(user: :role).find_by(token: token)
      return reject_unauthorized_connection unless session&.user

      session.user
    end

    def extract_token
      request.params[:token].presence || token_from_header
    end

    def token_from_header
      auth_header = request.headers["Authorization"]
      return nil if auth_header.blank?

      if auth_header.start_with?("Token ")
        auth_header.sub(/\AToken\s+token=/, "").strip
      else
        auth_header.split(" ").last
      end
    end
  end
end
