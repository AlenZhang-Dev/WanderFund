-- WanderFund Sample Data for Testing

-- Insert annual budget for 2026
INSERT INTO annual_budgets (year, total_amount, currency) 
VALUES (2026, 50000, 'CNY');

-- Insert sample trips
INSERT INTO trips (title, status, start_date, end_date, priority, notes) 
VALUES 
  ('Tokyo Cherry Blossom Tour', 'planning', '2026-04-01', '2026-04-07', 'high', 'Visit during sakura season'),
  ('Thailand Beach Vacation', 'booked', '2026-07-15', '2026-07-22', 'medium', 'Phuket and Krabi'),
  ('New Zealand Road Trip', 'wishlist', NULL, NULL, 'high', 'Dream trip - South Island'),
  ('Seoul Food Tour', 'completed', '2025-12-20', '2025-12-23', 'low', 'Amazing food!');

-- Insert sample expenses (using trip IDs 1 and 2)
INSERT INTO expenses (trip_id, item_name, category, is_paid, estimated_cost, actual_cost) 
VALUES 
  -- Tokyo trip (id: 1) - Planned expenses
  (1, 'Round-trip flights to Tokyo', 'flight', false, 3500, NULL),
  (1, 'Hotel - Shibuya (6 nights)', 'hotel', false, 4200, NULL),
  (1, 'JR Pass', 'activity', false, 1500, NULL),
  (1, 'Food budget', 'food', false, 2000, NULL),
  
  -- Thailand trip (id: 2) - Mixed paid/unpaid
  (2, 'Flights to Phuket', 'flight', true, 2800, 2650),
  (2, 'Beach resort (7 nights)', 'hotel', true, 3500, 3800),
  (2, 'Scuba diving lessons', 'activity', false, 1200, NULL),
  (2, 'Meals and drinks', 'food', false, 1500, NULL);

-- NOTE: Wishlist trips (id: 3) and completed trips (id: 4) 
-- should not impact the current budget calculations
