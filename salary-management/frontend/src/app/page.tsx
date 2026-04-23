'use client';

import { useState } from 'react';
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { employeesApi } from '@/lib/api';
import type { Employee, EmployeeFilters } from '@/types';
import { Search, Plus, ChevronLeft, ChevronRight, Pencil, Trash2, X } from 'lucide-react';

interface EmployeeFormData {
  first_name: string;
  last_name: string;
  email: string;
  job_title: string;
  department: string;
  country: string;
  salary: string;
  hire_date: string;
}

const initialFormData: EmployeeFormData = {
  first_name: '',
  last_name: '',
  email: '',
  job_title: '',
  department: '',
  country: '',
  salary: '',
  hire_date: new Date().toISOString().split('T')[0],
};

const DEPARTMENTS = [
  'Engineering', 'Sales', 'Marketing', 'Human Resources', 'Finance',
  'Operations', 'Product', 'Design', 'Customer Support', 'Legal'
];

const COUNTRIES = [
  'USA', 'Canada', 'UK', 'Germany', 'France', 'Australia', 'Japan', 'India', 'Brazil', 'Mexico'
];

const JOB_TITLES = [
  'Software Engineer', 'Senior Software Engineer', 'Staff Engineer', 'Principal Engineer',
  'Engineering Manager', 'Sales Representative', 'Account Executive', 'Sales Manager',
  'Marketing Coordinator', 'Marketing Manager', 'HR Coordinator', 'HR Manager',
  'Financial Analyst', 'Finance Manager', 'Operations Coordinator', 'Operations Manager',
  'Product Manager', 'UX Designer', 'UI Designer', 'Support Specialist'
];

