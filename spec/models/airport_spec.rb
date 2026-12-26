require 'rails_helper'

RSpec.describe Airport do
  it 'normalizes case and whitespace' do
    expect(Airport.create!(icao: ' katl ').icao).to eq('KATL')
  end

  it 'accepts 3 and 4 character identifiers' do
    expect(Airport.new(icao: 'K3J7')).to be_valid
    expect(Airport.new(icao: '17J')).to be_valid
  end

  ['', nil, 'AB', 'KATLX', 'KA,TL', 'KA TL', 'K-TL', "KATL\n<x>"].each do |bad|
    it "rejects #{bad.inspect}" do
      expect(Airport.new(icao: bad)).not_to be_valid
    end
  end

  it 'rejects duplicates' do
    Airport.create!(icao: 'KATL')
    expect(Airport.new(icao: 'katl')).not_to be_valid
  end
end
