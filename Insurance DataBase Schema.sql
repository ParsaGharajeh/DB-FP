-- PostgreSQL Schema - Modified Version (Functionally Equivalent)

CREATE TABLE customers (
    id SERIAL PRIMARY KEY,
    fname VARCHAR(50) NOT NULL,
    lname VARCHAR(50) NOT NULL,
    nat_code VARCHAR(20) UNIQUE NOT NULL,
    birthdate DATE NOT NULL,
    street_addr VARCHAR(255),
    city_name VARCHAR(50),
    zip_code VARCHAR(20),
    phone VARCHAR(20) NOT NULL,
    mail VARCHAR(100) UNIQUE,
    reg_date DATE DEFAULT CURRENT_DATE
);

CREATE TABLE insurance_categories (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) UNIQUE NOT NULL,
    details TEXT,
    base_fee DECIMAL(10, 2) NOT NULL,
    coverage TEXT,
    terms TEXT
);

CREATE TABLE representatives (
    id SERIAL PRIMARY KEY,
    fname VARCHAR(50) NOT NULL,
    lname VARCHAR(50) NOT NULL,
    emp_code VARCHAR(20) UNIQUE NOT NULL,
    hired_on DATE NOT NULL,
    phone VARCHAR(20) NOT NULL,
    mail VARCHAR(100) UNIQUE NOT NULL,
    job_title VARCHAR(50) NOT NULL,
    dept VARCHAR(50),
    commission DECIMAL(5, 2) DEFAULT 0.00
);

CREATE TABLE policies (
    id SERIAL PRIMARY KEY,
    cust_id INTEGER NOT NULL,
    category_id INTEGER NOT NULL,
    rep_id INTEGER NOT NULL,
    policy_no VARCHAR(20) UNIQUE NOT NULL,
    starts DATE NOT NULL,
    ends DATE NOT NULL,
    premium DECIMAL(12, 2) NOT NULL,
    coverage_value DECIMAL(15, 2) NOT NULL,
    status VARCHAR(20) NOT NULL,
    risk DECIMAL(5, 2),
    remarks TEXT,
    CONSTRAINT fk_customer FOREIGN KEY (cust_id) REFERENCES customers(id) ON DELETE RESTRICT,
    CONSTRAINT fk_category FOREIGN KEY (category_id) REFERENCES insurance_categories(id) ON DELETE RESTRICT,
    CONSTRAINT fk_rep FOREIGN KEY (rep_id) REFERENCES representatives(id) ON DELETE RESTRICT,
    CONSTRAINT chk_policy_dates CHECK (ends > starts),
    CONSTRAINT chk_policy_status CHECK (status IN ('active', 'expired', 'cancelled', 'pending'))
);

CREATE TABLE claims (
    id SERIAL PRIMARY KEY,
    policy_ref INTEGER NOT NULL,
    filed_on DATE NOT NULL DEFAULT CURRENT_DATE,
    incident_on DATE NOT NULL,
    amount DECIMAL(15, 2) NOT NULL,
    descr TEXT NOT NULL,
    status VARCHAR(20) NOT NULL,
    resolved_on DATE,
    docs TEXT,
    CONSTRAINT fk_policy FOREIGN KEY (policy_ref) REFERENCES policies(id) ON DELETE RESTRICT,
    CONSTRAINT chk_claim_dates CHECK (filed_on >= incident_on),
    CONSTRAINT chk_claim_status CHECK (status IN ('filed', 'under_review', 'approved', 'rejected', 'paid'))
);

CREATE TABLE payments (
    id SERIAL PRIMARY KEY,
    policy_ref INTEGER NOT NULL,
    paid DECIMAL(12, 2) NOT NULL,
    paid_on DATE,
    due_on DATE NOT NULL,
    method VARCHAR(50),
    txn_code VARCHAR(100) UNIQUE,
    status VARCHAR(20) NOT NULL DEFAULT 'pending',
    CONSTRAINT fk_pay_policy FOREIGN KEY (policy_ref) REFERENCES policies(id) ON DELETE RESTRICT,
    CONSTRAINT chk_payment_status CHECK (status IN ('pending', 'completed', 'failed'))
);

-- Indexes
CREATE INDEX idx_cust_name ON customers(lname, fname);
CREATE INDEX idx_pol_dates ON policies(starts, ends);
CREATE INDEX idx_pol_status ON policies(status);
CREATE INDEX idx_claim_status2 ON claims(status);
CREATE INDEX idx_payment_status2 ON payments(status);
