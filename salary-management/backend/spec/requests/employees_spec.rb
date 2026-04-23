require 'rails_helper'

RSpec.describe '/api/v1/employees', type: :request do
  let!(:employee) do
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
  end

  describe 'GET /api/v1/employees' do
    it 'returns all employees' do
      get '/api/v1/employees'
      expect(response).to have_http_status(:ok)

      json = JSON.parse(response.body)
      expect(json['employees'].size).to eq(1)
    end

    it 'supports pagination' do
      get '/api/v1/employees', params: { page: 1, per_page: 10 }
      expect(response).to have_http_status(:ok)
    end

    it 'supports filtering by country' do
      get '/api/v1/employees', params: { country: 'USA' }
      expect(response).to have_http_status(:ok)
    end

    it 'supports search' do
      get '/api/v1/employees', params: { search: 'John' }
      expect(response).to have_http_status(:ok)
    end
  end

  describe 'GET /api/v1/employees/:id' do
    it 'returns a specific employee' do
      get "/api/v1/employees/#{employee.id}"
      expect(response).to have_http_status(:ok)

      json = JSON.parse(response.body)
      expect(json['first_name']).to eq('John')
      expect(json['last_name']).to eq('Doe')
    end

    it 'returns 404 for non-existent employee' do
      get '/api/v1/employees/99999'
      expect(response).to have_http_status(:not_found)
    end
  end

  describe 'POST /api/v1/employees' do
    let(:valid_attributes) do
      {
        employee: {
          first_name: 'Jane',
          last_name: 'Smith',
          email: 'jane.smith@company.com',
          job_title: 'Product Manager',
          department: 'Product',
          country: 'Canada',
          salary: 90000,
          hire_date: Date.today.iso8601
        }
      }
    end

    it 'creates a new employee' do
      expect {
        post '/api/v1/employees', params: valid_attributes
      }.to change(Employee, :count).by(1)

      expect(response).to have_http_status(:created)
      json = JSON.parse(response.body)
      expect(json['first_name']).to eq('Jane')
    end

    it 'returns validation errors for invalid data' do
      post '/api/v1/employees', params: { employee: { first_name: '', salary: 0 } }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe 'PUT /api/v1/employees/:id' do
    let(:update_attributes) do
      {
        employee: {
          job_title: 'Senior Software Engineer',
          salary: 95000
        }
      }
    end

    it 'updates an employee' do
      put "/api/v1/employees/#{employee.id}", params: update_attributes
      expect(response).to have_http_status(:ok)

      employee.reload
      expect(employee.job_title).to eq('Senior Software Engineer')
      expect(employee.salary).to eq(95000)
    end

    it 'returns 404 for non-existent employee' do
      put '/api/v1/employees/99999', params: update_attributes
      expect(response).to have_http_status(:not_found)
    end
  end

  describe 'DELETE /api/v1/employees/:id' do
    it 'deletes an employee' do
      expect {
        delete "/api/v1/employees/#{employee.id}"
      }.to change(Employee, :count).by(-1)

      expect(response).to have_http_status(:no_content)
    end
  end
end
