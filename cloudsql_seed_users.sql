INSERT INTO users (full_name, email, username, password_hash, is_verified, is_admin)
VALUES
  (
    'BharatNavX Admin',
    'admin@bharatnavx.com',
    'admin',
    '790f48e3ba51e2d0762e7d4a74d4076a62cfb34d44e3dfbc43798fe9ff399602',
    1,
    1
  ),
  (
    'Test User',
    'test@example.com',
    'testuser',
    '8776f108e247ab1e2b323042c049c266407c81fbad41bde1e8dfc1bb66fd267e',
    1,
    0
  )
ON DUPLICATE KEY UPDATE
  full_name = VALUES(full_name),
  password_hash = VALUES(password_hash),
  is_verified = VALUES(is_verified),
  is_admin = VALUES(is_admin);
