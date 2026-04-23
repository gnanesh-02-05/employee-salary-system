require 'rails_helper'

RSpec.describe '/api/v1/insights', type: :request do
  before do
    Employee.create!(
      first_name: 'John',
      last_name: 'Doe',
      email: 'john.doe@company.com',
      job_title: 'Software Engineer',
      department: 'Engineering',
      country: 'USA',
      salary: 75000,
      hire_date: Date.today
    )
    Employee.create!(
      first_name: 'Jane',
      last_name: 'Smith',
      email: 'jane.smith@company.com',
      job_title: 'Senior Software Engineer',
      department: 'Engineering',
      country: 'USA',
      salary: 100000,
      hire_date: Date.today
    )
    Employee.create!(
      first_name: 'Bob',
      last_name: 'Wilson',
      email: 'bob.wilson@company.com',
      job_title: 'Sales Representative',
      department: 'Sales',
      country: 'Canada',
      salary: 50000,
      hire_date: Date.today
    )
  end

  describe 'GET /api/v1/insights' do
    it 'returns salary insights' do
      get '/api/v1/insights'
      expect(response).to have_http_status(:ok)

      json = JSON.parse(response.body)
      expect(json).to have_key('salary_by_country')
      expect(json).to have_key('salary_by_title')
      expect(json).to have_key('overall_stats')
    end

    it 'shows correct salary by country' do
      get '/api/v1/insights'
      json = JSON.parse(response.body)

      usa_data = json['salary_by_country'].find { |c| c['country'] == 'USA' }
      expect(usa_data['employee_count']).to eq(2)
      expect(usa_data['min_salary']).to eq(75000)
      expect(usa_data['max_salary']).to eq(100000)
    end

    it 'shows overall stats' do
      get '/api/v1/insights'
      json = JSON.parse(response.body)

      expect(json['overall_stats']['total_employees']).to eq(3)
      expect(json['overall_stats']['total_payroll']).to eq(225000)
    end

    it 'filters by country for job title insights' do
      get '/api/v1/insights', params: { country: 'USA' }
      expect(response).to have_http_status(:ok)

      json = JSON.parse(response.body)
      expect(json['salary_by_title']).to be_present
    end
  end
end
