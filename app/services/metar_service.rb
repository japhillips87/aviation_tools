require 'rest-client'

class MetarService
  def initialize(icaos)
    if icaos.present?
      @icaos = icaos.gsub(/\s+/, '')
    else
      @icaos = Airport::DEFAULT_ICAOS
    end

    @url = 'https://aviationweather.gov/api/data/metar'
  end

  def call
    @response = RestClient.get(url, params: params)
    parse_response
  end

  private

  def params
    {
      ids: icaos,
      format: 'json',
      taf: false,
      hours: 3
    }
  end

  def parse_response
    metars = {}

    JSON.parse(response).each do |metar|
      # API returns newest first; keep the latest observation per station
      metars[metar["icaoId"]] ||= { "flight_category" => metar["fltCat"], "temp_c" => metar["temp"] }
    end

    metars
  end

  attr_reader :icaos, :response, :url
end