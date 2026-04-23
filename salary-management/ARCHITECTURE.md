# Salary Management System - Architecture & Design

## Overview
A salary management tool for an organization with 10,000 employees, built with Ruby on Rails (backend) and Next.js/React (frontend).

## Tech Stack
- **Backend**: Ruby on Rails 7.x with SQLite
- **Frontend**: Next.js 14 with React, using shadcn/ui component library
- **API**: RESTful JSON API

## Data Model

### Employee Entity
| Field | Type | Description |
|-------|------|-------------|
| id | Integer | Primary key |
| first_name | String | Employee first name |
| last_name | String | Employee last name |
| full_name | String | Computed: first_name + last_name |
| email | String | Unique email address |
| job_title | String | Employee job title |
| department | String | Department name |
| country | String | Country of employment |
| salary | Decimal | Annual salary |
| hire_date | Date | Date of joining |
| created_at | datetime | Record creation timestamp |
| updated_at | datetime | Record update timestamp |

### Additional Metrics to Track
- Years of tenure (calculated from hire_date)
- Salary range category (entry, mid, senior, executive)
- Country-specific currency indicator

## API Endpoints

### CRUD Operations
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | /api/employees | List all employees (paginated) |
| GET | /api/employees/:id | Get single employee |
| POST | /api/employees | Create employee |
| PUT | /api/employees/:id | Update employee |
| DELETE | /api/employees/:id | Delete employee |

### Salary Insights
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | /api/insights/salary-by-country | Min, max, avg salary by country |
| GET | /api/insights/salary-by-title | Avg salary by job title in a country |
| GET | /api/insights/total-payroll | Total payroll by country |
| GET | /api/insights/employee-count | Employee count by country/title |

## Architecture Decisions

### Backend (Rails)
1. **API-only mode**: Use --api flag for lighter Rails app
2. **ActiveRecord with SQLite**: Simple, file-based, no external DB needed
3. **Pagination**: WillPaginate or Kaminari gem for 10K records
4. **Seed Performance**: Batch inserts (1000 at a time) for efficiency

### Frontend (Next.js)
1. **App Router**: Next.js 14 app directory pattern
2. **shadcn/ui**: Tailwind-based accessible components
3. **TanStack Query**: Server state management & caching
4. **Axios**: HTTP client for API calls

### Seed Script Strategy
1. Load first names and last names from text files
2. Pre-generate emails from names
3. Use Faker for realistic job titles, countries, salaries
4. Batch insert: 1000 records per transaction
5. Use `insert_all` for bulk inserts (much faster than individual saves)

## UI Features

### Employee Management
- Data table with sorting, filtering, pagination
- Add/Edit modal form with validation
- Delete confirmation dialog
- Search by name, job title, country

### Salary Insights Dashboard
- Salary statistics by country (min, max, avg, total)
- Average salary by job title within country
- Visual charts (bar charts for comparisons)
- Filter controls for country selection

## Project Structure
```
salary-management/
├── backend/                 # Rails API app
│   ├── app/
│   │   ├── controllers/api/v1/
│   │   ├── models/
│   │   └── serializers/
│   ├── db/
│   │   ├── migrate/
│   │   └── seeds/
│   ├── lib/
│   │   └── seed_data/
│   └── spec/
├── frontend/              # Next.js app
│   ├── app/
│   ├── components/
│   └── lib/
└── docs/
    └── architecture.md
```

## Acceptance Criteria
1. ✅ Can add, view, update, delete employees
2. ✅ Employee has full name, job title, country, salary + meaningful data
3. ✅ Shows min, max, avg salary by country
4. ✅ Shows avg salary by job title in a country
5. ✅ Seed script handles 10,000 employees efficiently
6. ✅ Functional UI with CRUD and insights
7. ✅ Unit tests for core functionality