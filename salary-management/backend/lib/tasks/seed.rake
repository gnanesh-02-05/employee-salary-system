require "csv"

class SeedEmployees
  BATCH_SIZE = 1000
  TOTAL_EMPLOYEES = 10000

  COUNTRIES = [ "USA", "Canada", "UK", "Germany", "France", "Australia", "Japan", "India", "Brazil", "Mexico" ]

  DEPARTMENTS = [
    "Engineering",
    "Sales",
    "Marketing",
    "Human Resources",
    "Finance",
    "Operations",
    "Product",
    "Design",
    "Customer Support",
    "Legal"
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

  def self.run
    puts "Starting seed of #{TOTAL_EMPLOYEES} employees..."
    start_time = Time.now

    seed_dir = File.expand_path("../../lib/seed_data", __dir__)
    first_names = load_names("#{seed_dir}/first_names.txt")
    last_names = load_names("#{seed_dir}/last_names.txt")

    puts "Loaded #{first_names.length} first names and #{last_names.length} last names"

    clear_existing_employees

    batches = (TOTAL_EMPLOYEES / BATCH_SIZE).to_i
    remainder = TOTAL_EMPLOYEES % BATCH_SIZE

    batches.times do |batch_num|
      employees_data = generate_batch(
        batch_num * BATCH_SIZE,
        BATCH_SIZE,
        first_names,
        last_names
      )
      Employee.insert_all!(employees_data)
      print_progress(batch_num + 1, batches + (remainder > 0 ? 1 : 0))
    end

    if remainder > 0
      employees_data = generate_batch(
        batches * BATCH_SIZE,
        remainder,
        first_names,
        last_names
      )
      Employee.insert_all!(employees_data)
    end

    duration = Time.now - start_time
    puts "\n✓ Seeded #{TOTAL_EMPLOYEES} employees in #{duration.round(2)} seconds"
    puts "  Rate: #{(TOTAL_EMPLOYEES / duration).round(0)} employees/second"
  end

  def self.load_names(file_path)
    File.readlines(file_path)
      .map(&:strip)
      .reject(&:empty?)
      .uniq
  end

  def self.clear_existing_employees
    puts "Clearing existing employees..."
    Employee.delete_all
    ActiveRecord::Base.connection.execute("DELETE FROM sqlite_sequence WHERE name='employees'")
  end

  def self.generate_batch(start_index, count, first_names, last_names)
    email_set = Set.new

    count.times.map do |i|
      first_name = first_names[(start_index + i) % first_names.length]
      last_name = last_names[(start_index + i) % last_names.length]
      department = DEPARTMENTS.sample
      job_title = JOB_TITLES[department].sample
      country = COUNTRIES.sample

      salary = generate_salary(job_title, department)
      hire_date = generate_hire_date
      email = generate_email(first_name, last_name, email_set)

      {
        first_name: first_name,
        last_name: last_name,
        email: email,
        job_title: job_title,
        department: department,
        country: country,
        salary: salary,
        hire_date: hire_date,
        created_at: Time.now,
        updated_at: Time.now
      }
    end
  end

  def self.generate_salary(job_title, department)
    base_range = case job_title
    when /Principal|VP|Director|CFO|General Counsel/
      SALARY_RANGES["Executive"]
    when /Staff|Senior|Lead|Manager/
      SALARY_RANGES["Senior"]
    when /Manager/
      SALARY_RANGES["Mid"]
    else
      SALARY_RANGES["Entry"]
    end

    rand(base_range)
  end

  def self.generate_hire_date
    years_ago = rand(0..20)
    days_ago = rand(0..365)
    Date.today - (years_ago * 365 + days_ago)
  end

  def self.generate_email(first_name, last_name, email_set)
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

  def self.print_progress(current, total)
    percent = (current * 100) / total
    print "\rProgress: ["
    print "=" * (percent / 5)
    print " " * (20 - percent / 5)
    print "] #{percent}% (#{current}/#{total})"
    $stdout.flush
  end
end

SeedEmployees.run if __FILE__ == $0
