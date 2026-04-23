module Api
  module V1
    class EmployeesController < ApplicationController
      before_action :set_employee, only: [ :show, :update, :destroy ]

      def index
        employees = Employee.all
        employees = apply_filters(employees)
        employees = apply_sort(employees)

        @page = (params[:page] || 1).to_i
        @per_page = (params[:per_page] || 25).to_i
        @offset = (@page - 1) * @per_page

        paginated_employees = employees.limit(@per_page).offset(@offset)

        render json: {
          employees: paginated_employees.map { |e| employee_json(e) },
          total: employees.count,
          page: @page,
          per_page: @per_page
        }
      end

      def show
        render json: employee_json(@employee)
      end

      def create
        employee = Employee.new(employee_params)

        if employee.save
          render json: employee_json(employee), status: :created
        else
          render json: { errors: employee.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def update
        if @employee.update(employee_params)
          render json: employee_json(@employee)
        else
          render json: { errors: @employee.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def destroy
        @employee.destroy
        head :no_content
      end

      private

      def set_employee
        @employee = Employee.find(params[:id])
      end

      def employee_params
        params.require(:employee).permit(
          :first_name, :last_name, :email, :job_title,
          :department, :country, :salary, :hire_date
        )
      end

      def employee_json(employee)
        {
          id: employee.id,
          first_name: employee.first_name,
          last_name: employee.last_name,
          full_name: employee.full_name,
          email: employee.email,
          job_title: employee.job_title,
          department: employee.department,
          country: employee.country,
          salary: employee.salary.to_f,
          hire_date: employee.hire_date,
          years_of_tenure: employee.years_of_tenure,
          salary_category: employee.salary_category,
          created_at: employee.created_at,
          updated_at: employee.updated_at
        }
      end

      def apply_filters(employees)
        employees = employees.where(country: params[:country]) if params[:country].present?
        employees = employees.where(job_title: params[:job_title]) if params[:job_title].present?
        employees = employees.where(department: params[:department]) if params[:department].present?

        if params[:search].present?
          search_term = "%#{params[:search]}%"
          employees = employees.where(
            "first_name LIKE ? OR last_name LIKE ? OR email LIKE ? OR job_title LIKE ?",
            search_term, search_term, search_term, search_term
          )
        end

        employees
      end

      def apply_sort(employees)
        sort_field = params[:sort_by] || "id"
        sort_order = params[:sort_order] || "asc"

        valid_fields = %w[id first_name last_name job_title country salary hire_date created_at]
        return employees unless valid_fields.include?(sort_field)

        employees.order("#{sort_field} #{sort_order}")
      end
    end
  end
end
