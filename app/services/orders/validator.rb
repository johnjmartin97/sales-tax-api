module Orders
  class Validator
    def self.call(params)
      new(params).validate
    end

    def initialize(params)
      @params = params
    end

    def validate
      errors = []
      items = fetch_items

      if items.nil?
        errors << "items is required"
        return result(errors: errors, items: nil)
      end

      unless items.is_a?(Array)
        errors << "items must be an array"
        return result(errors: errors, items: nil)
      end

      items.each_with_index do |item, index|
        unless item.is_a?(Hash) || item.respond_to?(:to_unsafe_h) || item.respond_to?(:to_h)
          errors << "items[#{index}] must be an object"
          next
        end

        name = fetch_value(item, :name)
        quantity = fetch_value(item, :quantity)
        price = fetch_value(item, :price)

        if name.nil? || name.to_s.strip.empty?
          errors << "items[#{index}].name is required"
        end

        if quantity.nil?
          errors << "items[#{index}].quantity is required"
        elsif !valid_integer?(quantity) || quantity.to_i <= 0
          errors << "items[#{index}].quantity must be a positive integer"
        end

        if price.nil?
          errors << "items[#{index}].price is required"
        elsif !valid_number?(price) || BigDecimal(price.to_s) < 0
          errors << "items[#{index}].price must be a non-negative number"
        end
      end

      result(errors: errors, items: items)
    end

    private

    def fetch_items
      fetch_value(@params, :items)
    end

    def fetch_value(source, key)
      return nil unless source.respond_to?(:[])

      source[key] || source[key.to_s]
    end

    def valid_integer?(value)
      value.is_a?(Integer) || value.to_s.match?(/\A\d+\z/)
    end

    def valid_number?(value)
      return true if value.is_a?(Numeric)

      value.to_s.match?(/\A-?\d+(?:\.\d+)?\z/)
    end

    def result(errors:, items:)
      {
        valid: errors.empty?,
        errors: errors,
        items: items
      }
    end
  end
end
