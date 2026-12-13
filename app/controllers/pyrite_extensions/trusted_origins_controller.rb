# frozen_string_literal: true

module PyriteExtensions
  class TrustedOriginsController < BaseController
    skip_before_action :check_xhr,
                       :preload_json,
                       :redirect_to_login_if_required,
                       :redirect_to_profile_if_required

    def show
      expires_in 5.minutes, public: true
      render json: {
        trusted: RegistryOrigins.trusted,
        blocked: RegistryOrigins.blocked,
        updated_at: RegistryOrigins.updated_at&.utc&.iso8601
      }
    end
  end
end
