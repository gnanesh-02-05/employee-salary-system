require 'csv'

puts "Starting seed of #{ENV['SEED_COUNT'] || 10000} employees..."
start_time = Time.now

BATCH_SIZE = 1000
TOTAL_EMPLOYEES = (ENV['SEED_COUNT'] || 10000).to_i

COUNTRIES = [ "USA", "Canada", "UK", "Germany", "France", "Australia", "Japan", "India", "Brazil", "Mexico" ]

DEPARTMENTS = [
  "Engineering", "Sales", "Marketing", "Human Resources", "Finance",
  "Operations", "Product", "Design", "Customer Support", "Legal"
]

JOB_TITLES = {
  "Engineering" => [ "Software Engineer", "Senior Software Engineer", "Staff Engineer", "Principal Engineer", "Engineering Manager", "DevOps Engineer", "QA Engineer", "Data Engineer" ],
  "Sales" => [ "Sales Representative", "Account Executive", "Sales Manager", "Regional Sales Director", "VP of Sales" ],
  "Marketing" => [ "Marketing Coordinator", "Marketing Manager", "Digital Marketing Specialist", "Content Strategist", "Marketing Director" ],
  "Human Resources" => [ "HR Coordinator", "HR Manager", "HR Business Partner", "Recruiter", "Director of HR" ],
  "Finance" => [ "Financial Analyst", "Senior Financial Analyst", "Finance Manager", "Controller", "CFO" ],
  "Operations" => [ "Operations Coordinator", "Operations Manager", "Operations Analyst", "Director of Operations" ],
  "Product" => [ "Product Manager", "Senior Product Manager", "Director of Product", "VP of Product" ],
  "Design" => [ "UX Designer", "UI Designer", "Senior Designer", "Design Lead", "Creative Director" ],
  "Customer Support" => [ "Support Specialist", "Support Manager", "Customer Success Manager", "Support Director" ],
  "Legal" => [ "Legal Counsel", "Senior Legal Counsel", "Compliance Officer", "General Counsel" ]
}.freeze

SALARY_RANGES = {
  "Entry" => 30000..60000,
  "Mid" => 60001..120000,
  "Senior" => 120001..200000,
  "Executive" => 200001..500000
}.freeze

def load_names(file_path)
  File.readlines(file_path).map(&:strip).reject(&:empty?).uniq
end

def generate_salary(job_title)
  base_range = case job_title
  when /Principal|VP|Director|CFO|General Counsel/
    SALARY_RANGES["Executive"]
  when /Staff|Senior|Lead|Manager/
    SALARY_RANGES["Senior"]
  else
    SALARY_RANGES["Entry"]
  end
  rand(base_range)
end

def generate_hire_date
  years_ago = rand(0..20)
  days_ago = rand(0..365)
  Date.today - (years_ago * 365 + days_ago)
end

def generate_email(first_name, last_name, email_set)
  base_email = "#{first_name.downcase}.#{last_name.downcase}@company.com"
  email = base_email

  counter = 1
  while email_set.include?(email)
    email = "#{first_name.downcase}.#{last_name.downcase}#{counter}@company.com"
    counter += 1
  end

  email_set << email
  email
end

seed_dir = File.expand_path('../../lib/seed_data', __FILE__)
first_names = load_names("#{seed_dir}/first_names.txt")
last_names = load_names("#{seed_dir}/last_names.txt")

puts "Loaded #{first_names.length} first names and #{last_names.length} last names"

Employee.delete_all
ActiveRecord::Base.connection.execute("DELETE FROM sqlite_sequence WHERE name='employees'")
puts "Cleared existing employees..."

email_set = Set.new

batches = (TOTAL_EMPLOYEES / BATCH_SIZE).to_i
remainder = TOTAL_EMPLOYEES % BATCH_SIZE

(batches.times).each do |batch_num|
  employees_data = BATCH_SIZE.times.map do |i|
    idx = batch_num * BATCH_SIZE + i
    first_name = first_names[idx % first_names.length]
    last_name = last_names[idx % last_names.length]
    department = DEPARTMENTS.sample
    job_title = JOB_TITLES[department].sample
    country = COUNTRIES.sample

    {
      first_name: first_name,
      last_name: last_name,
      email: generate_email(first_name, last_name, email_set),
      job_title: job_title,
      department: department,
      country: country,
      salary: generate_salary(job_title),
      hire_date: generate_hire_date,
      created_at: Time.now,
      updated_at: Time.now
    }
  end
  Employee.insert_all!(employees_data)
end

if remainder > 0
  start_idx = batches * BATCH_SIZE
  employees_data = remainder.times.map do |i|
    idx = start_idx + i
    first_name = first_names[idx % first_names.length]
    last_name = last_names[idx % last_names.length]
    department = DEPARTMENTS.sample
    job_title = JOB_TITLES[department].sample
    country = COUNTRIES.sample

    {
      first_name: first_name,
      last_name: last_name,
      email: generate_email(first_name, last_name, email_set),
      job_title: job_title,
      department: department,
      country: country,
      salary: generate_salary(job_title),
      hire_date: generate_hire_date,
      created_at: Time.now,
      updated_at: Time.now
    }
  end
  Employee.insert_all!(employees_data)
end

duration = Time.now - start_time
puts "Seeded #{TOTAL_EMPLOYEES} employees in #{duration.round(2)} seconds (#{(TOTAL_EMPLOYEES / duration).round(0)} employees/second)"
