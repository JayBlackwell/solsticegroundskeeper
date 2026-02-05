class InventoryItem < ApplicationRecord
  # Associations
  has_many :work_order_parts, dependent: :nullify

  # Validations
  validates :name, presence: true, length: { maximum: 200 }
  validates :part_number, length: { maximum: 100 }, allow_blank: true
  validates :sku, length: { maximum: 50 }, allow_blank: true
  validates :category, length: { maximum: 100 }, allow_blank: true
  validates :supplier_name, length: { maximum: 200 }, allow_blank: true
  validates :supplier_part_number, length: { maximum: 100 }, allow_blank: true
  validates :quantity_on_hand, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :reorder_point, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :reorder_quantity, numericality: { only_integer: true, greater_than_or_equal_to: 1 }
  validates :unit_cost, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :cost_currency, length: { maximum: 3 }
  validates :location, length: { maximum: 100 }, allow_blank: true
  validates :photo_url, length: { maximum: 500 }, allow_blank: true

  # Scopes
  default_scope { where(deleted_at: nil) }
  scope :active, -> { where(is_active: true) }
  scope :low_stock, -> { where("quantity_on_hand <= reorder_point") }
  scope :out_of_stock, -> { where(quantity_on_hand: 0) }
  scope :in_stock, -> { where("quantity_on_hand > 0") }
  scope :with_low_stock_alert, -> { where(low_stock_alert: true) }
  scope :by_category, ->(category) { where(category: category) }
  scope :by_supplier, ->(supplier_name) { where(supplier_name: supplier_name) }
  scope :by_location, ->(location) { where(location: location) }
  scope :search_by_name, ->(query) { where("name ILIKE ?", "%#{query}%") }
  scope :search_by_part_number, ->(query) { where("part_number ILIKE ?", "%#{query}%") }
  scope :ordered, -> { order(name: :asc) }

  # Instance methods
  def soft_delete
    update(deleted_at: Time.current, is_active: false)
  end

  def restore
    update(deleted_at: nil, is_active: true)
  end

  def low_stock?
    quantity_on_hand <= reorder_point
  end

  def out_of_stock?
    quantity_on_hand.zero?
  end

  def add_stock(quantity)
    update(quantity_on_hand: quantity_on_hand + quantity, low_stock_alert: false)
  end

  def remove_stock(quantity)
    return false if quantity > quantity_on_hand

    new_quantity = quantity_on_hand - quantity
    alert = new_quantity <= reorder_point
    update(quantity_on_hand: new_quantity, low_stock_alert: alert)
  end

  def set_stock(quantity)
    alert = quantity <= reorder_point
    update(quantity_on_hand: quantity, low_stock_alert: alert)
  end

  def stock_value
    return 0 unless unit_cost
    quantity_on_hand * unit_cost
  end

  def reorder_needed?
    quantity_on_hand <= reorder_point
  end
end
