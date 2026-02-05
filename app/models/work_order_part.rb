class WorkOrderPart < ApplicationRecord
  # Associations
  belongs_to :work_order
  belongs_to :inventory_item, optional: true

  # Validations
  validates :work_order_id, presence: true
  validates :part_name, presence: true, length: { maximum: 200 }
  validates :part_number, length: { maximum: 100 }, allow_blank: true
  validates :quantity, presence: true, numericality: { only_integer: true, greater_than: 0 }
  validates :unit_cost, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :total_cost, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true

  # Callbacks
  before_save :calculate_total_cost
  after_save :update_work_order_parts_cost
  after_destroy :update_work_order_parts_cost

  # Instance methods
  def calculate_total_cost
    return unless unit_cost && quantity
    self.total_cost = unit_cost * quantity
  end

  private

  def update_work_order_parts_cost
    return unless work_order

    total = work_order.work_order_parts.sum(:total_cost)
    work_order.update_column(:parts_cost, total)
    work_order.calculate_total_cost
    work_order.save
  end
end
