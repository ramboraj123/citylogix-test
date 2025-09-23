-- sample_data.sql
-- Deterministic sample data to test queries and API

-- Clear any existing rows (safe on first init)
TRUNCATE TABLE work_orders CASCADE;
TRUNCATE TABLE inspections CASCADE;
TRUNCATE TABLE assets CASCADE;

-- Insert sample assets
INSERT INTO assets (id, asset_type, name, address, city_district, installed_at, metadata)
VALUES
  ('11111111-1111-1111-1111-111111111111', 'hydrant', 'Hydrant A1', '10 Main St', 'North District', '2019-05-01T00:00:00Z', '{"model":"H1000"}'),
  ('22222222-2222-2222-2222-222222222222', 'hydrant', 'Hydrant B2', '22 Oak Ave', 'South District', '2020-06-15T00:00:00Z', '{"model":"H1200"}'),
  ('33333333-3333-3333-3333-333333333333', 'street_light', 'Light C3', '5 Market Rd', 'Central District', '2018-03-10T00:00:00Z', '{"watt":150}'),
  ('44444444-4444-4444-4444-444444444444', 'hydrant', 'Hydrant D4', '77 Pine Blvd', 'North District', '2021-11-11T00:00:00Z', '{"model":"H2000"}'),
  ('55555555-5555-5555-5555-555555555555', 'valve', 'Valve E5', '200 River Ln', 'East District', '2017-01-20T00:00:00Z', NULL);

-- Insert sample inspections
-- Note: Today = 2025-09-23 (per session). 6 months back = 2025-03-23.
-- We'll include failed inspections for asset 1111 (3 fails within last 6 months) and others.

INSERT INTO inspections (id, asset_id, inspector_id, score, status, performed_at, notes)
VALUES
  ('11111111-0000-0000-0000-000000000001', '11111111-1111-1111-1111-111111111111', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 45.00, 'fail', '2025-04-10T09:00:00Z', 'Valve leaking'),
  ('11111111-0000-0000-0000-000000000002', '11111111-1111-1111-1111-111111111111', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 40.00, 'fail', '2025-06-05T10:00:00Z', 'Low pressure'),
  ('11111111-0000-0000-0000-000000000003', '11111111-1111-1111-1111-111111111111', 'cccccccc-cccc-cccc-cccc-cccccccccccc', 35.00, 'fail', '2025-08-20T14:30:00Z', 'Corrosion'),

  ('22222222-0000-0000-0000-000000000001', '22222222-2222-2222-2222-222222222222', 'dddddddd-dddd-dddd-dddd-dddddddddddd', 85.00, 'pass', '2025-07-01T12:00:00Z', 'All good'),
  ('22222222-0000-0000-0000-000000000002', '22222222-2222-2222-2222-222222222222', 'eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee', 60.00, 'warning', '2025-08-10T13:30:00Z', 'Minor issue'),
  ('22222222-0000-0000-0000-000000000003', '22222222-2222-2222-2222-222222222222', 'ffffffff-ffff-ffff-ffff-ffffffffffff', 30.00, 'fail', '2024-12-15T09:00:00Z', 'Old failure'),

  ('33333333-0000-0000-0000-000000000001', '33333333-3333-3333-3333-333333333333', '11111111-aaaa-1111-aaaa-111111111111', 90.00, 'pass', '2025-09-10T20:00:00Z', 'Replaced bulb'),
  ('33333333-0000-0000-0000-000000000002', '33333333-3333-3333-3333-333333333333', '22222222-bbbb-2222-bbbb-222222222222', 88.50, 'pass', '2025-03-22T18:00:00Z', 'OK'),

  ('44444444-0000-0000-0000-000000000001', '44444444-4444-4444-4444-444444444444', '33333333-cccc-3333-cccc-333333333333', 55.00, 'fail', '2025-05-02T11:00:00Z', 'Leak detected'),
  ('44444444-0000-0000-0000-000000000002', '44444444-4444-4444-4444-444444444444', '44444444-dddd-4444-dddd-444444444444', 58.00, 'fail', '2024-01-15T09:00:00Z', 'Historical issue'),

  ('55555555-0000-0000-0000-000000000001', '55555555-5555-5555-5555-555555555555', '55555555-eeee-5555-eeee-555555555555', 75.00, 'pass', '2025-02-01T08:00:00Z', 'OK'),
  ('55555555-0000-0000-0000-000000000002', '55555555-5555-5555-5555-555555555555', '66666666-ffff-6666-ffff-666666666666', 72.00, 'pass', '2025-07-15T09:30:00Z', 'Routine check');

-- Insert sample work_orders with valid UUID created_by
INSERT INTO work_orders (id, inspection_id, asset_id, created_by, status, description, scheduled_at, completed_at, created_at)
VALUES
  ('99999999-0000-0000-0000-000000000001', '11111111-0000-0000-0000-000000000002', '11111111-1111-1111-1111-111111111111', 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa', 'open', 'Replace leaking valve', '2025-09-30T09:00:00Z', NULL, '2025-08-21T10:00:00Z'),
  ('99999999-0000-0000-0000-000000000002', '11111111-0000-0000-0000-000000000003', '11111111-1111-1111-1111-111111111111', 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 'closed', 'Corrosion repair', '2025-08-25T09:00:00Z', '2025-08-28T15:00:00Z', '2025-08-22T11:00:00Z'),
  ('99999999-0000-0000-0000-000000000003', '22222222-0000-0000-0000-000000000001', '22222222-2222-2222-2222-222222222222', 'cccccccc-cccc-cccc-cccc-cccccccccccc', 'in_progress', 'Investigate low pressure', NULL, NULL, '2025-07-02T09:30:00Z'),
  ('99999999-0000-0000-0000-000000000004', '33333333-0000-0000-0000-000000000001', '33333333-3333-3333-3333-333333333333', 'dddddddd-dddd-dddd-dddd-dddddddddddd', 'closed', 'Replace bulb and fixture', '2025-09-15T18:00:00Z', '2025-09-16T09:00:00Z', '2025-09-11T07:00:00Z');
