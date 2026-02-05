require 'rails_helper'

RSpec.describe 'Api::V1::OrdersController', type: :request do
  describe 'POST /api/v1/orders' do
    it 'returns successful response with correct structure' do
      order = {
        items: [
          { name: 'book', quantity: 1, price: 12.49 },
          { name: 'music CD', quantity: 1, price: 14.99 }
        ]
      }

      post '/api/v1/orders', params: order, as: :json

      expect(response).to have_http_status(:ok)
      expect(response.content_type).to match(/application\/json/)

      json = JSON.parse(response.body)
      expect(json).to have_key('items')
      expect(json).to have_key('sales_tax')
      expect(json).to have_key('total')
      expect(json['items']).to be_an(Array)
      expect(json['items'].length).to eq(2)
    end

    it 'returns receipt item structure' do
      order = {
        items: [
          { name: 'book', quantity: 1, price: 12.49 }
        ]
      }

      post '/api/v1/orders', params: order, as: :json

      json = JSON.parse(response.body)
      receipt_item = json['items'].first

      expect(receipt_item).to have_key('name')
      expect(receipt_item).to have_key('price')
    end

    it 'handles empty items array' do
      post '/api/v1/orders', params: { items: [] }, as: :json

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['items']).to eq([])
      expect(json['sales_tax']).to eq(0.0)
      expect(json['total']).to eq(0.0)
    end

    it 'returns validation error when items is missing' do
      post '/api/v1/orders', params: {}, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
      json = JSON.parse(response.body)
      expect(json['errors']).to include('items is required')
    end

    it 'returns validation error when items is not an array' do
      post '/api/v1/orders', params: { items: 'invalid' }, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
      json = JSON.parse(response.body)
      expect(json['errors']).to include('items must be an array')
    end

    it 'returns validation error for invalid item fields' do
      post '/api/v1/orders', params: { items: [ { name: '', quantity: 0, price: -1 } ] }, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
      json = JSON.parse(response.body)
      expect(json['errors']).to include('items[0].name is required')
      expect(json['errors']).to include('items[0].quantity must be a positive integer')
      expect(json['errors']).to include('items[0].price must be a non-negative number')
    end
  end
end