export default function EmployeesPage() {
  const queryClient = useQueryClient();
  const [filters, setFilters] = useState<EmployeeFilters>({
    page: 1,
    per_page: 25,
    search: '',
    country: '',
    sort_by: 'id',
    sort_order: 'desc',
  });
  const [showModal, setShowModal] = useState(false);
  const [editingEmployee, setEditingEmployee] = useState<Employee | null>(null);
  const [formData, setFormData] = useState<EmployeeFormData>(initialFormData);
  const [deleteId, setDeleteId] = useState<number | null>(null);

  const { data, isLoading, error } = useQuery({
    queryKey: ['employees', filters],
    queryFn: () => employeesApi.list(filters),
  });

  const createMutation = useMutation({
    mutationFn: (data: Partial<Employee>) => employeesApi.create(data),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['employees'] });
      setShowModal(false);
      setFormData(initialFormData);
    },
  });

  const updateMutation = useMutation({
    mutationFn: ({ id, data }: { id: number; data: Partial<Employee> }) => 
      employeesApi.update(id, data),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['employees'] });
      setShowModal(false);
      setEditingEmployee(null);
      setFormData(initialFormData);
    },
  });

  const deleteMutation = useMutation({
    mutationFn: (id: number) => employeesApi.delete(id),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['employees'] });
      setDeleteId(null);
    },
  });

  const handleSearch = (e: React.FormEvent) => {
    e.preventDefault();
    setFilters({ ...filters, page: 1 });
  };

  const handlePageChange = (newPage: number) => {
    setFilters({ ...filters, page: newPage });
  };

  const openCreateModal = () => {
    setEditingEmployee(null);
    setFormData(initialFormData);
    setShowModal(true);
  };

  const openEditModal = (employee: Employee) => {
    setEditingEmployee(employee);
    setFormData({
      first_name: employee.first_name,
      last_name: employee.last_name,
      email: employee.email,
      job_title: employee.job_title,
      department: employee.department,
      country: employee.country,
      salary: String(employee.salary),
      hire_date: employee.hire_date,
    });
    setShowModal(true);
  };

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    const employeeData = {
      ...formData,
      salary: parseFloat(formData.salary),
    };
    
    if (editingEmployee) {
      updateMutation.mutate({ id: editingEmployee.id, data: employeeData });
    } else {
      createMutation.mutate(employeeData);
    }
  };

  const handleDelete = (id: number) => {
    setDeleteId(id);
  };

  const confirmDelete = () => {
    if (deleteId) {
      deleteMutation.mutate(deleteId);
    }
  };

  const formatSalary = (salary: number) => {
    return new Intl.NumberFormat('en-US', {
      style: 'currency',
      currency: 'USD',
      maximumFractionDigits: 0,
    }).format(salary);
  };

  return (
    <div>
      <div className="flex items-center justify-between mb-4">
        <h1 style={{ fontSize: '1.5rem', fontWeight: 700 }}>Employees</h1>
        <button className="btn btn-primary flex gap-2" onClick={openCreateModal}>
          <Plus size={18} />
          Add Employee
        </button>
      </div>

      <div className="card mb-4">
        <form onSubmit={handleSearch} className="flex gap-4 items-end">
          <div className="form-group" style={{ flex: 1, marginBottom: 0 }}>
            <label className="form-label">Search</label>
            <div className="flex gap-2">
              <input
                type="text"
                className="input"
                placeholder="Search by name, email, job title..."
                value={filters.search}
                onChange={(e) => setFilters({ ...filters, search: e.target.value })}
              />
              <button type="submit" className="btn btn-primary">
                <Search size={18} />
              </button>
            </div>
          </div>
          <div className="form-group" style={{ width: 150, marginBottom: 0 }}>
            <label className="form-label">Country</label>
            <select
              className="select"
              value={filters.country}
              onChange={(e) => setFilters({ ...filters, country: e.target.value, page: 1 })}
            >
              <option value="">All</option>
              {COUNTRIES.map(c => <option key={c} value={c}>{c}</option>)}
            </select>
          </div>
          <div className="form-group" style={{ width: 150, marginBottom: 0 }}>
            <label className="form-label">Sort By</label>
            <select
              className="select"
              value={filters.sort_by}
              onChange={(e) => setFilters({ ...filters, sort_by: e.target.value })}
            >
              <option value="id">ID</option>
              <option value="first_name">Name</option>
              <option value="salary">Salary</option>
              <option value="hire_date">Hire Date</option>
            </select>
          </div>
        </form>
      </div>

      {isLoading ? (
        <div className="card">Loading...</div>
      ) : error ? (
        <div className="card">Error loading employees</div>
      ) : (
        <>
          <div className="card">
            <table className="table">
              <thead>
                <tr>
                  <th>Name</th>
                  <th>Email</th>
                  <th>Job Title</th>
                  <th>Department</th>
                  <th>Country</th>
                  <th>Salary</th>
                  <th>Actions</th>
                </tr>
              </thead>
              <tbody>
                {data?.employees.map((emp: Employee) => (
                  <tr key={emp.id}>
                    <td>{emp.full_name}</td>
                    <td className="text-muted text-sm">{emp.email}</td>
                    <td>{emp.job_title}</td>
                    <td>{emp.department}</td>
                    <td>
                      <span className="badge badge-secondary">{emp.country}</span>
                    </td>
                    <td>{formatSalary(emp.salary)}</td>
                    <td>
                      <div className="flex gap-2">
                        <button
                          className="btn btn-outline"
                          style={{ padding: '0.25rem' }}
                          onClick={() => openEditModal(emp)}
                        >
                          <Pencil size={16} />
                        </button>
                        <button
                          className="btn btn-outline btn-danger"
                          style={{ padding: '0.25rem' }}
                          onClick={() => handleDelete(emp.id)}
                        >
                          <Trash2 size={16} />
                        </button>
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>

          <div className="flex items-center justify-between mt-4">
            <div className="text-muted text-sm">
              Showing {((filters.page! - 1) * (filters.per_page || 25)) + 1} to{' '}
              {Math.min(filters.page! * (filters.per_page || 25), data?.total || 0)} of{' '}
              {data?.total || 0} employees
            </div>
            <div className="flex gap-2">
              <button
                className="btn btn-secondary"
                disabled={filters.page === 1}
                onClick={() => handlePageChange(filters.page! - 1)}
              >
                <ChevronLeft size={18} />
              </button>
              <span className="flex items-center px-3">
                Page {filters.page} of {Math.ceil((data?.total || 0) / (filters.per_page || 25))}
              </span>
              <button
                className="btn btn-secondary"
                disabled={filters.page! >= Math.ceil((data?.total || 0) / (filters.per_page || 25))}
                onClick={() => handlePageChange(filters.page! + 1)}
              >
                <ChevronRight size={18} />
              </button>
            </div>
          </div>
        </>
      )}

      {showModal && (
        <div className="modal-overlay" onClick={() => setShowModal(false)}>
          <div className="modal-content" onClick={(e) => e.stopPropagation()}>
            <div className="flex items-center justify-between mb-4">
              <h2 style={{ fontSize: '1.25rem', fontWeight: 600 }}>
                {editingEmployee ? 'Edit Employee' : 'Add Employee'}
              </h2>
              <button className="btn btn-outline" onClick={() => setShowModal(false)}>
                <X size={18} />
              </button>
            </div>
            <form onSubmit={handleSubmit}>
              <div className="grid grid-cols-2 gap-4">
                <div className="form-group">
                  <label className="form-label">First Name *</label>
                  <input
                    type="text"
                    className="input"
                    value={formData.first_name}
                    onChange={(e) => setFormData({ ...formData, first_name: e.target.value })}
                    required
                  />
                </div>
                <div className="form-group">
                  <label className="form-label">Last Name *</label>
                  <input
                    type="text"
                    className="input"
                    value={formData.last_name}
                    onChange={(e) => setFormData({ ...formData, last_name: e.target.value })}
                    required
                  />
                </div>
              </div>
              <div className="form-group">
                <label className="form-label">Email *</label>
                <input
                  type="email"
                  className="input"
                  value={formData.email}
                  onChange={(e) => setFormData({ ...formData, email: e.target.value })}
                  required
                />
              </div>
              <div className="grid grid-cols-2 gap-4">
                <div className="form-group">
                  <label className="form-label">Job Title *</label>
                  <select
                    className="select"
                    value={formData.job_title}
                    onChange={(e) => setFormData({ ...formData, job_title: e.target.value })}
                    required
                  >
                    <option value="">Select...</option>
                    {JOB_TITLES.map(t => <option key={t} value={t}>{t}</option>)}
                  </select>
                </div>
                <div className="form-group">
                  <label className="form-label">Department *</label>
                  <select
                    className="select"
                    value={formData.department}
                    onChange={(e) => setFormData({ ...formData, department: e.target.value })}
                    required
                  >
                    <option value="">Select...</option>
                    {DEPARTMENTS.map(d => <option key={d} value={d}>{d}</option>)}
                  </select>
                </div>
              </div>
              <div className="grid grid-cols-2 gap-4">
                <div className="form-group">
                  <label className="form-label">Country *</label>
                  <select
                    className="select"
                    value={formData.country}
                    onChange={(e) => setFormData({ ...formData, country: e.target.value })}
                    required
                  >
                    <option value="">Select...</option>
                    {COUNTRIES.map(c => <option key={c} value={c}>{c}</option>)}
                  </select>
                </div>
                <div className="form-group">
                  <label className="form-label">Salary *</label>
                  <input
                    type="number"
                    className="input"
                    value={formData.salary}
                    onChange={(e) => setFormData({ ...formData, salary: e.target.value })}
                    required
                    min="0"
                  />
                </div>
              </div>
              <div className="form-group">
                <label className="form-label">Hire Date *</label>
                <input
                  type="date"
                  className="input"
                  value={formData.hire_date}
                  onChange={(e) => setFormData({ ...formData, hire_date: e.target.value })}
                  required
                />
              </div>
              <div className="flex gap-2 justify-end mt-4">
                <button
                  type="button"
                  className="btn btn-secondary"
                  onClick={() => setShowModal(false)}
                >
                  Cancel
                </button>
                <button
                  type="submit"
                  className="btn btn-primary"
                  disabled={createMutation.isPending || updateMutation.isPending}
                >
                  {editingEmployee ? 'Update' : 'Create'}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}

      {deleteId && (
        <div className="modal-overlay" onClick={() => setDeleteId(null)}>
          <div className="modal-content" onClick={(e) => e.stopPropagation()}>
            <h2 style={{ fontSize: '1.25rem', fontWeight: 600, marginBottom: '1rem' }}>
              Delete Employee
            </h2>
            <p className="mb-4">Are you sure you want to delete this employee?</p>
            <div className="flex gap-2 justify-end">
              <button className="btn btn-secondary" onClick={() => setDeleteId(null)}>
                Cancel
              </button>
              <button
                className="btn btn-danger"
                onClick={confirmDelete}
                disabled={deleteMutation.isPending}
              >
                Delete
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}