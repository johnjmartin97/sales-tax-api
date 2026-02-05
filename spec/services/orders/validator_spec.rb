require 'rails_helper'

RSpec.describe Orders::Validator do
  describe '.call' do
    it 'returns valid for empty items array' do
      result = described_class.call(items: [])

      expect(result[:valid]).to eq(true)
      expect(result[:errors]).to eq([])
      expect(result[:items]).to eq([])
    end

    it 'returns errors when items is missing' do
      result = described_class.call({})

      expect(result[:valid]).to eq(false)
      expect(result[:errors]).to include('items is required')
    end

    it 'returns errors when items is not an array' do
      result = described_class.call(items: 'invalid')

      expect(result[:valid]).to eq(false)
      expect(result[:errors]).to include('items must be an array')
    end

    it 'returns errors for invalid item fields' do
      result = described_class.call(items: [ { name: '', quantity: 0, price: -1 } ])

      expect(result[:valid]).to eq(false)
      expect(result[:errors]).to include('items[0].name is required')
      expect(result[:errors]).to include('items[0].quantity must be a positive integer')
      expect(result[:errors]).to include('items[0].price must be a non-negative number')
    end

    it 'accepts string numbers for quantity and price' do
      result = described_class.call(items: [ { name: 'book', quantity: '2', price: '12.49' } ])

      expect(result[:valid]).to eq(true)
      expect(result[:errors]).to eq([])
    end
  end
end
