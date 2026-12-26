class ApplicationController < ActionController::API
  MIN_TOKEN_LENGTH = 12

  private

  # Simple shared-secret check for write endpoints. The token comes from the
  # AIRPORTS_TOKEN env var and may be sent as `?token=...` or an
  # `X-Token` header. Fails closed: if the env var is unset or shorter than
  # MIN_TOKEN_LENGTH, nothing gets in.
  def require_token!
    expected = ENV['AIRPORTS_TOKEN'].to_s
    given = (request.headers['X-Token'] || params[:token]).to_s

    unless expected.length >= MIN_TOKEN_LENGTH && secure_match?(given, expected)
      render json: { error: 'unauthorized' }, status: :unauthorized
    end
  end

  # Hash both sides first so the comparison is constant-time and length-safe.
  def secure_match?(a, b)
    ActiveSupport::SecurityUtils.secure_compare(
      Digest::SHA256.hexdigest(a), Digest::SHA256.hexdigest(b)
    )
  end
end
