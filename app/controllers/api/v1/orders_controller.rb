class Api::V1::OrdersController < ApplicationController
  def create
    validation = Orders::Validator.call(params)

    unless validation[:valid]
      return render json: { errors: validation[:errors] }, status: :unprocessable_entity
    end

    items = validation[:items] || []

    result = SalesTax::Calculator.calculate(items)

    render json: {
      items: result[:items],
      sales_tax: result[:sales_tax],
      total: result[:total]
    }
  end
end
