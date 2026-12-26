require 'rails_helper'

RSpec.describe 'Airports', type: :request do
  let(:token) { 'abc123-long-enough' }

  around do |ex|
    old = ENV['AIRPORTS_TOKEN']
    ENV['AIRPORTS_TOKEN'] = token
    ex.run
    ENV['AIRPORTS_TOKEN'] = old
  end

  before { Rack::Attack.cache.store.clear }

  describe 'GET /airports' do
    it 'is public' do
      Airport.create!(icao: 'KATL')
      get '/airports'
      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)).to eq(['KATL'])
    end
  end

  describe 'POST /airports' do
    let(:params) { { airport: { icao: 'KJFK' } } }

    it 'rejects a missing token' do
      post '/airports', params: params
      expect(response).to have_http_status(:unauthorized)
      expect(Airport.count).to eq(0)
    end

    it 'rejects a wrong token' do
      post '/airports', params: params.merge(token: 'nope')
      expect(response).to have_http_status(:unauthorized)
    end

    it 'rejects an array token' do
      post '/airports', params: params.merge(token: [token])
      expect(response).to have_http_status(:unauthorized)
    end

    it 'accepts the token as a query param' do
      post '/airports', params: params.merge(token: token)
      expect(response).to have_http_status(:ok)
      expect(Airport.pluck(:icao)).to eq(['KJFK'])
    end

    it 'accepts the token as an X-Token header' do
      post '/airports', params: params, headers: { 'X-Token' => token }
      expect(response).to have_http_status(:ok)
    end

    it 'fails closed when AIRPORTS_TOKEN is unset' do
      ENV['AIRPORTS_TOKEN'] = nil
      post '/airports', params: params.merge(token: '')
      expect(response).to have_http_status(:unauthorized)
    end

    it 'rejects a configured token shorter than 12 characters, even if it matches' do
      ENV['AIRPORTS_TOKEN'] = 'short'
      post '/airports', params: params.merge(token: 'short')
      expect(response).to have_http_status(:unauthorized)
    end

    it 'has no format-suffixed route to dodge the throttle' do
      post '/airports.json', params: params.merge(token: token)
      expect(response).to have_http_status(:not_found).or have_http_status(:unauthorized)
      expect(Airport.count).to eq(0)
    end

    it 'returns 422 for an invalid icao' do
      post '/airports', params: { airport: { icao: 'bad,icao' }, token: token }
      expect(response).to have_http_status(422)
    end

    it 'throttles repeated writes' do
      11.times { post '/airports', params: params }
      expect(response).to have_http_status(:too_many_requests)
    end

    it 'cannot dodge the throttle with a spoofed X-Forwarded-For' do
      11.times { |i| post '/airports', params: params, headers: { 'X-Forwarded-For' => "9.9.9.#{i}" } }
      expect(response).to have_http_status(:too_many_requests)
    end
  end

  describe 'GET /metars throttle' do
    it 'throttles repeated requests' do
      allow_any_instance_of(MetarsController).to receive(:index) { |c| c.head :ok }
      31.times { get '/metars' }
      expect(response).to have_http_status(:too_many_requests)
    end
  end
end
