# sales-tax-api

Rails API to calculate sales tax on orders.

## API Endpoint

`POST /api/v1/orders`

## Request Structure

Send a JSON payload with an `items` array:

```json
{
  "items": [
    {
      "name": "book",
      "quantity": 1,
      "price": 12.49
    },
    {
      "name": "music CD",
      "quantity": 1,
      "price": 14.99
    },
    {
      "name": "chocolate bar",
      "quantity": 1,
      "price": 0.85
    }
  ]
}
```

### Item Fields

- `name` (string, required): The name of the item
- `quantity` (integer, required): The quantity of items (must be a positive integer)
- `price` (number, required): The unit price of the item (must be non-negative)

## Response Structure

Returns a JSON receipt with tax calculations:

```json
{
  "items": [
    {
      "name": "book",
      "quantity": 1,
      "price": 12.49
    },
    {
      "name": "music CD",
      "quantity": 1,
      "price": 16.49
    },
    {
      "name": "chocolate bar",
      "quantity": 1,
      "price": 0.85
    }
  ],
  "sales_tax": 1.50,
  "total": 29.83
}
```

### Response Fields

- `items`: Array of receipt items
  - `name`: The item name
  - `quantity`: The item quantity
  - `price`: The total price including tax for this line item
- `sales_tax`: Total sales tax for the order
- `total`: Grand total including all items and tax

## Tax Rules

- **Basic Sales Tax**: 10% on all goods except books, food, and medical products
- **Import Duty**: 5% on all imported goods (no exemptions)
- **Tax Rounding**: Sales tax is rounded up to the nearest $0.05

Items are categorized based on keywords in the name:
- Books: name contains "book"
- Food: name contains "chocolate"
- Medical: name contains "pill"
- Imported: name contains "imported"

## Error Responses

Validation errors return a 422 status with an errors array:

```json
{
  "errors": [
    "items[0].name is required",
    "items[0].quantity must be a positive integer"
  ]
}
```
