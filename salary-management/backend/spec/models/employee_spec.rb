require 'rails_helper'

RSpec.describe Employee, type: :model do
  subject do
    described_class.new(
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

  describe 'validations' do
    it 'is valid with all required attributes' do
      expect(subject).to be_valid
    end

    it 'is invalid without first_name' do
      subject.first_name = nil
      expect(subject).to_not be_valid
    end

    it 'is invalid without last_name' do
      subject.last_name = nil
      expect(subject).to_not be_valid
    end

    it 'auto-generates email when blank' do
      subject.email = nil
      subject.valid?
      expect(subject.email).to be_present
    end

    it 'is invalid with duplicate email' do
      subject.save!
      duplicate = described_class.new(
        first_name: 'Jane',
        last_name: 'Doe',
        email: 'john.doe@company.com',
        job_title: 'Engineer',
        department: 'Engineering',
        country: 'USA',
        salary: 60000,
        hire_date: Date.today
      )
      expect(duplicate).to_not be_valid
    end

    it 'is invalid without job_title' do
      subject.job_title = nil
      expect(subject).to_not be_valid
    end

    it 'is invalid without country' do
      subject.country = nil
      expect(subject).to_not be_valid
    end

    it 'is invalid with zero salary' do
      subject.salary = 0
      expect(subject).to_not be_valid
    end

    it 'is invalid with negative salary' do
      subject.salary = -1000
      expect(subject).to_not be_valid
    end
  end

  describe '#full_name' do
    it 'returns first and last name combined' do
      expect(subject.full_name).to eq('John Doe')
    end
  end

  describe '#years_of_tenure' do
    it 'calculates years of tenure correctly' do
      subject.hire_date = 5.years.ago.to_date
      expect(subject.years_of_tenure).to eq(5)
    end
  end

  describe '#salary_category' do
    it 'returns Entry for salary <= 50000' do
      subject.salary = 40000
      expect(subject.salary_category).to eq('Entry')
    end

    it 'returns Mid for salary 50001-100000' do
      subject.salary = 75000
      expect(subject.salary_category).to eq('Mid')
    end

    it 'returns Senior for salary 100001-200000' do
      subject.salary = 150000
      expect(subject.salary_category).to eq('Senior')
    end

    it 'returns Executive for salary > 200000' do
      subject.salary = 250000
      expect(subject.salary_category).to eq('Executive')
    end
  end
end
