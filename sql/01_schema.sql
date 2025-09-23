-- Enable UUID helpers (run as superuser)
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Assets
CREATE TABLE assets (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  asset_type VARCHAR(50) NOT NULL,          -- e.g. hydrant, light_pole...
  name TEXT,
  address TEXT,
  city_district VARCHAR(100),                -- used in query (d)
  installed_at TIMESTAMPTZ,
  metadata JSONB,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

-- Inspections
CREATE TABLE inspections (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  asset_id UUID NOT NULL REFERENCES assets(id) ON DELETE CASCADE,
  inspector_id UUID,
  score NUMERIC(5,2),                        -- e.g. 0-100 scale
  status VARCHAR(20) NOT NULL CHECK (status IN ('pass','fail','warning')),
  performed_at TIMESTAMPTZ NOT NULL,         -- when inspection took place
  notes TEXT,
  metadata JSONB,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- Work Orders
CREATE TABLE work_orders (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  inspection_id UUID REFERENCES inspections(id) ON DELETE SET NULL,
  asset_id UUID NOT NULL REFERENCES assets(id) ON DELETE CASCADE,
  created_by UUID,
  status VARCHAR(20) NOT NULL CHECK (status IN ('open','in_progress','closed','cancelled')),
  description TEXT,
  scheduled_at TIMESTAMPTZ,
  completed_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

-- Indexes 
CREATE INDEX idx_inspections_asset_performed_at ON inspections (asset_id, performed_at DESC);
CREATE INDEX idx_inspections_performed_at ON inspections (performed_at DESC);

-- Partial index to speed queries that look for failed inspections:
CREATE INDEX idx_inspections_failed_asset_performed_at ON inspections (asset_id, performed_at DESC) WHERE status = 'fail';

-- Useful for time-range scans on status:
CREATE INDEX idx_inspections_status_performed_at ON inspections (status, performed_at DESC);

CREATE INDEX idx_workorders_asset_created_at ON work_orders (asset_id, created_at DESC);
CREATE INDEX idx_workorders_created_at ON work_orders (created_at DESC);

CREATE INDEX idx_assets_asset_type ON assets (asset_type);
CREATE INDEX idx_assets_city_district ON assets (city_district);
