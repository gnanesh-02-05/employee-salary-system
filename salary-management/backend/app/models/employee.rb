class Employee < ApplicationRecord
  before_validation :set_email_if_blank

  validates :first_name, presence: true
  validates :last_name, presence: true
  validates :email, presence: true, uniqueness: true
  validates :job_title, presence: true
  validates :country, presence: true
  validates :salary, presence: true, numericality: { greater_than: 0 }
  validates :hire_date, presence: true

  scope :by_country, ->(country) { where(country: country) if country.present? }
  scope :by_job_title, ->(job_title) { where(job_title: job_title) if job_title.present? }

  def full_name
    "#{first_name} #{last_name}"
  end

  def years_of_tenure
    return 0 unless hire_date
    ((Date.current - hire_date) / 365).to_i
  end

  def salary_category
    case salary
    when 0..50000 then "Entry"
    when 50001..100000 then "Mid"
    when 100001..200000 then "Senior"
    else "Executive"
    end
  end

  private

  def set_email_if_blank
    return unless first_name.present? && last_name.present?
    self.email ||= "#{first_name.downcase}.#{last_name.downcase}@company.com"
  end
end
