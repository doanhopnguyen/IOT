-- Dữ liệu mẫu khởi tạo cho Smart Access Control IoT (MySQL 8.0+)
-- Chạy script này sau khi schema Flyway V1 đã được tạo trong database smart_access.
-- Save/open as UTF-8. From the backend directory, let mysql read the file directly:
-- mysql --default-character-set=utf8mb4 -u root -p --execute="source database/sample_data.sql"
-- Do not pipe Get-Content/type through a Windows console code page.

SET NAMES utf8mb4;
USE smart_access;

-- 1. Tài khoản mẫu (Accounts)
INSERT INTO accounts (account_id, full_name, email, phone, password_hash, is_admin, status, created_at, updated_at)
VALUES
    (1, 'Nguyễn Văn A', 'nguyenvana@example.com', '0901234567', '$2a$10$EixZaYVK1fsbw1ZfbX3OXePaWxn96p36WQoeG6Lruj3vjPGga31lW', TRUE, 'ACTIVE', NOW(3), NOW(3)),
    (2, 'Nguyễn Văn B', 'nguyenvanb@example.com', '0901234568', '$2a$10$EixZaYVK1fsbw1ZfbX3OXePaWxn96p36WQoeG6Lruj3vjPGga31lW', FALSE, 'ACTIVE', NOW(3), NOW(3)),
    (3, 'Trần Văn C', 'tranvanc@example.com', '0901234569', '$2a$10$EixZaYVK1fsbw1ZfbX3OXePaWxn96p36WQoeG6Lruj3vjPGga31lW', FALSE, 'ACTIVE', NOW(3), NOW(3))
ON DUPLICATE KEY UPDATE full_name=VALUES(full_name);

-- 2. Cửa / Điểm kiểm soát (Access Units)
INSERT INTO access_units (unit_id, manager_id, unit_name, face_enabled, fingerprint_enabled, rfid_enabled, pin_enabled, remote_unlock_enabled, access_pin_hash, unlock_duration_sec, door_open_timeout_sec, created_at, updated_at)
VALUES
    (1, 1, 'Cửa nhà riêng', TRUE, TRUE, TRUE, TRUE, TRUE, '$2a$10$EixZaYVK1fsbw1ZfbX3OXePaWxn96p36WQoeG6Lruj3vjPGga31lW', 5, 60, NOW(3), NOW(3)),
    (2, 1, 'Cửa văn phòng', TRUE, TRUE, TRUE, FALSE, TRUE, NULL, 5, 45, NOW(3), NOW(3)),
    (3, 1, 'Cửa nhà xe', TRUE, TRUE, TRUE, FALSE, FALSE, NULL, 10, 90, NOW(3), NOW(3))
ON DUPLICATE KEY UPDATE unit_name=VALUES(unit_name);

-- 3. Thiết bị phần cứng IoT (Devices)
INSERT INTO devices (device_id, unit_id, device_uid, device_name, device_type, bootstrap_secret_hash, device_secret_hash, local_admin_pin_enabled, local_admin_pin_hash, hardware_version, firmware_version, lifecycle_status, last_seen_at, created_at, updated_at)
VALUES
    (1, 1, 'ESP32-DOOR-001', 'Smart Door Controller #1', 'DOOR_CONTROLLER', NULL, NULL, FALSE, NULL, 'ESP32-WROOM-32', 'v1.0.0', 'ACTIVE', NOW(3), NOW(3), NOW(3)),
    (2, 2, 'ESP32-DOOR-002', 'Smart Door Controller #2', 'DOOR_CONTROLLER', NULL, NULL, FALSE, NULL, 'ESP32-WROOM-32', 'v1.0.0', 'ACTIVE', NOW(3), NOW(3), NOW(3)),
    (3, 3, 'ESP32-DOOR-003', 'Smart Door Controller #3', 'DOOR_CONTROLLER', NULL, NULL, FALSE, NULL, 'ESP32-WROOM-32', 'v1.0.0', 'REGISTERED', DATE_SUB(NOW(3), INTERVAL 18 MINUTE), NOW(3), NOW(3))
ON DUPLICATE KEY UPDATE device_name=VALUES(device_name);

-- 4. Phân quyền truy cập theo từng cửa (User Access)
INSERT INTO user_access (account_id, unit_id, allow_face, allow_fingerprint, allow_rfid, allow_remote_unlock)
VALUES
    (1, 1, TRUE, TRUE, TRUE, TRUE),
    (2, 1, TRUE, FALSE, TRUE, TRUE),
    (3, 1, TRUE, FALSE, FALSE, FALSE),
    (1, 2, TRUE, TRUE, TRUE, TRUE),
    (2, 2, TRUE, FALSE, TRUE, TRUE)
ON DUPLICATE KEY UPDATE allow_face=VALUES(allow_face);

-- 5. Định danh / Phương thức mở cửa (Credentials)
INSERT INTO credentials (credential_id, account_id, credential_type, status, face_embedding, embedding_model, rfid_uid, device_id, local_template_id, created_at, revoked_at)
VALUES
    (1, 1, 'RFID', 'ACTIVE', NULL, NULL, 'A1B2C3D4', NULL, NULL, NOW(3), NULL),
    (2, 2, 'RFID', 'ACTIVE', NULL, NULL, 'E5F6G7H8', NULL, NULL, NOW(3), NULL),
    (3, 1, 'FACE', 'ACTIVE', 0x00, 'MobileFaceNet_v1', NULL, NULL, NULL, NOW(3), NULL)
ON DUPLICATE KEY UPDATE status=VALUES(status);

-- 6. Nhật ký ra vào mẫu (Access Logs)
INSERT INTO access_logs (access_log_id, access_uuid, unit_id, source_device_id, account_id, credential_id, method, result, reason_code, occurred_at, received_at)
VALUES
    (1, UUID(), 1, 1, 2, NULL, 'FACE', 'GRANTED', 'SUCCESS', DATE_SUB(NOW(3), INTERVAL 1 HOUR), DATE_SUB(NOW(3), INTERVAL 1 HOUR)),
    (2, UUID(), 1, 1, 3, NULL, 'FACE', 'DENIED', 'UNAUTHORIZED', DATE_SUB(NOW(3), INTERVAL 2 HOUR), DATE_SUB(NOW(3), INTERVAL 2 HOUR))
ON DUPLICATE KEY UPDATE result=VALUES(result);
