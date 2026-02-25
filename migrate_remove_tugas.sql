-- ============================================================
-- Migration: Remove 'tugas' (task) notification type
-- Date: 2026-02-11
-- Description: Removes task notification feature entirely
-- ============================================================

-- 1. Delete all task-type notifications (cascade will clean up reads/responses)
DELETE FROM notifications WHERE category = 'tugas';

-- 2. Drop task-specific tables (task_progress only; task_attachments is shared with izin)
DROP TABLE IF EXISTS task_progress;

-- 3. Remove 'tugas' from notifications category ENUM
ALTER TABLE notifications 
  MODIFY COLUMN `category` enum('pengumuman','undangan','tagihan','peringatan') 
  CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL;

-- 4. Remove 'tugas' from notification_templates category ENUM
ALTER TABLE notification_templates 
  MODIFY COLUMN `category` enum('pengumuman','undangan','tagihan','peringatan') 
  CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL;

-- 5. Delete any tugas templates
DELETE FROM notification_templates WHERE category = 'tugas';
