class Rack::Attack
  Rack::Attack.cache.store = ActiveSupport::Cache::MemoryStore.new

  # Key on the socket peer, not req.ip: req.ip trusts X-Forwarded-For, which a
  # client can spoof to get a fresh bucket per request. Behind a reverse proxy
  # this means one shared bucket, which is fine for a single-owner app.
  PEER = ->(req) { req.env['REMOTE_ADDR'] }

  # Tolerate a format suffix or trailing slash in case routing ever allows it.
  def self.path_is?(req, name)
    req.path.sub(%r{/+\z}, '').sub(/\.\w+\z/, '') == name
  end

  throttle('metars/peer', limit: 30, period: 1.minute) do |req|
    PEER.call(req) if path_is?(req, '/metars')
  end

  throttle('airports/read/peer', limit: 60, period: 1.minute) do |req|
    PEER.call(req) if path_is?(req, '/airports') && req.get?
  end

  throttle('airports/write/peer', limit: 10, period: 1.minute) do |req|
    PEER.call(req) if path_is?(req, '/airports') && req.post?
  end

  # Global cap on writes regardless of source, so token guessing stays bounded
  # even if the peer address can't be told apart.
  throttle('airports/write/global', limit: 60, period: 1.hour) do |req|
    'all' if path_is?(req, '/airports') && req.post?
  end
end
