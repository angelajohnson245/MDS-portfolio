-- Create the DEPARTMENT table if it doesn't already exist
CREATE TABLE IF NOT EXISTS company.department(
    -- Name of the department, must be unique and not null
    Dname           VARCHAR(15)     NOT NULL,

    -- Department number, required and serves as the primary key
    Dnumber         INT             NOT NULL,

    -- SSN of the department manager (must match an employee)
    Mgr_ssn         CHAR(9)         NOT NULL,

    -- Date the manager started managing this department
    Mgr_start_date  DATE,

    -- Primary key constraint on department number
    PRIMARY KEY     (Dnumber),

    -- Enforces that no two departments can have the same name
    UNIQUE          (Dname),

    -- Foreign key linking manager SSN to an existing employee
    FOREIGN KEY     (Mgr_ssn) REFERENCES employee(ssn)
);

-- Create the DEPT_LOCATIONS table
CREATE TABLE company.dept_locations(
    -- Department number this location belongs to
    Dnumber         INT             NOT NULL,

    -- Physical location name for the department
    Dlocation       VARCHAR(15)     NOT NULL,

    -- Composite primary key: each department can have multiple locations,
    -- but each location name must be unique *per department*
    PRIMARY KEY     (Dnumber, Dlocation),

    -- Foreign key ensuring the department number exists in DEPARTMENT
    FOREIGN KEY     (Dnumber) REFERENCES department(Dnumber)
);
