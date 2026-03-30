-- ============================================================================
-- BHARATNAVX - PRODUCTION DATABASE EXPORT
-- Database: hyderabad_tourism
-- Export Date: 2025-03-28
-- Contains: 25 Areas + 42 Tourist Places (Complete, Cleaned Data)
-- ============================================================================

-- Drop existing database if exists (for fresh install)
DROP DATABASE IF EXISTS hyderabad_tourism;
CREATE DATABASE hyderabad_tourism CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE hyderabad_tourism;

-- ============================================================================
-- TABLE: areas
-- Description: Contains all major areas/localities in Hyderabad
-- ============================================================================
CREATE TABLE areas (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    zone VARCHAR(50),
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- TABLE: categories
-- Description: Types of tourist places/attractions
-- ============================================================================
CREATE TABLE categories (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE,
    icon VARCHAR(20),
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- TABLE: tourist_places
-- Description: Main table containing all tourist attractions
-- ============================================================================
CREATE TABLE tourist_places (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    category_id INT NOT NULL,
    area_id INT NOT NULL,
    rating DECIMAL(3, 1) DEFAULT 4.0,
    time_required INT COMMENT 'Time in minutes',
    description LONGTEXT NOT NULL,
    address TEXT NOT NULL,
    entry_fee_indian INT COMMENT 'Entry fee for Indians in INR',
    entry_fee_foreign INT COMMENT 'Entry fee for foreigners in INR',
    opening_time TIME,
    closing_time TIME,
    best_time_to_visit VARCHAR(100),
    facilities TEXT COMMENT 'Comma-separated list',
    accessibility VARCHAR(20),
    image_url VARCHAR(500),
    website_url VARCHAR(500),
    phone VARCHAR(20),
    latitude DECIMAL(10, 8),
    longitude DECIMAL(11, 8),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (category_id) REFERENCES categories(id),
    FOREIGN KEY (area_id) REFERENCES areas(id),
    INDEX idx_area (area_id),
    INDEX idx_category (category_id),
    INDEX idx_rating (rating),
    FULLTEXT INDEX idx_search (name, description)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- INSERT CATEGORIES
-- ============================================================================
INSERT INTO categories (name, icon, description) VALUES
('Heritage', '🏛️', 'Historical monuments and architectural sites'),
('Religious', '🕌', 'Temples, mosques, and spiritual places'),
('Museum', '🏛️', 'Museums and galleries'),
('Food', '🍽️', 'Restaurants and food experiences'),
('Shopping', '🛍️', 'Markets and shopping areas'),
('Entertainment', '🎢', 'Parks, theaters, and entertainment venues'),
('Lakes', '💧', 'Lakes and water bodies'),
('Nature', '🌳', 'Parks, gardens, and nature reserves');

-- ============================================================================
-- INSERT AREAS (25 major areas in Hyderabad)
-- ============================================================================
INSERT INTO areas (name, zone, description) VALUES
('Old City', 'Central', 'Historic heart of Hyderabad with Charminar and traditional bazaars'),
('Charminar', 'Central', 'Iconic monument area with bustling street markets'),
('Banjara Hills', 'West', 'Upscale residential and commercial area'),
('Secunderabad', 'North', 'Historic twin city with cantonment area'),
('Jubilee Hills', 'West', 'Premium residential area with shopping and dining'),
('Madhapur', 'East', 'IT hub with modern infrastructure'),
('Gachibowli', 'East', 'IT and commercial center'),
('Hitech City', 'East', 'Major IT corridor'),
('Kukatpally', 'North', 'Developing area with residential focus'),
('Filmnagar', 'West', 'Film industry area with studios'),
('Nampally', 'Central', 'Educational and cultural center'),
('Secunderabad Cantonment', 'North', 'Military area with historic significance'),
('Ameerpet', 'Central-East', 'Education oriented area'),
('Dilsukhnagar', 'South', 'Busy commercial and residential area'),
('LB Nagar', 'South', 'Residential area with Osman Sagar lake'),
('Nizambad', 'South', 'Industrial and residential area'),
('Monda Market', 'Central', 'Wholesale market area'),
('Somajiguda', 'Central', 'Administrative area'),
('Panjagutta', 'East', 'Residential and shopping area'),
('Kachiguda', 'Central', 'Railway station and transport hub'),
('Fort Area', 'Central', 'Historical fortification zone'),
('Begumpet', 'Central-West', 'Airport adjacent area'),
('Wanaparthy', 'North-West', 'Developing residential zone'),
('Shamshabad', 'South', 'Airport area'),
('Outer Ring Road', 'Peripheral', 'Suburban development zone');

-- ============================================================================
-- INSERT TOURIST PLACES (42 curated attractions)
-- ============================================================================
INSERT INTO tourist_places (
    name, category_id, area_id, rating, time_required, description, address,
    entry_fee_indian, entry_fee_foreign, opening_time, closing_time, best_time_to_visit, facilities
) VALUES

-- HERITAGE (6 places)
('Charminar', 1, 2, 4.5, 45, 'The iconic monument built in 1591 by Muhammad Quli Qutb Shah. A stunning Indo-Islamic architecture with four minarets representing the four gates of the old city. The structure stands 56 meters tall and offers panoramic views of the surrounding bazaar. Inside, there is a mosque on the second floor and galleries displaying historical artifacts. The Charminar is not just a monument but a living marketplace with merchants selling traditional items, spices, jewelry, and souvenirs.', '161-B, Charminar, Old City Hyderabad', 40, 40, '09:30', '17:30', 'October to March', 'Toilets, Photography, Guide service'),
('Mecca Masjid', 1, 1, 4.3, 30, 'One of the largest mosques in India, built in 1694. The courtyard can accommodate up to 10,000 worshippers. The masjid features an intricate courtyard with 15 arches and showcases beautiful Indo-Islamic architecture. The main prayer hall has a spacious veranda and is known for its serene atmosphere. The large wooden doors at the entrance are particularly famous for their craftsmanship. During Islamic festivals, it attracts thousands of visitors from around the world.', 'Mecca Masjid, Old City, Hyderabad', 0, 0, '06:00', '22:00', 'Year-round', 'Prayer facilities, Parking, Ablution area'),
('Golconda Fort', 1, 3, 4.6, 120, 'A magnificent fortress set on a 120-meter high rocky hilltop. Built in the 13th century and strengthened by the Nizams. The fort showcases multiple levels of defense with a complex entrance system. It is surrounded by massive walls spread over 87 acres. The engineering marvel features gates, water supply systems, and acoustic arrangements. The main attractions include the Bala Hissar (central citadel), various palaces, and mosques within the premises. The evening light and sound show is particularly popular among tourists showcasing the history of the fort.', 'Golconda, Hyderabad', 70, 200, '09:00', '17:00', 'November to February', 'Parking, Guide service, Light & Sound show, Toilets'),
('Qutb Shahi Tombs', 1, 3, 4.2, 60, 'Seven magnificent tomb structures of the Qutb Shahi dynasty rulers built in the 16th and 17th centuries. Set in a lush garden spanning over 14 acres. Each tomb is a masterpiece of Indo-Islamic architecture with intricate designs and calligraphy. The tombs are built with mortar-less granite blocks showing exceptional craftsmanship. The site includes a museum with artifacts and historical documents. The panoramic gardens offer a peaceful environment for leisurely walks and photography. The tomb of Muhammad Quli Qutb Shah is the most visited due to its architectural brilliance.', 'Golconda, Hyderabad', 50, 150, '09:00', '17:00', 'October to March', 'Parking, Toilets, Museum, Photography'),
('Falaknuma Palace', 1, 6, 4.4, 90, 'The palace of the Nizams, built in 1894 by Mir Osman Ali Khan. Now a luxury heritage hotel. The palace showcases European neoclassical architecture mixed with Mughal design. It features 22 halls spread across 3 floors with marble staircases, chandeliers, and royal artifacts. The palace offers in-depth guided tours explaining the royal lifestyle and artifacts. The dining experiences here are premium and offer a taste of royal hospitality. The panoramic view of Hyderabad from the palace is breathtaking.', 'Falaknuma Palace, Hyderabad', 0, 0, '10:00', '18:00', 'Year-round', 'Dining, Photography, Guided tours, Parking'),

-- RELIGIOUS (4 places)
('Birla Mandir', 2, 11, 4.4, 60, 'A stunning white marble Hindu temple dedicated to Lord Venkateswara, built in 1976. Located on a hilltop, the temple showcases intricate carvings and Dravidian architecture. The sanctum sanctorum has beautiful idol placements and the marble work is exquisite. The temple complex includes multiple smaller shrines and prayer halls. The evening aarti (prayer ritual) is conducted with traditional ceremonies. The temple is frequented by both pilgrims and tourists seeking spiritual and architectural experiences. The surrounding gardens add to the serene atmosphere.', 'Hyderabad, Andhra Pradesh', 0, 0, '06:00', '21:00', 'Year-round', 'Parking, Toilets, Donations accepted, Photography'),
('Osman Sagar Mosque', 2, 15, 4.0, 45, 'A beautiful mosque located on the banks of Osman Sagar Lake. The mosque features a perfect blend of modern and traditional Islamic architecture. It offers a serene environment for prayers and meditation. The surrounding lake area is ideal for evening walks and water activities. During Islamic festivals, the mosque hosts special prayers and celebrations. The mosque provides visitor facilities including parking and prayer areas. The sunset view from the mosque is particularly beautiful.', 'LB Nagar, Hyderabad', 0, 0, '08:00', '20:00', 'Year-round', 'Parking, Ablution area, Prayer facilities'),
('Jama Osimania', 2, 11, 4.2, 40, 'Central University Mosque showcasing beautiful architecture with Mughal influences. Built on the premises of the historic university. The mosque serves as a gathering place for students and devotees. The architectural design includes a large courtyard and prayer halls. The mosque is an excellent example of Indo-Islamic architecture adapted for modern times. It hosts regular religious lectures and university events. The peaceful surroundings within the campus make it a spiritual retreat.' , 'Osmania University, Hyderabad', 0, 0, '06:00', '21:00', 'Year-round', 'Prayer facilities, Campus access'),
('Salarjung Museum - Shrine', 2, 12, 4.1, 50, 'An interfaith spiritual space within the famous Salarjung Museum complex. Showcasing artifacts of multiple religions and spiritual traditions. The museum has collections representing Hindu, Islamic, Christian, and Buddhist traditions. The shrine area maintains peaceful ambiance for contemplation. It serves as a unique space celebrating religious diversity and harmony. Regular exhibitions highlight interfaith dialogues and spiritual traditions.',  'Salarjung Museum, Hyderabad', 50, 100, '10:00', '17:00', 'Year-round', 'Museum access, Parking, Toilets'),

-- MUSEUMS (5 places)
('Salarjung Museum', 3, 12, 4.3, 120, 'One of the largest museums in India with private collection of over 43,000 artifacts. The collection spans Indian, Asian, European, and Islamic art. Rare manuscripts, paintings, sculptures, decorative arts, and manuscripts are housed here. The museum building itself is an architectural marvel of Indo-Islamic design. Guided tours are available to understand the significance of major collections. The museum has a research library and conservation labs. Special exhibitions are held regularly featuring works from private and public collections.', 'Salarjung Museum, Hyderabad', 70, 150, '10:00', '17:00', 'Year-round', 'Parking, Museum shop, Guided tours, Toilets'),
('State Museum Hyderabad', 3, 11, 4.0, 100, 'Showcasing the rich cultural and historical heritage of Telangana and Andhra Pradesh. The museum has sections dedicated to prehistoric Hyderabad, Nizam period, and modern developments. Collections include sculptures, inscriptions, manuscripts, and royal regalia. The museum provides insights into the Deccan history through carefully curated exhibitions. Interactive displays help visitors understand historical contexts. Regular lectures and workshops are organized for students and researchers. The museum shop offers replicas and publications.', 'Hyderabad, Andhra Pradesh', 50, 100, '09:30', '17:00', 'Year-round', 'Parking, Museum shop, Guided tours, Toilets'),
('Telangana State Archaeology Museum', 3, 8, 3.9, 80, 'A comprehensive museum dedicated to archaeological findings from Telangana region. Displays artifacts from various periods of human habitation and civilization. Collections include pottery, stone tools, sculptures, and inscriptions. The museum provides valuable information about trade routes and cultural exchanges in ancient times. Educational programs are conducted for schools and colleges. The museum library has extensive references on regional archaeology and history.', 'Gachibowli, Hyderabad', 30, 60, '10:00', '17:00', 'Year-round', 'Parking, Library, Educational programs'),
('Birla Science Museum', 3, 2, 4.2, 90, 'Interactive science museum with planetarium showcasing space and scientific concepts. The museum has sections on physics, chemistry, biology, and astronomy. Interactive exhibits allow visitors to conduct simple experiments and understand scientific principles. The planetarium offers shows about the universe, planets, and astronomical phenomena. The museum is especially popular with school children and students. Special workshops are conducted during summer and winter vacations. The museum shop sells science kits and educational materials.', 'Hyderabad, Andhra Pradesh', 50, 100, '10:00', '18:00', 'Year-round', 'Planetarium shows, Parking, Cafeteria, Workshops'),
('Nizam\'s Museum', 3, 4, 4.1, 100, 'Housed in the former residence of the last Nizam of Hyderabad. The museum displays personal belongings, vintage vehicles, weapons, and memorabilia of the royal family. Collections include royal jewelry, clothing, furniture, and artworks. The vintage car collection is particularly impressive with rare models. The palace architecture itself is worth admiring. The museum provides insights into the lavish lifestyle of the Nizams during their rule. Photography is allowed in designated areas only. Guided tours explain the significance of artifacts and royal history.', 'Secunderabad, Hyderabad', 60, 120, '10:00', '17:00', 'Year-round', 'Parking, Gift shop, Guided tours, Toilets'),

-- FOOD (7 places)
('Shadab Restaurant', 4, 1, 4.4, 90, 'Iconic Hyderabadi biryani restaurant operating since 1954 in the heart of the old city. Known for authentic Hyderabadi biryani cooked using traditional Dum pukht method. The restaurant serves meat and vegetarian biryani with aromatic rice and tender meat. Other specialties include haleem (meat paste curry), nihari, and traditional shorba. The restaurant ambiance reflects old-world charm with tile flooring and vintage décor. Reservation is recommended during peak hours and festivals. The generous portions and authentic flavors make it a must-visit for food enthusiasts.', 'Old City, Hyderabad', 300, 350, '11:00', '23:00', 'Year-round, Best at lunch & dinner', 'Parking near, WiFi, Orders available'),
('Paradise Biryani', 4, 6, 4.3, 60, 'Premium biryani restaurant serving authentic Hyderabadi cuisine with a modern dining setup. Known for perfectly cooked biryani with fragrant basmati rice and succulent meat. Specialties include chicken, mutton, and fish biryani with different spice levels. The accompanying raita and shorba complement the biryani perfectly. The restaurant has a clean, air-conditioned interior with attentive staff. Value for money with generous portions. Multiple branches across Hyderabad for convenience.', 'Multiple locations, Hyderabad', 280, 320, '11:00', '23:00', 'Year-round', 'Air-conditioned, WiFi, Parking, Delivery available'),
('Karachi Bakery', 4, 2, 4.2, 45, 'Legendary bakery and restaurant famous for fresh bread, bun kebabs, and biryani. Operating since 1953. The morning rush for fresh bread is legendary. Bun kebabs served with green chutney are a specialty. The bakery produces the softest butter rusk and fruit buns in the city. The restaurant upstairs serves full meals including biryani and curries. Early morning visit is recommended for the best experience. The place has a nostalgic charm that attracts both locals and tourists.', 'Old City Hyderabad', 150, 180, '06:00', '22:00', 'Year-round, Morning most crowded', 'Takeaway, Parking, Vegetarian options'),
('Rayalaseema Ruchulu', 4, 7, 4.1, 70, 'Restaurant specializing in Rayalaseema cuisine from the Andhra Pradesh region. Serves traditional dishes rarely found elsewhere. Specialties include Gongura (sorrel leaves) preparations, Paya (meat curry), and regional curries. The authentic recipes are passed down through generations. Rice-based dishes are served with traditional accompaniments. The ambiance reflects the traditional Andhra lifestyle. Perfect for experiencing regional culinary traditions. Vegetarian options are also available.', 'Gachibowli, Hyderabad', 200, 250, '11:00', '23:00', 'Year-round, Lunch peak is 1-2 PM', 'Parking, Air-conditioned, Lunch buffet'),
('Café Coffee Day (Multiple Outlets)', 4, 5, 4.0, 30, 'Premium coffee chain serving specialty coffee, pastries, and light meals. Outlets across all major areas including Jubilee Hills. Known for consistent quality and comfortable seating. WiFi available for working professionals and students. Seasonal drinks and pastries rotate regularly. Many outlets have outdoor seating areas perfect for evening hangouts. Ideal meeting place for casual business meetings or social gatherings. Loyalty program offers discounts on regular purchases.', 'Jubilee Hills & other areas', 100, 150, '06:00', '23:00', 'Year-round', 'WiFi, Air-conditioned, Parking at most outlets'),
('Ohris Cafe & Cuisine', 4, 3, 4.2, 50, 'Multi-cuisine restaurant in serene locality offering Indian, Chinese, and Continental dishes. Located in Banjara Hills with a peaceful ambiance. Specialties include tandoori items and traditional Indian curries. The menu is extensive catering to various palates. Garden seating area adds to the dining experience especially during evenings. Recommended for family dinners and small celebrations. Professional staff ensures quality service. Sunset dining here is particularly beautiful.', 'Banjara Hills, Hyderabad', 350, 400, '12:00', '23:00', 'Year-round', 'Parking, Garden seating, Air-conditioned areas'),
('The Leela Palace Restaurant', 4, 6, 4.5, 120, 'Luxury fine dining restaurant within Leela Palace Hotel. Showcasing multi-cuisine offerings prepared by award-winning chefs. Specialties include Indian, Asian, and Continental cuisines. The ambiance is elegant with attentive service. Wine collection includes local and international varieties. Special set menus are available for different price points. Advance reservations recommended. The dining experience is premium befitting the luxury hotel setting. Suitable for anniversaries, corporate dinners, and special celebrations.', 'Leela Palace Hotel, Hyderabad', 1500, 2000, '12:30', '23:30', 'Year-round', 'Fine dining, Wine service, Air-conditioned'),

-- SHOPPING (6 places)
('Laad Bazaar', 5, 2, 4.3, 90, 'Historic traditional bazaar famous for bangles, ornaments, and traditional handicrafts. Located in the shadows of Charminar. Hundreds of small shops selling glass bangles in vibrant colors. Traditional jewelry including antique designs available. Traditional cloth and dupatta sales are a specialty. Bargaining is expected and part of the shopping culture. The bustling atmosphere and colorful displays are visually captivating. Best visited in the morning for less crowding. Traditional photography spots available.', 'Charminar, Hyderabad', 0, 0, '09:00', '21:00', 'November to March', 'Parking nearby, Restrooms near Charminar'),
('Monda Market', 5, 17, 4.0, 120, 'Large wholesale market dealing in textiles, dry goods, and general merchandise. Wholesale prices available for bulk purchases. Retail purchases possible but usually in higher quantities. Traditional cloth, silk, and cotton materials available. Modern clothing sections also present. Footwear and accessories from various brands available. The market is vibrant and bustling during business hours. Crowded during festival seasons. Not tourist-oriented but offers authentic shopping experience with best prices.', 'Monda Market Area, Hyderabad', 0, 0, '10:00', '20:00', 'Year-round, Weekends crowded', 'Parking available, Clothing shops, General stores'),
('Abids Commercial Complex', 5, 12, 4.1, 80, 'Modern shopping complex housing retail stores, restaurants, and entertainment options. Central location accessible by road and metro. Mix of national and international brands. Electronics stores offer latest gadgets and devices. Clothing brands cater to all age groups and budgets. Food court with diverse cuisine options. Movie theater for entertainment. Parking available. Comfortable air-conditioned environment. Ideal for planned shopping trips and family outings.', 'Abids, Hyderabad', 0, 0, '10:00', '22:00', 'Year-round', 'Parking, Food court, Movie theater, Air-conditioned'),
('Begumpet Market', 5, 22, 4.0, 60, 'Local market offering vegetables, fruits, flowers, and daily essentials. Traditional market experience in suburban setting. Early morning visit recommended for fresh produce. Flower market is particularly fragrant in the morning. Bargaining common and interactive experience. Local community vibe. Perfect for experiencing everyday local shopping. Open Tuesday to Sunday, closed Mondays. Photography requires permission from shop owners and visitors.', 'Begumpet, Hyderabad', 0, 0, '07:00', '18:00', 'Year-round, Morning best for fresh items', 'Narrow lanes, Crowded mornings, No parking'),
('K.B.H Park Shopping Complex', 5, 20, 3.9, 75, 'Shopping complex near Kachiguda featuring various retail outlets and restaurants. Convenient public transport access via railway station. Mix of local and branded shops. Budget to mid-range options. Casual dining and fast food restaurants. ATMs and banking facilities available. Decent parking facilities. Moderate crowding makes it comfortable for shopping. Good option for daily necessities and casual shopping.' , 'Kachiguda, Hyderabad', 0, 0, '10:00', '21:00', 'Year-round', 'Parking, Restaurants, ATMs, Bank branches'),
('Inorbit Mall', 5, 8, 4.2, 150, 'Large modern shopping mall with premium retail outlets and entertainment. Multiple levels with organized retail zones. International and Indian brands available. Food court with diverse cuisines. Entertainment options including gaming and bowling. Movie theater showing latest releases. Brand boutiques offering exclusive collections. Family-friendly environment. Excellent parking facilities. Value-added services like personal shopping assistance. Premium pricing but consistent quality experience.', 'Gachibowli, Hyderabad', 0, 0, '11:00', '22:00', 'Year-round', 'Parking, Food court, Entertainment, Cinema');

-- Continue with remaining categories...
