-- ============================================================================
-- DIMENSION TABLES (MASTER REFERENCE DATA)
-- ============================================================================

CREATE TABLE departments (
    department_id   VARCHAR(16)  PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL,
    plant_location  VARCHAR(100) NOT NULL,
    supervisor_name VARCHAR(100) NOT NULL
);
select * from departments;

CREATE TABLE machines (
    machine_id           VARCHAR(16)  PRIMARY KEY,
    machine_name         VARCHAR(120) NOT NULL,
    department_id        VARCHAR(16)  NOT NULL,
    machine_type         VARCHAR(80)  NOT NULL,
    install_year         INTEGER      NOT NULL,
    max_operating_temp_c NUMERIC(6,2) NOT NULL,
    CONSTRAINT fk_machines_dept
        FOREIGN KEY (department_id) REFERENCES departments (department_id)
);

select * from machines ;

CREATE TABLE products (
    product_id                  VARCHAR(16)   PRIMARY KEY,
    product_name                VARCHAR(120)  NOT NULL,
    product_category            VARCHAR(80)   NOT NULL,
    unit_manufacturing_cost_inr NUMERIC(12,2) NOT NULL CHECK (unit_manufacturing_cost_inr >= 0),
    target_cycle_time_sec       NUMERIC(8,2)  NOT NULL CHECK (target_cycle_time_sec > 0)
);

select * from defect_types;

CREATE TABLE defect_types (
    defect_code         VARCHAR(16)   PRIMARY KEY,
    defect_name         VARCHAR(120)  NOT NULL,
    defect_category     VARCHAR(60)   NOT NULL,
    severity            VARCHAR(20)   NOT NULL,
    base_scrap_cost_inr NUMERIC(12,2) NOT NULL CHECK (base_scrap_cost_inr >= 0),
    is_reworkable       BOOLEAN       NOT NULL
);

-- ============================================================================
-- FACT TABLES (TRANSACTIONAL MANUFACTURING LOGS)
-- ============================================================================
select * from production_batches;

CREATE TABLE production_batches (
    batch_id             VARCHAR(20)  PRIMARY KEY,
    production_date      DATE         NOT NULL,
    shift                VARCHAR(30)  NOT NULL,
    product_id           VARCHAR(16)  NOT NULL,
    machine_id           VARCHAR(16)  NOT NULL,
    department_id        VARCHAR(16)  NOT NULL,
    operator_id          VARCHAR(26)  NOT NULL,
    planned_quantity     INTEGER      NOT NULL CHECK (planned_quantity >= 0),
    actual_produced_qty  INTEGER      NOT NULL CHECK (actual_produced_qty >= 0),
    avg_operating_temp_c NUMERIC(6,2) NOT NULL,
    avg_vibration_mm_s   NUMERIC(6,2) NOT NULL CHECK (avg_vibration_mm_s >= 0),
    CONSTRAINT fk_batches_product    FOREIGN KEY (product_id)    REFERENCES products (product_id),
    CONSTRAINT fk_batches_machine    FOREIGN KEY (machine_id)    REFERENCES machines (machine_id),
    CONSTRAINT fk_batches_department FOREIGN KEY (department_id) REFERENCES departments (department_id)
);

ALTER TABLE production_batches MODIFY operator_id VARCHAR(20) NULL;

CREATE TABLE quality_inspections (
    inspection_id     VARCHAR(20) PRIMARY KEY,
    batch_id          VARCHAR(20) NOT NULL,
    inspection_date   DATE        NOT NULL,
    inspector_id      VARCHAR(16) NOT NULL,
    inspected_qty     INTEGER     NOT NULL CHECK (inspected_qty >= 0),
    passed_qty        INTEGER     NOT NULL CHECK (passed_qty >= 0),
    defective_qty     INTEGER     NOT NULL CHECK (defective_qty >= 0),
    inspection_status VARCHAR(30) NOT NULL,
    CONSTRAINT fk_inspections_batch FOREIGN KEY (batch_id) REFERENCES production_batches (batch_id)
);
select * from  quality_inspections;
ALTER TABLE quality_inspections  MODIFY rejection_data VARCHAR(20) NULL;
select* from  rejection_records ;
select count( rejection_id) from rejection_records ;

ALTER TABLE rework_records MODIFY rework_date DATE NULL;

CREATE TABLE rejection_records (
    rejection_id   VARCHAR(20)   PRIMARY KEY,
    inspection_id  VARCHAR(20)   NOT NULL,
    batch_id       VARCHAR(20)   NOT NULL,
    rejection_date DATE          NOT NULL,
    defect_code    VARCHAR(16)   NOT NULL,
    rejected_qty   INTEGER       NOT NULL CHECK (rejected_qty >= 0),
    scrap_cost_inr NUMERIC(12,2) NOT NULL CHECK (scrap_cost_inr >= 0),
    scrap_reason   VARCHAR(150)  NOT NULL,
    CONSTRAINT fk_rejections_inspection FOREIGN KEY (inspection_id) REFERENCES quality_inspections (inspection_id),
    CONSTRAINT fk_rejections_batch      FOREIGN KEY (batch_id)      REFERENCES production_batches (batch_id),
    CONSTRAINT fk_rejections_defect     FOREIGN KEY (defect_code)   REFERENCES defect_types (defect_code)
);
select * from rejection_records ;
ALTER TABLE rejection_records MODIFY rejection_date DATE NULL;

CREATE TABLE rework_records (
    rework_id       VARCHAR(20)   PRIMARY KEY,
    inspection_id   VARCHAR(20)   NOT NULL,
    batch_id        VARCHAR(20)   NOT NULL,
    rework_date     DATE          NOT NULL,
    defect_code     VARCHAR(16)   NOT NULL,
    rework_qty      INTEGER       NOT NULL CHECK (rework_qty >= 0),
    recovered_qty   INTEGER       NOT NULL CHECK (recovered_qty >= 0),
    rework_hours    NUMERIC(8,2)  NOT NULL CHECK (rework_hours >= 0),
    rework_cost_inr NUMERIC(12,2) NOT NULL CHECK (rework_cost_inr >= 0),
    rework_status   VARCHAR(30)   NOT NULL,
    CONSTRAINT fk_rework_inspection FOREIGN KEY (inspection_id) REFERENCES quality_inspections (inspection_id),
    CONSTRAINT fk_rework_batch      FOREIGN KEY (batch_id)      REFERENCES production_batches (batch_id),
    CONSTRAINT fk_rework_defect     FOREIGN KEY (defect_code)   REFERENCES defect_types (defect_code)
);
select * from defect_types;
select count(defect_code) from defect_types;
select * from departments;
select count(department_id) from departments;
select * from machines;
select count(defect_code) from defect_types;
select * from production_batches;
select count(batch_id) from production_batches;
select * from products;
select * from rejection_records;
select count( rejection_id) from rejection_records;
select * from rework_records;
select count(  rework_id ) from rework_records;