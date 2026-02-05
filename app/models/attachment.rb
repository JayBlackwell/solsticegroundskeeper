class Attachment < ApplicationRecord
  # Associations
  belongs_to :attachable, polymorphic: true
  belongs_to :uploaded_by, polymorphic: true, optional: true

  # Validations
  validates :attachable_type, presence: true, length: { maximum: 100 }
  validates :attachable_id, presence: true
  validates :file_name, presence: true, length: { maximum: 255 }
  validates :file_url, presence: true, length: { maximum: 500 }
  validates :file_type, length: { maximum: 100 }, allow_blank: true
  validates :file_size_bytes, numericality: { only_integer: true, greater_than: 0 }, allow_nil: true
  validates :uploaded_by_type, length: { maximum: 100 }, allow_blank: true

  # Scopes
  default_scope { where(deleted_at: nil) }
  scope :for_attachable, ->(attachable_type, attachable_id) {
    where(attachable_type: attachable_type, attachable_id: attachable_id)
  }
  scope :by_file_type, ->(file_type) { where(file_type: file_type) }
  scope :images, -> { where(file_type: [ "image/jpeg", "image/png", "image/gif", "image/webp" ]) }
  scope :pdfs, -> { where(file_type: "application/pdf") }
  scope :documents, -> { where(file_type: [ "application/pdf", "application/msword", "application/vnd.openxmlformats-officedocument.wordprocessingml.document" ]) }
  scope :ordered, -> { order(created_at: :desc) }

  # Instance methods
  def soft_delete
    update(deleted_at: Time.current)
  end

  def restore
    update(deleted_at: nil)
  end

  def file_size_mb
    return nil unless file_size_bytes
    (file_size_bytes / 1_048_576.0).round(2)
  end

  def file_size_kb
    return nil unless file_size_bytes
    (file_size_bytes / 1024.0).round(2)
  end

  def file_size_human
    return "Unknown size" unless file_size_bytes

    if file_size_bytes < 1024
      "#{file_size_bytes} B"
    elsif file_size_bytes < 1_048_576
      "#{file_size_kb} KB"
    else
      "#{file_size_mb} MB"
    end
  end

  def image?
    file_type&.start_with?("image/")
  end

  def pdf?
    file_type == "application/pdf"
  end

  def document?
    return false unless file_type
    file_type.start_with?("application/") && !image?
  end
end
