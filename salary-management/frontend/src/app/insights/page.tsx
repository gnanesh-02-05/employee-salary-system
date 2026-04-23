'use client';

import { useState } from 'react';
import { useQuery } from '@tanstack/react-query';
import { insightsApi } from '@/lib/api';
import { DollarSign, Users, Globe, Briefcase } from 'lucide-react';

export default function InsightsPage() {
  const [selectedCountry, setSelectedCountry] = useState<string>('');

  const { data, isLoading, error } = useQuery({
    queryKey: ['insights', selectedCountry],
    queryFn: () => insightsApi.get(selectedCountry || undefined),
  });

  const formatCurrency = (amount: number) => {
    return new Intl.NumberFormat('en-US', {
      style: 'currency',
      currency: 'USD',
      maximumFractionDigits: 0,
    }).format(amount);
  };

  const formatNumber = (num: number) => {
    return new Intl.NumberFormat('en-US').format(num);
  };

  return (
    <div>
      <h1 style={{ fontSize: '1.5rem', fontWeight: 700, marginBottom: '1rem' }}>
        Salary Insights
      </h1>

      <div className="card mb-4">
        <label className="form-label">Filter by Country</label>
        <select
          className="select"
          style={{ maxWidth: 300 }}
          value={selectedCountry}
          onChange={(e) => setSelectedCountry(e.target.value)}
        >
          <option value="">All Countries</option>
          {data?.salary_by_country.map((c) => (
            <option key={c.country} value={c.country}>
              {c.country}
            </option>
          ))}
        </select>
      </div>

      {isLoading ? (
        <div className="card">Loading...</div>
      ) : error ? (
        <div className="card">Error loading insights</div>
      ) : (
        <>
          <div className="stats-grid mb-4">
            <div className="stat-card">
              <div className="flex items-center gap-2 mb-2">
                <Users size={20} />
                <span className="text-muted text-sm">Total Employees</span>
              </div>
              <div className="stat-value">{formatNumber(data?.overall_stats.total_employees || 0)}</div>
            </div>
            <div className="stat-card">
              <div className="flex items-center gap-2 mb-2">
                <DollarSign size={20} />
                <span className="text-muted text-sm">Total Payroll</span>
              </div>
              <div className="stat-value">{formatCurrency(data?.overall_stats.total_payroll || 0)}</div>
            </div>
            <div className="stat-card">
              <div className="flex items-center gap-2 mb-2">
                <DollarSign size={20} />
                <span className="text-muted text-sm">Average Salary</span>
              </div>
              <div className="stat-value">{formatCurrency(data?.overall_stats.avg_salary || 0)}</div>
            </div>
            <div className="stat-card">
              <div className="flex items-center gap-2 mb-2">
                <Globe size={20} />
                <span className="text-muted text-sm">Countries</span>
              </div>
              <div className="stat-value">{data?.overall_stats.countries || 0}</div>
            </div>
          </div>

          <div className="grid grid-cols-2 gap-4 mb-4">
            <div className="card">
              <div className="card-header">
                <h2 className="card-title">Salary by Country</h2>
              </div>
              <table className="table">
                <thead>
                  <tr>
                    <th>Country</th>
                    <th>Employees</th>
                    <th>Min</th>
                    <th>Max</th>
                    <th>Avg</th>
                    <th>Total</th>
                  </tr>
                </thead>
                <tbody>
                  {data?.salary_by_country.map((item) => (
                    <tr key={item.country}>
                      <td>
                        <span className="badge badge-secondary">{item.country}</span>
                      </td>
                      <td>{item.employee_count}</td>
                      <td>{formatCurrency(item.min_salary)}</td>
                      <td>{formatCurrency(item.max_salary)}</td>
                      <td>{formatCurrency(item.avg_salary)}</td>
                      <td>{formatCurrency(item.total_salary)}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>

            <div className="card">
              <div className="card-header">
                <h2 className="card-title">Top Job Titles</h2>
              </div>
              <table className="table">
                <thead>
                  <tr>
                    <th>Job Title</th>
                    <th>Count</th>
                  </tr>
                </thead>
                <tbody>
                  {data?.job_title_count.slice(0, 10).map((item) => (
                    <tr key={item.job_title}>
                      <td>{item.job_title}</td>
                      <td>{item.count}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>

          {selectedCountry && data?.salary_by_title && data.salary_by_title.length > 0 && (
            <div className="card">
              <div className="card-header">
                <h2 className="card-title">
                  Average Salary by Job Title in {selectedCountry}
                </h2>
              </div>
              <table className="table">
                <thead>
                  <tr>
                    <th>Job Title</th>
                    <th>Employees</th>
                    <th>Average Salary</th>
                  </tr>
                </thead>
                <tbody>
                  {data.salary_by_title.map((item) => (
                    <tr key={item.job_title}>
                      <td>{item.job_title}</td>
                      <td>{item.employee_count}</td>
                      <td>{formatCurrency(item.avg_salary)}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}

          {!selectedCountry && (
            <div className="card">
              <div className="card-header">
                <h2 className="card-title">Select a country to view salary by job title</h2>
              </div>
              <p className="text-muted">
                Choose a country from the dropdown above to see average salary by job title in that country.
              </p>
            </div>
          )}
        </>
      )}
    </div>
  );
}