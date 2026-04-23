# Salary Management System

A full-stack salary management application for HR managers to manage 10,000 employees with CRUD operations and salary insights.

## Tech Stack

- **Backend**: Ruby on Rails 8.1 with SQLite
- **Frontend**: Next.js 16 with React, TanStack Query
- **Testing**: RSpec (backend), React Testing Library (frontend)

## Project Structure

```
salary-management/
├── backend/                  # Rails API application
│   ├── app/
│   │   ├── controllers/api/v1/
│   │   ├── models/
│   │   └── serializers/
│   ├── db/
│   │   ├── migrate/
│   │   └── seeds/
│   ├── lib/seed_data/
│   │   ├── first_names.txt   # 387 first names
│   │   └── last_names.txt   # 435 last names
│   └── spec/
│       ├── models/
│       └── requests/
├── frontend/                 # Next.js application
│   ├── src/
│   │   ├── app/
│   │   │   ├── page.tsx     # Employee CRUD
│   │   │   └── insights/     # Salary dashboard
│   │   ├── components/
│   │   ├── lib/api.ts
│   │   └── types/
│   └── .env.local
└── docs/
    └── architecture.md
```

## Getting Started

### Prerequisites

- Ruby 3.2.2
- Node.js 20.x
- Rails 8.1
- Next.js 16

### Backend Setup

```bash
cd backend

# Install dependencies
bundle install

# Run migrations
rails db:migrate

# Seed database with 10,000 employees
rails db:seed

# Start server
rails server -p 3001
```

### Frontend Setup

```bash
cd frontend

# Install dependencies
npm install

# Build for production
npm run build

# Start development server
npm run dev
```

## API Endpoints

### Employees

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | /api/v1/employees | List employees (paginated with filters) |
| GET | /api/v1/employees/:id | Get single employee |
| POST | /api/v1/employees | Create employee |
| PUT | /api/v1/employees/:id | Update employee |
| DELETE | /api/v1/employees/:id | Delete employee |

### Query Parameters

- `page` - Page number (default: 1)
- `per_page` - Items per page (default: 25)
- `search` - Search by name, email, job title
- `country` - Filter by country
- `job_title` - Filter by job title
- `sort_by` - Sort field (id, first_name, salary, hire_date)
- `sort_order` - Sort order (asc, desc)

### Salary Insights

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | /api/v1/insights | Get all salary statistics |
| GET | /api/v1/insights?country=USA | Get statistics filtered by country |

## Features

### Employee Management
- Add, view, update, delete employees
- Employee fields: name, email, job title, department, country, salary, hire date
- Search and filtering
- Pagination with 25 items per page

### Salary Insights
- Min, max, average salary by country
- Average salary by job title within country
- Total payroll by country
- Employee count by country/job title
- Overall statistics

### Seed Performance
- 10,000 employees seeded in ~0.74 seconds (~13,451 employees/second)
- Batch inserts using ActiveRecord `insert_all`
- Uses first_names.txt and last_names.txt for realistic names

## Running Tests

```bash
cd backend
bundle exec rspec
```

Test Results: 30 examples, 0 failures

## Design Decisions

### Why These Choices?

1. **SQLite**: Simple file-based database, no external dependencies needed
2. **Rails API-only**: Lightweight backend focused on JSON API
3. **TanStack Query**: Server state management with caching
4. **Batch inserts**: Fast seeding (1000 records per transaction)
5. **Indexes**: On country, job_title, department for query performance

### Architectural Highlights

- RESTful API with standard HTTP methods
- Pagination to handle 10K records
- Insights computed via SQL aggregations
- Auto-generated email for employees
- Salary categories (Entry, Mid, Senior, Executive)