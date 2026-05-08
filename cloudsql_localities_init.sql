CREATE TABLE IF NOT EXISTS localities_data (
    id INT AUTO_INCREMENT PRIMARY KEY,
    `Area` VARCHAR(120) NOT NULL,
    `Zone (Hyderabad Side)` VARCHAR(40),
    `Exact House Address (Rent)` TEXT,
    `Rent Amount` INT,
    `Exact PG/Hostel Address` TEXT,
    `PG Rent` INT,
    `Nearby School` VARCHAR(255),
    `Nearby College` VARCHAR(255),
    `Nearest Metro Station` VARCHAR(255),
    `Nearest Hospital` VARCHAR(255),
    `Safety Rating (1-10)` INT,
    `Safety Status` VARCHAR(80),
    `Crime Level` VARCHAR(80),
    `Street Lighting Status` VARCHAR(80),
    `Police Patrol Status` VARCHAR(80)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
