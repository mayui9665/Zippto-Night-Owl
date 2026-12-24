-- MySQL 8.0 table setup for Zippto Night Owl
-- Import the source CSVs using MySQL Workbench Table Data Import Wizard.
-- raw_orders should be imported from data/raw/zippto_night_owl_v1.1.zip after extracting orders.csv.

CREATE DATABASE IF NOT EXISTS zippto_night_owl;
USE zippto_night_owl;

CREATE TABLE IF NOT EXISTS raw_orders (
  order_id VARCHAR(40), customer_id VARCHAR(30), store_id VARCHAR(20), rider_id VARCHAR(20),
  city VARCHAR(40), created_at VARCHAR(40), source_system VARCHAR(30), status VARCHAR(20),
  gmv DECIMAL(12,2), discount DECIMAL(12,2), delivery_fee DECIMAL(12,2), promo_code VARCHAR(40),
  promised_minutes INT, delivered_minutes DECIMAL(8,2), is_test BOOLEAN
);

CREATE TABLE IF NOT EXISTS experiment_assignment (
  customer_id VARCHAR(30) PRIMARY KEY, experiment_group VARCHAR(30), assigned_at DATE
);

CREATE TABLE IF NOT EXISTS cleaned_delivered_orders (
  order_id VARCHAR(40) PRIMARY KEY, customer_id VARCHAR(30), store_id VARCHAR(20), rider_id VARCHAR(20),
  city_clean VARCHAR(30), created_ist DATETIME, status VARCHAR(20), gmv DECIMAL(12,2),
  discount DECIMAL(12,2), delivery_fee DECIMAL(12,2), promised_minutes INT, delivered_minutes DECIMAL(8,2),
  refund_gmv DECIMAL(12,2), net_gmv DECIMAL(12,2), hour INT, is_night BOOLEAN, since_launch BOOLEAN,
  on_time BOOLEAN, hour_band VARCHAR(40), rider_cost DECIMAL(10,2), packaging_cost DECIMAL(10,2),
  net_revenue DECIMAL(12,2), cm_before_store DECIMAL(12,2), night_store_cost_alloc DECIMAL(12,2),
  contribution_margin DECIMAL(12,2)
);

-- After importing CSVs, run `Zippto_Business_Questions.sql`.
