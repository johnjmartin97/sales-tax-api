require 'rails_helper'

RSpec.describe SalesTax::Calculator do
  describe '.calculate' do
    it 'is a class method that creates an instance and calls calculate' do
      items = [ { name: 'book', quantity: 1, price: 10.00 } ]
      result = SalesTax::Calculator.calculate(items)

      expect(result).to be_a(Hash)
      expect(result).to have_key(:items)
      expect(result).to have_key(:sales_tax)
      expect(result).to have_key(:total)
    end
  end

  describe '#calculate' do
    context 'basic tax (10%) on non-exempt items' do
      it 'applies tax to music CDs' do
        items = [ { name: 'music CD', quantity: 1, price: 14.99 } ]
        result = SalesTax::Calculator.calculate(items)

        expect(result[:sales_tax]).to eq(1.50)
        expect(result[:total]).to eq(16.49)
      end

      it 'applies tax to perfume' do
        items = [ { name: 'bottle of perfume', quantity: 1, price: 18.99 } ]
        result = SalesTax::Calculator.calculate(items)

        expect(result[:sales_tax]).to eq(1.90)
        expect(result[:total]).to eq(20.89)
      end
    end

    context 'basic tax exemptions' do
      it 'exempts books from basic tax' do
        items = [ { name: 'book', quantity: 1, price: 12.49 } ]
        result = SalesTax::Calculator.calculate(items)

        expect(result[:sales_tax]).to eq(0)
        expect(result[:total]).to eq(12.49)
      end

      it 'exempts chocolate (food) from basic tax' do
        items = [ { name: 'chocolate bar', quantity: 1, price: 0.85 } ]
        result = SalesTax::Calculator.calculate(items)

        expect(result[:sales_tax]).to eq(0)
        expect(result[:total]).to eq(0.85)
      end

      it 'exempts pills (medical) from basic tax' do
        items = [ { name: 'packet of headache pills', quantity: 1, price: 9.75 } ]
        result = SalesTax::Calculator.calculate(items)

        expect(result[:sales_tax]).to eq(0)
        expect(result[:total]).to eq(9.75)
      end
    end

    context 'import duty (5%) on imported goods' do
      it 'applies import tax only to imported items without basic tax exemption' do
        items = [ { name: 'imported bottle of perfume', quantity: 1, price: 47.50 } ]
        result = SalesTax::Calculator.calculate(items)

        expect(result[:sales_tax]).to eq(7.15)
        expect(result[:total]).to eq(54.65)
      end

      it 'applies import tax only (no basic tax) to imported food' do
        items = [ { name: 'imported box of chocolates', quantity: 1, price: 10.00 } ]
        result = SalesTax::Calculator.calculate(items)

        expect(result[:sales_tax]).to eq(0.50)
        expect(result[:total]).to eq(10.50)
      end
    end

    context 'tax rounding to nearest 0.05' do
      it 'rounds up tax to nearest 0.05' do
        items = [ { name: 'music CD', quantity: 1, price: 14.99 } ]
        result = SalesTax::Calculator.calculate(items)

        expect(result[:sales_tax]).to eq(1.50)
      end
    end

    context 'multiple items' do
      it 'sums tax and totals for multiple items' do
        items = [
          { name: 'book', quantity: 1, price: 12.49 },
          { name: 'music CD', quantity: 1, price: 14.99 },
          { name: 'tshirt', quantity: 1, price: 14.99 }
        ]
        result = SalesTax::Calculator.calculate(items)

        expect(result[:sales_tax]).to eq(3.00)
        expect(result[:total]).to eq(45.47)
      end

      it 'handles quantities' do
        items = [ { name: 'music CD', quantity: 2, price: 14.99 } ]
        result = SalesTax::Calculator.calculate(items)

        expect(result[:sales_tax]).to eq(3.00)
        expect(result[:total]).to eq(32.98)
      end
    end

    context 'example orders' do
      it 'calculates order 2 correctly' do
        items = [
          { name: 'imported box of chocolates', quantity: 1, price: 10.00 },
          { name: 'imported bottle of perfume', quantity: 1, price: 47.50 }
        ]
        result = SalesTax::Calculator.calculate(items)

        expect(result[:sales_tax]).to eq(7.65)
        expect(result[:total]).to eq(65.15)
      end

      it 'calculates order 3 correctly' do
        items = [
          { name: 'imported bottle of perfume', quantity: 1, price: 27.99 },
          { name: 'bottle of perfume', quantity: 1, price: 18.99 },
          { name: 'packet of headache pills', quantity: 1, price: 9.75 },
          { name: 'imported box of chocolates', quantity: 1, price: 11.25 }
        ]
        result = SalesTax::Calculator.calculate(items)

        expect(result[:sales_tax]).to eq(6.70)
        expect(result[:total]).to eq(74.68)
      end
    end

    context 'receipt item details' do
      it 'includes item details in receipt' do
        items = [ { name: 'music CD', quantity: 1, price: 14.99 } ]
        result = SalesTax::Calculator.calculate(items)

        receipt_item = result[:items].first
        expect(receipt_item[:name]).to eq('music CD')
        expect(receipt_item[:quantity]).to eq(1)
        expect(receipt_item[:price]).to eq(16.49)
      end

      it 'includes all items in receipt' do
        items = [
          { name: 'book', quantity: 1, price: 12.49 },
          { name: 'music CD', quantity: 1, price: 14.99 }
        ]
        result = SalesTax::Calculator.calculate(items)

        expect(result[:items].length).to eq(2)
        expect(result[:items][0][:name]).to eq('book')
        expect(result[:items][0][:quantity]).to eq(1)
        expect(result[:items][1][:name]).to eq('music CD')
        expect(result[:items][1][:quantity]).to eq(1)
      end
    end

    context 'edge cases' do
      it 'handles empty items array' do
        items = []
        result = SalesTax::Calculator.calculate(items)

        expect(result[:sales_tax]).to eq(0)
        expect(result[:total]).to eq(0)
        expect(result[:items]).to eq([])
      end

      it 'handles zero price items' do
        items = [ { name: 'free book', quantity: 1, price: 0.00 } ]
        result = SalesTax::Calculator.calculate(items)

        expect(result[:sales_tax]).to eq(0)
        expect(result[:total]).to eq(0)
      end

      it 'is case-insensitive for keywords' do
        items_lower = [ { name: 'imported box of chocolates', quantity: 1, price: 10.00 } ]
        items_upper = [ { name: 'IMPORTED BOX OF CHOCOLATES', quantity: 1, price: 10.00 } ]

        result_lower = SalesTax::Calculator.calculate(items_lower)
        result_upper = SalesTax::Calculator.calculate(items_upper)

        expect(result_lower[:sales_tax]).to eq(result_upper[:sales_tax])
      end
    end
  end
end
