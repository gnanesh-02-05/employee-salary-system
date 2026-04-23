module Api
  module V1
    class InsightsController < ApplicationController
      def index
        results = {
          salary_by_country: salary_by_country,
          salary_by_title: salary_by_title_in_country,
          total_payroll: total_payroll_by_country,
          employee_count: employee_count_by_country,
          job_title_count: employee_count_by_job_title,
          overall_stats: overall_stats
        }

        render json: results
      end

      private

      def salary_by_country
        Employee.group(:country)
          .select("country, COUNT(*) as count, MIN(salary) as min_salary, MAX(salary) as max_salary, AVG(salary) as avg_salary, SUM(salary) as total_salary")
          .map { |e|
            {
              country: e.country,
              employee_count: e.count,
              min_salary: e.min_salary.to_f,
              max_salary: e.max_salary.to_f,
              avg_salary: e.avg_salary&.round(2),
              total_salary: e.total_salary.to_f
            }
          }
      end

      def salary_by_title_in_country
        return [] unless params[:country].present?

        Employee.where(country: params[:country])
          .group(:job_title)
          .select("job_title, COUNT(*) as count, AVG(salary) as avg_salary")
          .order("avg_salary DESC")
          .map { |e|
            {
              job_title: e.job_title,
              employee_count: e.count,
              avg_salary: e.avg_salary&.round(2)
            }
          }
      end

      def total_payroll_by_country
        Employee.group(:country)
          .select("country, SUM(salary) as total")
          .map { |e|
            {
              country: e.country,
              total_payroll: e.total.to_f
            }
          }
      end

      def employee_count_by_country
        Employee.group(:country)
          .count
          .map { |k, v| { country: k, count: v } }
      end

      def employee_count_by_job_title
        Employee.group(:job_title)
          .order(Arel.sql("COUNT(*) DESC"))
          .limit(20)
          .count
          .map { |k, v| { job_title: k, count: v } }
      end

      def overall_stats
        {
          total_employees: Employee.count,
          total_payroll: Employee.sum(:salary).to_f,
          avg_salary: Employee.average(:salary)&.round(2),
          min_salary: Employee.minimum(:salary).to_f,
          max_salary: Employee.maximum(:salary).to_f,
          countries: Employee.select(:country).distinct.count,
          job_titles: Employee.select(:job_title).distinct.count,
          departments: Employee.select(:department).distinct.count
        }
      end
    end
  end
end
