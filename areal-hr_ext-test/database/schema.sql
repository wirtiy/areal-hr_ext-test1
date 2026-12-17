-- Схема базы данных кадрового учёта
-- Репозиторий: areal-hr_ext-test

CREATE TABLE organizations (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  comment TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  deleted_at TIMESTAMPTZ NULL
);

CREATE TABLE departments (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  organization_id BIGINT NOT NULL REFERENCES organizations(id) ON DELETE RESTRICT,
  parent_department_id BIGINT NULL,
  name VARCHAR(255) NOT NULL,
  comment TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  deleted_at TIMESTAMPTZ NULL,
  UNIQUE (id, organization_id),
  FOREIGN KEY (parent_department_id, organization_id)
    REFERENCES departments(id, organization_id) ON DELETE RESTRICT
);

CREATE TABLE positions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name VARCHAR(255) NOT NULL UNIQUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  deleted_at TIMESTAMPTZ NULL
);

CREATE TABLE employees (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  last_name VARCHAR(150) NOT NULL,
  first_name VARCHAR(150) NOT NULL,
  middle_name VARCHAR(150),
  birth_date DATE,
  passport_series VARCHAR(4) CHECK (passport_series ~ '^\d{4}$'),
  passport_number VARCHAR(6) CHECK (passport_number ~ '^\d{6}$'),
  passport_issue_date DATE,
  passport_department_code VARCHAR(20),
  passport_issued_by VARCHAR(255),
  region VARCHAR(150),
  locality VARCHAR(150),
  street VARCHAR(255),
  house VARCHAR(30),
  building VARCHAR(30),
  apartment VARCHAR(30),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  deleted_at TIMESTAMPTZ NULL
);

CREATE TABLE employee_files (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  employee_id BIGINT NOT NULL REFERENCES employees(id) ON DELETE RESTRICT,
  name VARCHAR(255) NOT NULL,
  file_path TEXT NOT NULL,
  file_type VARCHAR(50),
  uploaded_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  deleted_at TIMESTAMPTZ NULL
);

CREATE TABLE personnel_operations (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  employee_id BIGINT NOT NULL REFERENCES employees(id) ON DELETE RESTRICT,
  operation_type VARCHAR(30) NOT NULL
    CHECK (operation_type IN ('HIRE', 'SALARY_CHANGE', 'DEPARTMENT_CHANGE', 'DISMISSAL')),
  organization_id BIGINT NOT NULL REFERENCES organizations(id) ON DELETE RESTRICT,
  department_id BIGINT REFERENCES departments(id) ON DELETE RESTRICT,
  position_id BIGINT REFERENCES positions(id) ON DELETE RESTRICT,
  salary NUMERIC(12,2) CHECK (salary IS NULL OR salary >= 0),
  effective_at TIMESTAMPTZ NOT NULL,
  comment TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  deleted_at TIMESTAMPTZ NULL
);

CREATE TABLE app_users (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  login VARCHAR(100) NOT NULL UNIQUE,
  last_name VARCHAR(150) NOT NULL,
  first_name VARCHAR(150) NOT NULL,
  middle_name VARCHAR(150),
  password_hash VARCHAR(255) NOT NULL,
  role VARCHAR(50) NOT NULL DEFAULT 'hr_specialist'
    CHECK (role IN ('admin', 'hr_specialist', 'viewer')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  deleted_at TIMESTAMPTZ NULL
);

CREATE TABLE change_history (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  changed_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  changed_by_user_id BIGINT REFERENCES app_users(id) ON DELETE SET NULL,
  object_type VARCHAR(50) NOT NULL,
  object_id BIGINT NOT NULL,
  changed_fields JSONB NOT NULL,
  operation_id BIGINT REFERENCES personnel_operations(id) ON DELETE SET NULL,
  deleted_at TIMESTAMPTZ NULL
);

-- Индексы
CREATE INDEX idx_departments_org ON departments(organization_id) WHERE deleted_at IS NULL;
CREATE INDEX idx_employee_files_employee ON employee_files(employee_id) WHERE deleted_at IS NULL;
CREATE INDEX idx_operations_employee ON personnel_operations(employee_id) WHERE deleted_at IS NULL;
CREATE INDEX idx_operations_org ON personnel_operations(organization_id) WHERE deleted_at IS NULL;
CREATE INDEX idx_history_object ON change_history(object_type, object_id) WHERE deleted_at IS NULL;
CREATE INDEX idx_employees_deleted ON employees(deleted_at);
CREATE INDEX idx_app_users_login ON app_users(login) WHERE deleted_at IS NULL;
