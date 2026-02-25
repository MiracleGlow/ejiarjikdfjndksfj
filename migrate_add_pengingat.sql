-- Migration: Add 'pengingat' to notification category ENUM
-- Run this on existing databases to support the new Pengingat notification type.

ALTER TABLE `notifications`
  MODIFY COLUMN `category` enum('pengumuman','undangan','tagihan','peringatan','pengingat') 
  CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL;

ALTER TABLE `notification_templates`
  MODIFY COLUMN `category` enum('pengumuman','undangan','tagihan','peringatan','pengingat') 
  CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL;
