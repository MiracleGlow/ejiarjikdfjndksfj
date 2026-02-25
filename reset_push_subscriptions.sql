-- Reset Push Subscriptions
-- Run this script after regenerating VAPID keys to clear old subscriptions
-- Users will automatically resubscribe when they next open the app

-- Show current subscription count
SELECT COUNT(*) AS current_subscriptions FROM push_subscriptions;

-- Clear all push subscriptions
TRUNCATE TABLE push_subscriptions;

-- Verify subscriptions are cleared
SELECT COUNT(*) AS remaining_subscriptions FROM push_subscriptions;

-- Expected output: remaining_subscriptions should be 0

-- Optional: Check if table is ready for new subscriptions
DESCRIBE push_subscriptions;
