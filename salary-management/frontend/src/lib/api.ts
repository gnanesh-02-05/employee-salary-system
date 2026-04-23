import axios from 'axios';
import type { Employee, EmployeeListResponse, EmployeeFilters, Insights } from '@/types';

const API_BASE_URL = process.env.NEXT_PUBLIC_API_URL || 'http://localhost:3000/api/v1';

const api = axios.create({
  baseURL: API_BASE_URL,
  headers: {
    'Content-Type': 'application/json',
  },
});

export const employeesApi = {
  list: async (filters?: EmployeeFilters): Promise<EmployeeListResponse> => {
    const params = new URLSearchParams();
    if (filters) {
      Object.entries(filters).forEach(([key, value]) => {
        if (value !== undefined && value !== '') {
          params.append(key, String(value));
        }
      });
    }
    const response = await api.get<EmployeeListResponse>(`/employees?${params.toString()}`);
    return response.data;
  },

  get: async (id: number): Promise<Employee> => {
    const response = await api.get<Employee>(`/employees/${id}`);
    return response.data;
  },

  create: async (employee: Partial<Employee>): Promise<Employee> => {
    const response = await api.post<Employee>('/employees', { employee });
    return response.data;
  },

  update: async (id: number, employee: Partial<Employee>): Promise<Employee> => {
    const response = await api.put<Employee>(`/employees/${id}`, { employee });
    return response.data;
  },

  delete: async (id: number): Promise<void> => {
    await api.delete(`/employees/${id}`);
  },
};

export const insightsApi = {
  get: async (country?: string): Promise<Insights> => {
    const params = country ? `?country=${encodeURIComponent(country)}` : '';
    const response = await api.get<Insights>(`/insights${params}`);
    return response.data;
  },
};

export default api;