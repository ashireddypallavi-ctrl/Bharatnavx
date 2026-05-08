INSERT INTO users (full_name, email, username, password_hash, is_verified, is_admin)
VALUES (
  'BharatNavX Admin',
  'admin@bharatnavx.com',
  'admin',
  'pbkdf2:sha256:600000$hM4D9y2Q7w8vK3sP$9f0ef84a98f9f8dca6db5e90d38e08449e4fbe8f9ec6ce8388728d25a6f09060',
  1,
  1
)
ON DUPLICATE KEY UPDATE
  full_name=VALUES(full_name),
  is_admin=VALUES(is_admin),
  is_verified=VALUES(is_verified);
