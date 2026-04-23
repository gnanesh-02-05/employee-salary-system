export interface Employee {
  id: number;
  first_name: string;
  last_name: string;
  full_name: string;
  email: string;
  job_title: string;
  department: string;
  country: string;
  salary: number;
  hire_date: string;
  years_of_tenure: number;
  salary_category: string;
  created_at: string;
  updated_at: string;
}

export interface EmployeeListResponse {
  employees: Employee[];
  total: number;
  page: number;
  per_page: number;
}

export interface EmployeeFilters {
  search?: string;
  country?: string;
  job_title?: string;
  department?: string;
  sort_by?: string;
  sort_order?: 'asc' | 'desc';
  page?: number;
  per_page?: number;
}

export interface SalaryByCountry {
  country: string;
  employee_count: number;
  min_salary: number;
  max_salary: number;
  avg_salary: number;
  total_salary: number;
}

export interface SalaryByJobTitle {
  job_title: string;
  employee_count: number;
  avg_salary: number;
}

export interface TotalPayrollByCountry {
  country: string;
  total_payroll: number;
}

export interface EmployeeCount {
  country: string;
  count: number;
}

export interface JobTitleCount {
  job_title: string;
  count: number;
}

export interface OverallStats {
  total_employees: number;
  total_payroll: number;
  avg_salary: number;
  min_salary: number;
  max_salary: number;
  countries: number;
  job_titles: number;
  departments: number;
}

export interface Insights {
  salary_by_country: SalaryByCountry[];
  salary_by_title: SalaryByJobTitle[];
  total_payroll: TotalPayrollByCountry[];
  employee_count: EmployeeCount[];
  job_title_count: JobTitleCount[];
  overall_stats: OverallStats;
}