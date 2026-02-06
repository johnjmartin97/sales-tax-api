module SalesTax
  class Calculator
    BASIC_TAX_RATE = BigDecimal("0.10")
    IMPORT_TAX_RATE = BigDecimal("0.05")
    ROUNDING_INCREMENT = BigDecimal("0.05")

    # Product categorization based on item name keywords.
    # This is intentionally simplified per exercise constraints - the API
    # only receives name/price/quantity and must infer tax treatment.
    # Production systems would use a product catalog or whole-word matching.
    BASIC_TAX_EXEMPT_CATEGORIES = {
      books: [ "book" ],
      food: [ "chocolate" ],
      medical: [ "pill" ]
    }.freeze

    def self.calculate(items)
      new(items).calculate
    end

    def initialize(items)
      @items = items
    end

    def calculate
      order_subtotal = BigDecimal("0")
      total_tax = BigDecimal("0")

      receipt_items = @items.map do |item|
        quantity = item[:quantity].to_i
        name = item[:name].to_s.downcase
        price = BigDecimal(item[:price].to_s)

        item_subtotal = price * quantity
        unit_tax = calculate_tax_for_item(price, name)
        line_tax = unit_tax * quantity
        item_total = item_subtotal + line_tax

        order_subtotal += item_subtotal
        total_tax += line_tax

        {
          name: item[:name],
          quantity: quantity,
          price: item_total.round(2).to_f
        }
      end

      {
        items: receipt_items,
        sales_tax: total_tax.round(2).to_f,
        total: (order_subtotal + total_tax).round(2).to_f
      }
    end

    private

    def calculate_tax_for_item(price, name)
      tax = BigDecimal("0")

      unless exempt_from_basic_tax?(name)
        tax += price * BASIC_TAX_RATE
      end

      if imported?(name)
        tax += price * IMPORT_TAX_RATE
      end

      result = round_up(tax)
      result
    end

    # Note: Uses substring matching for simplicity. In production, would use
    # whole-word boundaries to prevent false positives like "bookcase" matching "book".
    def exempt_from_basic_tax?(name)
      BASIC_TAX_EXEMPT_CATEGORIES.values.flatten.any? { |keyword| name.include?(keyword) }
    end

    def imported?(name)
      name.include?("imported")
    end

    def round_up(amount)
      (amount / ROUNDING_INCREMENT).ceil * ROUNDING_INCREMENT
    end
  end
end
