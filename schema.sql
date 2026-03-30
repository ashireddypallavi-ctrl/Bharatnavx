-- ================================================================
-- BHARATNAVX — HYDERABAD SMART TOURISM
-- COMPLETE CLEAN DATABASE — FINAL VERSION
-- 25 Areas · 130+ Places · Zero Duplicates
-- HOW TO USE: Run this entire file once in MySQL Workbench
--             It drops and recreates everything cleanly.
-- ================================================================

DROP DATABASE IF EXISTS hyderabad_tourism;
CREATE DATABASE hyderabad_tourism CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE hyderabad_tourism;

-- ================================================================
-- TABLES
-- ================================================================
CREATE TABLE areas (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    area_name   VARCHAR(100) NOT NULL UNIQUE,
    zone        VARCHAR(50),
    description VARCHAR(255)
);

CREATE TABLE tourist_places (
    id                INT AUTO_INCREMENT PRIMARY KEY,
    name              VARCHAR(200) NOT NULL UNIQUE,
    category          ENUM('Heritage','Religious','Museum','Food & Dining','Nature & Parks','Shopping','Entertainment','Lakes & Waterfront') NOT NULL,
    rating            DECIMAL(2,1) NOT NULL DEFAULT 4.0,
    area_id           INT NOT NULL,
    time_required     DECIMAL(3,1) NOT NULL,
    description       TEXT NOT NULL,
    highlights        TEXT,
    entry_fee_indian  DECIMAL(8,2) DEFAULT 0.00,
    entry_fee_foreign DECIMAL(8,2) DEFAULT 0.00,
    best_time         VARCHAR(150),
    timings           VARCHAR(200),
    address           VARCHAR(300),
    latitude          DECIMAL(10,7),
    longitude         DECIMAL(10,7),
    google_maps_url   VARCHAR(500),
    tips              TEXT,
    nearest_metro     VARCHAR(100),
    is_must_see       TINYINT(1) DEFAULT 0,
    is_free           TINYINT(1) DEFAULT 0,
    FOREIGN KEY (area_id) REFERENCES areas(id)
) ENGINE=InnoDB;

CREATE TABLE daily_plans (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    user_id    INT NOT NULL,
    num_days   INT NOT NULL,
    plan_json  LONGTEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ================================================================
-- 25 AREAS
-- ================================================================
INSERT INTO areas (area_name, zone, description) VALUES
('Charminar & Old City',      'Old City',  'Historic heart of Hyderabad with centuries-old bazaars, mosques and monuments'),
('Golconda',                  'West',      'Ancient fort-city with Qutb Shahi tombs and world-famous diamond trade history'),
('Banjara Hills',             'West',      'Upscale residential and commercial hub with premium dining, malls and galleries'),
('Jubilee Hills',             'West',      'Leafy elite neighbourhood with KBR Park, boutique cafes and film industry offices'),
('Hitech City & Madhapur',    'West',      'IT corridor and modern entertainment zone with multiplexes and food courts'),
('Secunderabad',              'North',     'Twin city with colonial-era architecture, bustling Clock Tower market and Paradise Biryani'),
('Abids & Nampally',          'Central',   'Central Hyderabad with State Museum, public gardens and railway hub'),
('Tank Bund & Hussain Sagar', 'Central',   'Iconic lakefront connecting twin cities — Necklace Road, NTR Gardens, Buddha statue'),
('Gachibowli & Nanakramguda', 'West',      'Financial district with DLF Cyber City and Outer Ring Road connectivity'),
('LB Nagar & Uppal',          'East',      'Eastern Hyderabad with large residential pockets and Uppal cricket stadium'),
('Shamshabad',                'South',     'International airport zone on the Outer Ring Road belt'),
('Hayathnagar & Ramoji',      'East',      'Eastern suburbs — home to the Guinness-certified Ramoji Film City'),
('Kukatpally & KPHB',         'North',     'Dense residential belt with Forum Mall and IKEA flagship store'),
('Kondapur & Kothaguda',      'West',      'Expanding IT suburb with botanical gardens and growing restaurant scene'),
('Chilkur & Gandipet',        'West',      'Lake belt on city outskirts — Osman Sagar reservoir, Chilkur temple, Mrugavani National Park'),
('Ameerpet',                  'Central',   'Education and coaching hub with Birla Mandir and commercial markets'),
('Begumpet & Somajiguda',     'Central',   'Diplomatic enclave and upscale commercial corridor'),
('Tarnaka & Malkajgiri',      'East',      'Eastern suburb with Osmania University and residential parks'),
('Dilsukhnagar',              'South',     'Bustling southern suburb and major commercial zone'),
('Mehdipatnam & Tolichowki',  'South',     'Southern Hyderabad with diverse food culture and Shah Ghouse'),
('Miyapur & Chandanagar',     'North',     'Western suburb with growing metro connectivity'),
('Kompally & Medchal',        'North',     'Northern outskirts with resorts, forests and open landscapes'),
('Patancheru & Sangareddy',   'West',      'Industrial and heritage corridor on city outskirts'),
('Yapral & Alwal',            'North',     'Cantonment area with parks, heritage bungalows and open spaces'),
('Medak & Nizamabad Road',    'North',     'Day-trip belt — Medak Cathedral, Medak Fort, Sanghi Temple');

-- ================================================================
-- ALL PLACES
-- ================================================================
INSERT INTO tourist_places
(name,category,rating,area_id,time_required,description,highlights,entry_fee_indian,entry_fee_foreign,best_time,timings,address,latitude,longitude,google_maps_url,tips,nearest_metro,is_must_see,is_free)
VALUES

-- ── CHARMINAR & OLD CITY ──────────────────────────────────────
('Charminar','Heritage',4.8,1,2.5,'Built in 1591 by Sultan Muhammad Quli Qutb Shah to commemorate the end of a devastating plague. Four grand arches face the four cardinal directions and four minarets soar 56 metres into the city skyline. The upper floors contain a mosque in continuous use for over 400 years.','Four 56-metre minarets,Mosque in use since 1591,Gateway to Laad Bazaar pearls market,Best at sunset when illuminated',25,300,'Early morning 7–9 AM before crowds, or evenings when lit','Sat–Thu: 9:30 AM – 5:30 PM. Closed Fridays.','Charminar Rd, Char Kaman, Ghansi Bazaar, Hyderabad 500002',17.3616,78.4747,'https://maps.google.com/?q=Charminar+Hyderabad','Stairs are steep — wear flat shoes. Avoid Friday afternoons. Hire ASI guide ₹200.','MGBS (then walk)',1,0),

('Chowmahalla Palace','Heritage',4.6,1,2.0,'Official palace of the Asaf Jahi Nizams. Contains the opulent Khilwat Mubarak Grand Durbar Hall with Belgian crystal chandeliers, the largest weighing 500 kg. Houses Nizam state cars, royal thrones and arms. Won UNESCO Asia-Pacific Award 2010.','500 kg Belgian crystal chandelier,Nizam royal carriages and vintage cars,UNESCO Asia-Pacific Award 2010,Khilwat Mubarak Grand Durbar Hall',80,400,'Weekday mornings before school groups','Sat–Thu: 10:00 AM – 5:00 PM. Closed Fridays.','Motigalli, Khilwat, Hyderabad 500002',17.3568,78.4694,'https://maps.google.com/?q=Chowmahalla+Palace+Hyderabad','Audio guides ₹50. Budget 2 hours minimum.','MGBS',1,0),

('Falaknuma Palace','Heritage',4.9,1,3.0,'Perched 2,000 feet above Hyderabad. Built in 1884, acquired by the 6th Nizam, restored by Taj Hotels in 2010. Non-guests visit via Heritage Walk giving access to Jade Room, Japanese Room and the world''s longest private dining table (101 seats).','Heritage Walk for non-guests,World''s longest private dining table,Horse-drawn carriage ride to entrance,Panoramic views of Old Hyderabad',1500,1500,'Heritage Walk: 10 AM or 3 PM (pre-book 3–4 days ahead)','Heritage Walk: 10:00 AM and 3:00 PM. High Tea: 3:30 PM.','Engine Bowli, Falaknuma, Hyderabad 500053',17.3268,78.4688,'https://maps.google.com/?q=Falaknuma+Palace+Hyderabad','Book via tajhotels.com. Smart casual dress code enforced.','Falaknuma MMTS (then auto)',1,0),

('Purani Haveli','Heritage',4.2,1,1.5,'The 200-metre-long private wardrobe of the 6th Nizam — who never wore the same outfit twice in 35 years. The adjacent Nizam''s Museum displays Silver Jubilee gifts including a solid silver model railway 7.5 feet long.','200-metre private wardrobe,Solid silver model railway,Historical palace architecture',100,200,'Weekday mornings','Daily: 10:00 AM – 5:00 PM. Last entry 4:30 PM.','Purani Haveli Road, Darulshifa, Hyderabad 500002',17.3631,78.4797,'https://maps.google.com/?q=Purani+Haveli+Hyderabad','Combine with Charminar and Chowmahalla for a full Old City day.','MGBS',0,0),

('Paigah Tombs','Heritage',4.2,1,1.5,'Ornate marble mausoleums of the Paigah nobles near Santosh Nagar. Built 18th–20th centuries, masterpieces of Indo-Saracenic architecture with intricate floral tilework and geometric lattice screens.','Ornate marble lattice screens,Indo-Saracenic architecture,Rarely visited — authentic atmosphere',0,0,'Morning visits; quiet on weekdays','Open daily sunrise to sunset.','Santosh Nagar, Old City, Hyderabad 500028',17.3520,78.4750,'https://maps.google.com/?q=Paigah+Tombs+Hyderabad','No entry fee. Hire local guide at entrance. 20 min auto from Charminar.','MGBS (then auto)',0,1),

('Naya Qila (New Fort)','Heritage',4.0,1,1.0,'19th-century Nizam-era military fort with massive perimeter walls, large gateway and inner courtyards. Less touristy and offers quiet exploration.','Nizam-era military fort,Massive perimeter walls,Less crowded',20,50,'Morning hours','Daily: 9:00 AM – 5:00 PM.','Purana Qila Road, Old City, Hyderabad',17.3570,78.4620,'https://maps.google.com/?q=Naya+Qila+Hyderabad','Carry water. Basic facilities only.','MGBS',0,0),

('Khilwat Mubarak','Heritage',4.1,1,1.0,'The Grand Durbar Hall within Chowmahalla Palace where Nizams received dignitaries. Italian marble floors, Belgian chandeliers and Venetian glass columns. Site of Hyderabad''s accession to India in 1948.','Site of Hyderabad accession 1948,Italian marble floors,Venetian glass columns',80,400,'Included in Chowmahalla visit','Sat–Thu: 10:00 AM – 5:00 PM.','Motigalli, Khilwat, Hyderabad 500002',17.3568,78.4694,'https://maps.google.com/?q=Chowmahalla+Palace+Hyderabad','Included in Chowmahalla Palace entry ticket.','MGBS',0,0),

('Chowmahalla Palace Clock Tower','Heritage',4.1,1,0.5,'Historic clock tower within the Chowmahalla Palace complex, a fine example of European-influenced Nizam-era architecture.','Nizam architecture,Clock tower,Palace complex',0,0,'Daytime','Included in palace timings','Chowmahalla Palace, Hyderabad',17.3568,78.4694,'https://maps.google.com/?q=Chowmahalla+Palace+Hyderabad','Part of Chowmahalla entry ticket.','MGBS',0,0),

('Mecca Masjid','Religious',4.6,1,1.0,'One of India''s oldest and largest mosques. Foundation laid in 1617, completed 1694 — 77 years of construction. Central arch built with bricks from Mecca. Holds 10,000 worshippers. Nizam tombs enshrined inside.','Bricks sourced from Mecca,77 years of construction,Capacity 10,000 worshippers,Nizam tombs within complex',0,0,'Early morning or late evening; not during Friday prayers 12–2 PM','Open daily 9 AM – 5:30 PM. Closed Fri 12–2 PM.','Pathergatti Road, Ghansi Bazaar, Hyderabad 500002',17.3601,78.4736,'https://maps.google.com/?q=Mecca+Masjid+Hyderabad','Head scarf for women. Remove footwear at main gate.','MGBS',1,1),

('Jama Masjid (Old City)','Religious',4.3,1,1.0,'Magnificent 17th-century mosque in Mughal-Deccan architectural style with a large central courtyard, high minarets and intricate stucco decorations.','17th century Mughal-Deccan architecture,Large central courtyard,Friday prayers draw thousands',0,0,'Morning visits; avoid Friday 12–2 PM','Open daily.','Old City, Near Charminar, Hyderabad 500002',17.3582,78.4690,'https://maps.google.com/?q=Jama+Masjid+Old+City+Hyderabad','Dress modestly. Remove footwear.','MGBS',0,1),

('Hussain Shah Wali Dargah','Religious',4.3,1,1.0,'Historic Sufi shrine attracting both Hindu and Muslim devotees. Beautiful qawwali music performed on Thursday evenings.','Sufi shrine,Qawwali Thursday evenings,Hindu-Muslim unity',0,0,'Thursday evenings for qawwali','5:00 AM – 10:00 PM','Old City, Hyderabad',17.3580,78.4760,'https://maps.google.com/?q=Hussain+Shah+Wali+Dargah+Hyderabad','Thursday qawwali is a must. Dress modestly.','Charminar',0,1),

('Salar Jung Museum','Museum',4.6,1,3.5,'Third largest museum in India. 43,000+ objects from 35 countries spanning 5,000 years. The Veiled Rebecca marble sculpture and the double-faced musical clock are unmissable.','Veiled Rebecca — world-famous marble sculpture,Musical clock strikes at noon,Tipu Sultan belongings,India''s 3rd largest museum',50,300,'Arrive 11:45 AM to see musical clock strike noon','Sat–Thu: 10:00 AM – 5:00 PM. Closed Fridays.','Salar Jung Road, Darulshifa, Hyderabad 500002',17.3714,78.4804,'https://maps.google.com/?q=Salar+Jung+Museum+Hyderabad','Budget 3–4 hours. Audio guide ₹50 — highly recommended.','MGBS',1,0),

('Nizam''s Museum (Purani Haveli)','Museum',4.4,1,1.5,'Displays 200+ gifts to the 7th Nizam on his Silver and Golden Jubilees. Centrepiece: solid silver model railway 7.5 feet long. Also solid gold tiffin carrier, jewelled swords, gifts from world leaders.','Solid silver model railway 7.5 feet long,Solid gold tiffin carrier,Gifts from world leaders',100,200,'Morning visits','Daily: 10:00 AM – 5:00 PM. Last entry 4:30 PM.','Purani Haveli, Old City, Hyderabad 500002',17.3631,78.4797,'https://maps.google.com/?q=Nizam+Museum+Hyderabad','Photography allowed in most sections.','MGBS',0,0),

('City Museum Hyderabad','Museum',4.2,1,1.5,'Opened 2012 inside heritage Dome at MGBS. Narrates 2,000 years of Hyderabad history through dioramas, interactive displays, archival photos and multimedia.','2,000 years of Hyderabad history,Interactive multimedia,Scale model of historic Hyderabad,Air-conditioned throughout',30,100,'Any time; good during afternoon heat','Daily: 10:30 AM – 5:00 PM.','Dome, Mahatma Gandhi Bus Stand, Hyderabad 500001',17.3778,78.4780,'https://maps.google.com/?q=City+Museum+Hyderabad','Start your Hyderabad trip here for excellent context.','MGBS',0,0),

('Charminar Street Food Walk','Food & Dining',4.9,1,2.5,'The lanes radiating from Charminar represent Hyderabad''s culinary soul. Nimrah Café (est. 1949) serves Irani chai with Osmania biscuits at dawn. Hotel Shadab serves UNESCO-recognised Hyderabadi haleem.','Nimrah Café Irani chai since 1949,UNESCO Heritage Haleem at Hotel Shadab,Lukhmi and double ka meetha,Double ka meetha and phirni desserts',0,0,'Evenings 6–10 PM; Ramzan for haleem at its peak','Most stalls: 7 AM – 11 PM. Nimrah Café: 5 AM – 11:30 PM.','Charminar Road and surrounding lanes, Hyderabad 500002',17.3616,78.4747,'https://maps.google.com/?q=Charminar+Street+Food+Hyderabad','Cash only. Start at Nimrah for chai, end at Shadab. Walking only.','MGBS',1,1),

('Hotel Shadab','Food & Dining',4.7,1,1.0,'Open since 1953. Synonymous with Hyderabadi haleem — UNESCO Intangible Cultural Heritage. During Ramzan, queues stretch 300 metres from 5 AM. The nihari and deg-cooked biryani are equally revered.','UNESCO Heritage Hyderabadi Haleem,Ramzan night destination since 1953,Nihari and Paya specialties',0,0,'For haleem: 7 PM onwards daily; Ramzan for ultimate experience','Daily: 7:00 AM – 12:00 AM.','High Court Road, Ghansi Bazaar, Old City, Hyderabad 500002',17.3641,78.4748,'https://maps.google.com/?q=Hotel+Shadab+Hyderabad','During Ramzan arrive before 7 PM or it runs out. Cash only.','MGBS',1,1),

('Nimrah Café & Bakery','Food & Dining',4.8,1,0.5,'Established 1949 beside Mecca Masjid. Birthplace of the Hyderabadi breakfast ritual — Irani chai with Osmania biscuits. Opens at 5 AM. Standing room only at peak hours.','Irani chai since 1949,Osmania biscuits,Opens at 5 AM,Standing room only',0,0,'Early morning 5–8 AM for the real experience','Daily: 5:00 AM – 11:30 PM.','Beside Mecca Masjid, Pathergatti, Hyderabad 500002',17.3601,78.4736,'https://maps.google.com/?q=Nimrah+Cafe+Hyderabad','Standing experience. Chai ₹15, biscuits ₹10.','MGBS',1,1),

('Laad Bazaar Street Food','Food & Dining',4.6,1,1.5,'The 400-year-old bangle market doubles as a casual street food experience. Roasted groundnuts, bhel puri, Karachi bakery biscuits and Irani chai.','Combined shopping and street food,Karachi bakery biscuits,Irani chai from corner stalls',0,0,'Evening 5–9 PM','Street vendors: 10 AM – 10 PM.','Laad Bazaar Road, Charminar, Hyderabad 500002',17.3608,78.4735,'https://maps.google.com/?q=Laad+Bazaar+Hyderabad','Cash only. Eat while walking.','MGBS',0,1),

('Laad Bazaar (Choodi Bazaar)','Shopping',4.7,1,2.0,'400-year-old bangle market running from Charminar to Mecca Masjid. 2,000+ shops sell Hyderabadi lac bangles, genuine pearls, silver filigree, natural ittar and bridal fabrics.','Hyderabadi lac bangles,Natural Ittar perfume shops,Genuine Hyderabadi pearls,Traditional bridal jewellery',0,0,'Mornings 10 AM – 1 PM; evenings after Charminar','Daily: 10:00 AM – 9:30 PM.','Laad Bazaar Road, Charminar, Hyderabad 500002',17.3608,78.4735,'https://maps.google.com/?q=Laad+Bazaar+Hyderabad','Bargain 20–30%. Buy pearls from certified shops only.','MGBS',1,1),

('Patherghatti Pearl Market','Shopping',4.5,1,1.5,'Hyderabad is the world''s pearl processing capital — 90%+ of global processing happens here. Patherghatti is the centre of the legitimate trade. Prices 30–50% below Western markets.','World pearl capital — 90% global processing,30–50% below international retail,Bidriwork silver inlay craft,Mangatrai est. 1895 — most trusted',0,0,'Morning 10 AM – 1 PM','Daily: 10:00 AM – 8:30 PM.','Patherghatti, Near Charminar, Hyderabad 500002',17.3619,78.4742,'https://maps.google.com/?q=Patherghatti+Hyderabad','Only buy certified pearls. Ask for grading certificate.','MGBS',0,1),

('Patherghatti Antique Street','Shopping',4.2,1,1.0,'Street near Charminar selling vintage watches, old cameras, antique coins, rare stamps and pre-independence memorabilia.','Vintage cameras,Antique coins,Rare stamps',0,0,'Morning 11 AM – 1 PM','11:00 AM – 8:00 PM','Near Charminar, Hyderabad',17.3616,78.4747,'https://maps.google.com/?q=Patherghatti+Hyderabad','Rare finds possible. Bargain hard.','Charminar',0,1),

('Bidri Craft Workshops Old City','Shopping',4.3,1,1.0,'Watch artisans create Bidriware — zinc-copper alloy inlaid with pure silver. GI-certified craft unique to this region.','Live craft demonstration,Bidriware making,Silver inlay,GI certified',0,0,'Morning 10 AM – 12 PM','10:00 AM – 7:00 PM','Charminar area, Hyderabad',17.3616,78.4747,'https://maps.google.com/?q=Bidri+Craft+Hyderabad','Watch the craft being made. Buy from artisans directly.','Charminar',0,1),

('Charminar Unani Dawa Khana','Heritage',4.0,1,0.5,'Historic Unani medicine shop established during Nizam era. Sells traditional herbal medicines and Hyderabadi health remedies.','Nizam-era heritage,Unani medicine,Herbal remedies',0,0,'Any time','9:00 AM – 9:00 PM','Charminar area, Hyderabad',17.3616,78.4747,'https://maps.google.com/?q=Unani+Dawa+Khana+Hyderabad','Unique cultural experience.','Charminar',0,1),

-- ── GOLCONDA ─────────────────────────────────────────────────
('Golconda Fort','Heritage',4.7,2,3.5,'13th-century fort-city and global hub of the diamond trade — the Koh-i-Noor, Hope Diamond and Regent Diamond all passed through here. Outer wall spans 11 km with 87 bastions. A handclap at main gate Fateh Darwaza echoes clearly to the hilltop 1 km away.','Koh-i-Noor diamond trade history,Acoustic clap trick at Fateh Darwaza,87 bastions and panoramic views,Nightly Sound and Light Show',35,500,'Early morning for exploring; evenings for Sound & Light Show','Daily: 9:00 AM – 5:30 PM. S&L Show: Hindi 6:30 PM, English 7:45 PM.','Ibrahim Bagh, Golconda, Hyderabad 500008',17.3833,78.4011,'https://maps.google.com/?q=Golconda+Fort+Hyderabad','Wear sturdy shoes — 400+ steps. Carry water. ASI guides ₹300.','Mehdipatnam (then auto 20 min)',1,0),

('Qutb Shahi Tombs','Heritage',4.5,2,2.0,'Royal necropolis of the Qutb Shahi dynasty (1518–1687), 1 km from Golconda Fort. Seven generations of sultans rest in magnificent domed tombs blending Persian, Pathan and Hindu architecture. Aga Khan Trust restoration completed 2021.','Seven royal tombs in one complex,Aga Khan Trust restoration 2021,Persian-Pathan-Hindu architecture blend,Serene gardens',35,200,'Morning or late afternoon for golden-hour photography','Sat–Thu: 9:30 AM – 5:30 PM. Closed Fridays.','Near Ibrahim Bagh, Golconda, Hyderabad 500008',17.3928,78.3992,'https://maps.google.com/?q=Qutb+Shahi+Tombs+Hyderabad','Combine with Golconda Fort same day.','Mehdipatnam (then auto)',0,0),

('Taramati Baradari','Heritage',4.3,2,1.5,'17th-century pavilion built by Ibrahim Quli Qutb Shah for his court singer Taramati. Twelve arches and a central performance stage with views over Ibrahim Bagh reservoir and the distant Golconda Fort silhouette.','17th-century Qutb Shahi pavilion,Views of Golconda Fort on horizon,Arched verandahs and performance stage',50,200,'Late afternoon for sunset views towards Golconda','Daily: 10:00 AM – 5:30 PM.','Ibrahim Bagh, Near Golconda, Hyderabad',17.3780,78.3910,'https://maps.google.com/?q=Taramati+Baradari+Hyderabad','Combine with Golconda Fort and Qutb Shahi Tombs same day.','Mehdipatnam (then auto)',0,0),

('Golconda Sound & Light Show','Entertainment',4.6,2,1.5,'Nightly 60-minute narrated history of the Qutb Shahi kingdom — diamond trade, Taramati, and dramatic fall of the fort in 1687. World-class acoustics and lighting.','Golconda history under illuminated fort,Hindi 6:30 PM and English 7:45 PM,60-minute spectacular narration',130,200,'English show 7:45 PM recommended','Hindi: 6:30 PM. English: 7:45 PM. Closed Mondays.','Golconda Fort, Hyderabad 500008',17.3833,78.4011,'https://maps.google.com/?q=Golconda+Fort+Hyderabad','Book in advance Oct–Feb. Light jacket in winter.','Mehdipatnam Metro (then auto)',1,0),

('Golconda Fort Fateh Darwaza','Heritage',4.6,2,0.5,'Main gate of Golconda Fort, famous for the acoustic trick — a single clap echoes clearly to the hilltop pavilion 1 km away.','Acoustic clap trick,Main fort entrance,Historic gates',0,0,'Morning when crowd is thin','9:00 AM – 5:30 PM (part of fort)','Golconda Fort, Hyderabad',17.3833,78.4011,'https://maps.google.com/?q=Golconda+Fort+Hyderabad','Included in Golconda Fort ticket.','Mehdipatnam (then auto)',1,0),

('Golconda Crafts Emporium','Shopping',4.0,2,1.0,'Government crafts store near Golconda selling authentic Telangana handicrafts — Bidriware, Ikat textiles, Kalamkari and Nirmal art at fixed MRP prices.','Bidriware,Ikat textiles,Kalamkari,Fixed MRP prices',0,0,'Any time','10:00 AM – 7:00 PM','Near Golconda Fort, Hyderabad',17.3850,78.4020,'https://maps.google.com/?q=Golconda+Crafts+Hyderabad','Fixed government prices. Certified authentic crafts.','Mehdipatnam (then auto)',0,1),

-- ── BANJARA HILLS ─────────────────────────────────────────────
('Durgam Cheruvu (Secret Lake)','Lakes & Waterfront',4.5,3,1.5,'400-year-old natural lake hidden behind Hitech City towers, set within dramatic granite boulders. The 3.5 km lakeside path, rock formations and early-morning mist make it one of Hyderabad''s most photogenic destinations.','Ancient lake surrounded by Hitech City towers,Dramatic granite boulder formations,3.5 km lakeside walking path,Sunrise mist over water',0,0,'Sunrise 6–8 AM for mist; late evening excellent','Daily: 5:30 AM – 9:00 PM.','Durgam Cheruvu Road, Near Hitech City, Hyderabad 500081',17.4378,78.3836,'https://maps.google.com/?q=Durgam+Cheruvu+Hyderabad','One of Hyderabad''s best photo spots. Path lit at night.','Hitech City Metro (then 10 min walk)',0,1),

('Durgam Cheruvu Cable Bridge','Nature & Parks',4.6,3,1.0,'Modern cable-stayed pedestrian bridge over Durgam Cheruvu lake. Beautifully lit at night with stunning lake and city views.','Cable bridge,Lake views,Night lights,Photography',0,0,'Sunset or after dark','6:00 AM – 10:00 PM','Durgam Cheruvu Rd, Hitech City, Hyderabad',17.4350,78.3950,'https://maps.google.com/?q=Durgam+Cheruvu+Cable+Bridge','Best at sunset or after dark when lights come on.','Durgam Cheruvu',1,1),

('Jewel of Nizam Restaurant','Food & Dining',4.5,3,1.5,'Fine-dining restaurant dedicated exclusively to authentic Nizam cuisine from the royal Asaf Jahi palace kitchens. Menu: Shahi Tukda, Murgh Musallam, Pathar ka Gosht and palace-recipe Dum Biryani.','Authentic Nizam royal kitchen recipes,Murgh Musallam and Pathar ka Gosht,Palace-recipe Dum Biryani',0,0,'Dinner 7:30–10:30 PM; reservations recommended','Daily: 12:30 PM – 3:00 PM and 7:30 PM – 11:00 PM.','Road No. 3, Banjara Hills, Hyderabad 500034',17.4284,78.4406,'https://maps.google.com/?q=Jewel+of+Nizam+Banjara+Hills','Reserve ahead. Smart casual required. Per head ₹1,000–1,500.','Jubilee Hills Check Post Metro',0,0),

('Lucky Restaurant (Banjara Hills)','Food & Dining',4.4,3,1.0,'Banjara Hills institution since 1980s. Known for mutton biryani, chicken curry, kebab platter and the prawn biryani — a regional specialty.','Prawn biryani — Hyderabad specialty,Mutton biryani and chicken curry,Kebab platter with 6 varieties',0,0,'Lunch 1–3 PM or dinner 8–10 PM','Daily: 12:00 PM – 3:00 PM and 7:00 PM – 11:30 PM.','Road No. 1, Banjara Hills, Hyderabad 500034',17.4350,78.4380,'https://maps.google.com/?q=Lucky+Restaurant+Banjara+Hills+Hyderabad','Reservations recommended for dinner. Order the prawn biryani.','Jubilee Hills Check Post Metro',0,0),

('GVK One Mall','Shopping',4.3,3,2.5,'Premier luxury shopping mall with international brands including Louis Vuitton, Burberry, Tommy Hilfiger. Fine-dining restaurants and multiplex cinema.','International luxury brands,Fine dining,Multiplex cinema,Premium food court',0,0,'Afternoon 2–8 PM','Daily: 11:00 AM – 10:00 PM.','Road No. 1, Banjara Hills, Hyderabad 500034',17.4249,78.4382,'https://maps.google.com/?q=GVK+One+Mall+Hyderabad','Best for luxury shopping. Valet parking available.','Jubilee Hills Check Post Metro',0,0),

('Banjara Hills Road No. 12 Food Street','Food & Dining',4.5,3,2.0,'Hyderabad''s most celebrated restaurant lane — 2 km stretch with 50+ restaurants from rooftop Mughlai dining to Korean BBQ, Lebanese mezze and artisan gelato.','50+ restaurants in 2 km,Every cuisine from Mughlai to Korean,Rooftop dining with city views,Electric evening atmosphere',0,0,'Evening 7–11 PM for the full experience','12:00 PM – 1:00 AM.','Road No. 12, Banjara Hills, Hyderabad 500034',17.4200,78.4400,'https://maps.google.com/?q=Banjara+Hills+Road+12+Hyderabad','Reservations needed on weekends. Wide price range.','Jubilee Hills Check Post Metro',1,0),

('PVR ICON (Banjara Hills)','Entertainment',4.4,3,3.0,'Hyderabad''s premier luxury cinema with 4DX (seats move, blow air and spray water), Dolby Atmos sound and full recliner seats.','4DX cinema,Dolby Atmos sound,Full recliner seats,Telugu blockbusters with passionate audience',400,400,'Evening shows 6:30 PM or 9:30 PM','Shows daily: 10 AM, 1 PM, 4 PM, 7 PM, 10 PM.','Road No. 2, Banjara Hills, Hyderabad 500034',17.4262,78.4389,'https://maps.google.com/?q=PVR+ICON+Banjara+Hills+Hyderabad','Book online 2–3 days ahead for Telugu blockbusters.','Jubilee Hills Check Post Metro',0,0),

('Eat Street Necklace Road','Food & Dining',4.4,3,2.0,'Popular food street along Necklace Road with multiple stalls and restaurants offering lake views and cool evening breeze.','Street food,Lake views,Evening hangout,Variety of cuisines',0,0,'Evening 6–10 PM','12:00 PM – 11:00 PM.','Necklace Road, Hyderabad',17.4239,78.4700,'https://maps.google.com/?q=Eat+Street+Necklace+Road+Hyderabad','Best in the evening.','Assembly',0,1),

('Necklace Road Cycling Track','Nature & Parks',4.3,3,1.5,'Dedicated cycling track along Necklace Road beside Hussain Sagar — one of the most scenic urban cycling routes in South India. Cycles for hire at multiple points.','Scenic lakeside cycling,Cycle hire available,Sunrise and golden hour views,6 km lake circuit',0,0,'Early morning 6–8 AM or evening 5–7 PM','Open all day. Cycle hire: 6 AM – 9 PM.','Necklace Road, Hussain Sagar, Hyderabad',17.4172,78.4668,'https://maps.google.com/?q=Necklace+Road+Hyderabad','Cycle hire ₹50–100/hour. Helmet included.','Lakdikapul Metro',0,1),

-- ── JUBILEE HILLS ─────────────────────────────────────────────
('KBR National Park','Nature & Parks',4.6,4,2.5,'Kasu Brahmananda Reddy National Park — 390 acres in the heart of Jubilee Hills. Home to 600+ plant species, 140 bird species, jackals, porcupines, monitor lizards and spotted deer. The 4 km trail is the finest morning walk in Hyderabad.','390 acres of forest inside the city,140 bird species — best birding,4 km circular walking trail,No vehicles — foot entry only',35,350,'Weekday early morning 5:30–8 AM for birds','Daily (except Mon): 5:30 AM – 8:00 AM and 4:00 PM – 6:00 PM.','KBR National Park Road, Jubilee Hills, Hyderabad 500033',17.4198,78.4367,'https://maps.google.com/?q=KBR+National+Park+Hyderabad','Carry binoculars. Strict entry closing at 8 AM.','Jubilee Hills Check Post Metro',0,0),

('KBR Park Jogging Track','Nature & Parks',4.5,4,1.5,'The 4 km jogging track inside KBR National Park — finest morning run in Hyderabad surrounded by 390 acres of urban forest.','4 km forest jogging track,Bird watching,Urban wildlife,No vehicles',35,350,'Early morning 5:30–8 AM','5:30 AM – 8:00 AM, 4:00 PM – 6:00 PM.','KBR National Park, Jubilee Hills',17.4198,78.4367,'https://maps.google.com/?q=KBR+National+Park+Hyderabad','Strict closing at 8 AM. Carry water and binoculars.','Jubilee Hills Check Post',0,0),

('Lotus Pond Park','Nature & Parks',4.2,4,1.0,'Pretty urban park with a lotus pond, fountains and walking paths. Beautiful lotus blooms in monsoon season.','Lotus pond,Fountains,Evening walks,Urban park',0,0,'Evening or monsoon for lotus blooms','6:00 AM – 9:00 PM.','Jubilee Hills Rd No 36, Hyderabad',17.4050,78.4200,'https://maps.google.com/?q=Lotus+Pond+Hyderabad','Beautiful lotus blooms in monsoon.','Jubilee Hills Check Post',0,1),

('Film Nagar (Tollywood Hub)','Entertainment',4.2,4,1.5,'Heart of the Telugu film industry (Tollywood). Home to major film studios, production houses and residences of top Telugu actors and directors. Film-themed cafés and fan art walls.','Heart of Tollywood industry,Major film studios,Film-themed cafés and fan art',0,0,'Morning or evening drive through','Open all day (public areas).','Film Nagar, Jubilee Hills, Hyderabad 500096',17.4050,78.4050,'https://maps.google.com/?q=Film+Nagar+Hyderabad','Several cafés and studios visible from the road.','Jubilee Hills Check Post Metro',0,1),

('Jubilee Hills Check Post Market','Shopping',4.2,4,1.5,'Premium shopping and dining destination with boutique clothing stores, jewellery shops, organic food markets and upscale cafés.','Boutique clothing and jewellery,Organic food market,Upscale cafés',0,0,'Morning 10 AM – 1 PM or evening 5–8 PM','10:00 AM – 9:00 PM.','Jubilee Hills Check Post, Hyderabad 500033',17.4248,78.4072,'https://maps.google.com/?q=Jubilee+Hills+Check+Post+Hyderabad','Good for boutique shopping.','Jubilee Hills Check Post Metro',0,0),

-- ── HITECH CITY & MADHAPUR ────────────────────────────────────
('Shilparamam Crafts Village','Entertainment',4.4,5,2.0,'8-acre open-air crafts village with 300+ artisan stalls from all states of India. Regular cultural performances and puppet shows. Particularly lively during the annual December festival.','300+ artisan stalls,Artisans from all states,Puppet shows and cultural performances,Annual December Crafts Festival',35,100,'Afternoon 3–7 PM when performances scheduled','Daily: 10:30 AM – 8:00 PM.','Hi-tech City Road, Madhapur, Hyderabad 500081',17.4522,78.3845,'https://maps.google.com/?q=Shilparamam+Hyderabad','The December festival is extraordinary.','Hitech City Metro',0,0),

('Grill 9 (Hitech City)','Food & Dining',4.3,5,1.5,'Contemporary food scene in the IT corridor. Mutton seekh kababs, clay pot biryani and rooftop seating with Hitech City views. Late-night service till 1 AM.','Rooftop seating with Hitech City views,Clay pot biryani,Mutton seekh kababs on live grill,Late-night service till 1 AM',0,0,'Dinner 7:30–11 PM; rooftop best after 8 PM','Daily: 12:30 PM – 1:00 AM.','Cyber Towers Road, Hitech City, Hyderabad 500081',17.4435,78.3738,'https://maps.google.com/?q=Hitech+City+Restaurant+Hyderabad','Reservations needed Fri/Sat evenings.','Hitech City Metro',0,0),

('Cyber Towers Hyderabad','Heritage',3.8,5,0.5,'Iconic landmark twin towers of the Hyderabad IT corridor since 1998. Synonymous with the rise of Hyderabad as a global technology hub.','IT landmark,Twin towers,Tech hub history',0,0,'Any time','Exterior open all day.','Hitec City, Hyderabad',17.4435,78.3772,'https://maps.google.com/?q=Cyber+Towers+Hyderabad','Good photo spot. Nearby food courts.','Hitec City',0,1),

('HITEX Exhibition Centre','Entertainment',4.2,5,3.0,'Hyderabad International Trade Expositions Centre hosts major trade shows, tech expos, auto shows and the annual Numaish fair (January–February).','International trade exhibitions,Tech expos and auto shows,Numaish annual fair',0,0,'During events only','During events.','HITEX Exhibition Centre, Hitech City, Hyderabad 500084',17.4572,78.3736,'https://maps.google.com/?q=HITEX+Exhibition+Centre+Hyderabad','Check HITEX website for events. Numaish is very popular.','Hitech City Metro',0,0),

('Hyderabad Central Mall (Punjagutta)','Shopping',4.1,5,2.0,'Large multi-level mall in Punjagutta with 200+ stores, a multiplex, food court and entertainment zone. Popular with IT professionals.','200+ stores,Multiplex cinema,Large food court,Popular with IT crowd',0,0,'Afternoon 2–8 PM','Daily: 10:30 AM – 10:00 PM.','Punjagutta, Hyderabad 500082',17.4315,78.4490,'https://maps.google.com/?q=Hyderabad+Central+Punjagutta','Best on weekdays for fewer crowds.','Ameerpet Metro',0,0),

('Madhapur Lake','Lakes & Waterfront',4.0,5,1.0,'Small well-maintained lake in Madhapur surrounded by IT towers. Popular for morning walks and bird watching. Unique photo opportunity — ancient lake amid glass skyscrapers.','Lake amid IT towers,Morning walks,Bird watching,Photo opportunity',0,0,'Early morning 6–8 AM','Open all day.','Madhapur, Hitech City, Hyderabad',17.4450,78.3800,'https://maps.google.com/?q=Madhapur+Lake+Hyderabad','Early morning offers the best birding.','Hitech City Metro',0,1),

-- ── SECUNDERABAD ──────────────────────────────────────────────
('Paradise Restaurant (Original)','Food & Dining',4.8,6,1.0,'Established 1953. Made Hyderabadi Dum Biryani famous across India. The kachchi gosht biryani follows the original recipe unchanged in 70 years. The Secunderabad original is the most authentic of 30+ outlets.','Hyderabadi Dum Biryani since 1953,Original recipe unchanged for 70 years,Mirchi ka Salan — must order alongside',0,0,'Lunch 12–3 PM for freshest biryani','Daily: 11:30 AM – 11:30 PM.','Paradise Circle, M.G. Road, Secunderabad 500003',17.4360,78.4993,'https://maps.google.com/?q=Paradise+Restaurant+Secunderabad','Order kachchi gosht biryani + Mirchi ka Salan. 20–30 min wait is normal.','Parade Grounds Metro',1,1),

('Paradise Food Court Secunderabad','Food & Dining',4.6,6,1.0,'The original Paradise Restaurant food court in Secunderabad. Offers not just biryani but haleem, kebabs, Irani chai and multiple Hyderabadi specialties.','Home of Paradise Biryani empire,Multiple Hyderabadi specialties,Haleem and kebab section',0,0,'Lunch 12–3 PM or dinner 7–10 PM','Daily: 11:30 AM – 11:30 PM.','Paradise Circle, MG Road, Secunderabad 500003',17.4360,78.4993,'https://maps.google.com/?q=Paradise+Restaurant+Secunderabad','Original branch. Recipe unchanged since 1953.','Parade Grounds Metro',1,1),

('Secunderabad Clock Tower','Heritage',4.2,6,0.5,'Colonial-era clock tower built during British Raj in Secunderabad cantonment. A beloved local landmark and meeting point.','British Raj heritage,Clock tower,Colonial architecture',0,0,'Any time','Open all day (exterior).','Clock Tower Road, Secunderabad',17.4344,78.5003,'https://maps.google.com/?q=Secunderabad+Clock+Tower','Admire the Victorian architecture.','Secunderabad',0,1),

('Secunderabad Railway Station','Heritage',4.3,6,0.5,'One of the oldest railway stations in South India, built 1878. Beautiful Victorian architecture still intact.','1878 Victorian architecture,Historic railway,British Raj heritage',0,0,'Any time','Open 24 hours.','Secunderabad Railway Station',17.4344,78.5003,'https://maps.google.com/?q=Secunderabad+Railway+Station','Admire the Victorian facade from entrance.','Secunderabad',0,1),

('St Marys Church Secunderabad','Religious',4.4,6,0.5,'Beautiful 19th-century colonial church. One of the oldest in the twin cities with stunning stained glass windows.','Colonial architecture,Stained glass windows,Peaceful gardens',0,0,'Morning or Sunday mass','6:00 AM – 8:00 PM.','MG Road, Secunderabad',17.4400,78.5000,'https://maps.google.com/?q=St+Marys+Church+Secunderabad','Sunday mass is particularly beautiful.','Secunderabad',0,1),

('Secunderabad Cantonment Board Market','Shopping',4.0,6,1.5,'Market area around Secunderabad Cantonment Board with army surplus goods, imported items, electronics, fresh produce and traditional snacks.','Army surplus and imported goods,Fresh produce market,Traditional snack shops,Cantonment atmosphere',0,0,'Morning 9 AM – 1 PM','9:00 AM – 8:00 PM.','MG Road, Secunderabad 500003',17.4350,78.4950,'https://maps.google.com/?q=Secunderabad+Market+Hyderabad','Interesting mix of army-area goods. Cash preferred.','Secunderabad Metro',0,1),

('Trimulgherry Church','Religious',4.3,6,0.5,'Colonial-era garrison church built 1850s for British military personnel. White-painted Gothic structure with arched windows and bell tower.','British garrison church 1850s,Gothic architecture,Bell tower,Peaceful colonial setting',0,0,'Morning or Sunday mass','6:00 AM – 7:00 PM.','Trimulgherry, Secunderabad, Hyderabad',17.4750,78.5300,'https://maps.google.com/?q=Trimulgherry+Church+Hyderabad','Sunday morning mass is atmospheric.','None nearby',0,1),

-- ── ABIDS & NAMPALLY ──────────────────────────────────────────
('AP State Archaeological Museum','Museum',4.1,7,2.0,'Established 1930. The Amaravati gallery houses original 2nd-century BC Buddhist marble sculptures from the great Amaravati stupa — finest Buddhist art in Asia. Set within the beautiful Public Gardens.','2nd-century Amaravati Buddhist sculptures,Kakatiya dynasty sculpture gallery,Nizam-era manuscripts,Set inside Public Gardens',20,200,'Morning visits; quiet on weekdays','Sat–Thu: 10:30 AM – 5:00 PM. Closed Fridays.','Public Gardens Road, Nampally, Hyderabad 500004',17.3932,78.4696,'https://maps.google.com/?q=AP+State+Museum+Hyderabad','Combine with stroll in Public Gardens.','Nampally Metro',0,0),

('Cafe Bahar','Food & Dining',4.5,7,1.0,'50-year-old institution on Basheerbagh road. Mutton biryani, charcoal-grilled seekh and boti kababs, double ka meetha at honest prices.','50-year-old institution,Mutton biryani at honest prices,Charcoal-grilled seekh and boti kababs,Double ka meetha',0,0,'Lunch 12–3 PM when freshest','Daily: 7:30 AM – 11:30 PM.','Basheer Bagh Road, Himayatnagar, Hyderabad 500029',17.4006,78.4811,'https://maps.google.com/?q=Cafe+Bahar+Hyderabad','Order mutton biryani + seekh kabab + Irani chai. Cash only.','Assembly Metro',0,1),

('Bawarchi Restaurant','Food & Dining',4.6,7,1.0,'Hyderabad institution since 1990s. Legendary for Rayalaseema-style biryani — drier, more aromatic and heavily spiced. Largest portions in the city at modest prices.','Rayalaseema-style biryani — unique variant,Legendary portions at modest prices,Chicken 65 — famous spicy chicken',0,0,'Lunch 12–3 PM or dinner 7–10 PM','Daily: 11:00 AM – 11:00 PM.','RTC X Roads, Himayatnagar, Hyderabad 500029',17.4063,78.4910,'https://maps.google.com/?q=Bawarchi+Restaurant+Hyderabad','Order Rayalaseema Biryani — what they are known for.','Narayanguda Metro',0,1),

('Pesarattu Breakfast (Various)','Food & Dining',4.5,7,0.5,'Distinctly Andhra/Telangana breakfast: pesarattu (green moong dal crepes) with ginger chutney and upma stuffing. Fast, nutritious, inexpensive and deeply local.','Green moong dal crepes,Ginger chutney and upma stuffing,₹30–60 per plate,Deeply local experience',0,0,'Early morning 7–10 AM — strictly a breakfast food','Most tiffin centres: 7:00 AM – 11:00 AM.','Kamat Hotel, Nampally, Hyderabad',17.3930,78.4640,'https://maps.google.com/?q=Kamat+Hotel+Nampally+Hyderabad','Ask for upma pesarattu. ₹30–60 per plate.','Nampally Metro',0,1),

('Begum Bazaar','Shopping',4.2,7,1.5,'Largest wholesale market in Hyderabad. South India''s largest dry fruit wholesale market. Also spices, hardware, textiles, cosmetics at prices significantly lower than retail.','South India''s largest dry fruit wholesale market,Hyderabadi spice merchants,Nizam-era market character',0,0,'Morning 10 AM – 1 PM','Daily: 9:00 AM – 9:00 PM.','Begum Bazaar Road, Hyderabad 500012',17.3806,78.4730,'https://maps.google.com/?q=Begum+Bazaar+Hyderabad','Great for dry fruits and Hyderabadi masala mixes. Carry cash.','Nampally Metro',0,1),

('Koti Book Bazaar','Shopping',4.1,7,1.5,'One of the largest secondhand and academic book markets in South India. College textbooks, competitive exam material, Telugu and Urdu literature at prices well below retail.','Largest secondhand book market in South India,Rare Urdu and Telugu literature,Competitive exam books at steep discounts',0,0,'Mornings 10 AM – 1 PM for best selection','Daily: 9:00 AM – 8:00 PM.','Sultan Bazaar Road, Koti, Hyderabad 500095',17.3830,78.4840,'https://maps.google.com/?q=Koti+Book+Bazaar+Hyderabad','Bargain on antique books. Combine with nearby Irani chai stop.','MGBS (then auto)',0,1),

('Public Gardens Nampally','Nature & Parks',4.2,7,1.5,'Historic public garden established 1863. Houses the State Museum, Jubilee Hall and beautiful lawns. Hyderabad''s oldest public park.','Heritage garden 1863,State Museum,Jubilee Hall,Morning walks',0,0,'Morning 6–10 AM','6:00 AM – 6:00 PM.','Nampally, Hyderabad',17.3889,78.4667,'https://maps.google.com/?q=Public+Gardens+Hyderabad','Visit the museum inside. Best in the morning.','Nampally',0,1),

('Hyderabad Railway Station Heritage','Heritage',4.4,7,0.5,'The Hyderabad Deccan (Nampally) Railway Station built in 1914 — magnificent Indo-Saracenic architecture with Mughal arches, domes and intricate stonework.','Indo-Saracenic architecture 1914,Mughal arches and domes,South India''s most beautiful stations',0,0,'Any time','Open 24 hours.','Nampally, Hyderabad 500001',17.3839,78.4683,'https://maps.google.com/?q=Hyderabad+Deccan+Station','View the facade from entrance plaza.','Nampally Metro',1,1),

('Mozamjahi Market','Shopping',4.3,7,1.5,'Built 1935 by the 7th Nizam. Beautiful circular market — one of Hyderabad''s finest Nizam-era buildings. Fresh produce, dry fruits, meat, flowers and traditional Hyderabadi ingredients.','Nizam-era circular market 1935,Fresh produce and dry fruits,Traditional Hyderabadi ingredients,Indo-Saracenic architecture',0,0,'Morning 7–11 AM when freshest','6:00 AM – 9:00 PM.','Mozamjahi Market Road, Nampally, Hyderabad 500001',17.3836,78.4712,'https://maps.google.com/?q=Mozamjahi+Market+Hyderabad','Go in the morning for freshest produce. Building itself is worth seeing.','Nampally Metro',0,1),

('Abids Book Street','Shopping',4.2,7,1.5,'Hyderabad''s traditional commercial centre with a dedicated lane of bookshops. Academic, competitive exam books to rare regional language titles and antiquarian books.','Multiple bookshops in one street,Rare regional language titles,Academic and competitive books,Stationery and art supplies',0,0,'Morning 10 AM – 1 PM','9:30 AM – 8:00 PM.','Abids, Hyderabad 500001',17.3841,78.4744,'https://maps.google.com/?q=Abids+Book+Street+Hyderabad','Best for Telugu and Urdu literature.','Nampally Metro',0,1),

('Deccan Festival Ground','Entertainment',4.6,7,3.0,'Annual cultural festival at Public Gardens celebrating Hyderabadi culture — music, dance, Telangana crafts, food and performances. Held every February. Free entry.','Annual February festival,Cultural performances,Telangana crafts,Free entry',0,0,'February annually','February (check dates).','Public Gardens, Nampally, Hyderabad',17.3889,78.4667,'https://maps.google.com/?q=Deccan+Festival+Hyderabad','Free entry. Excellent food stalls and cultural shows.','Nampally',1,1),

-- ── TANK BUND & HUSSAIN SAGAR ─────────────────────────────────
('Hussain Sagar Lake & Tank Bund','Lakes & Waterfront',4.5,8,2.0,'Built in 1562, Hussain Sagar is the heart-shaped lake defining the twin-city geography. The 3 km Tank Bund promenade is lined with 33 bronze statues of eminent Telugu personalities.','1562 — one of India''s oldest man-made lakes,3 km Tank Bund promenade,33 bronze statues of Telugu luminaries,Boating to Buddha Statue',0,0,'Evening walk 5–8 PM; sunset light is superb','Tank Bund: Open 24 hours. NTR Gardens/Lumbini Park: 9 AM – 9 PM.','Tank Bund Road, Hyderabad',17.4239,78.4738,'https://maps.google.com/?q=Hussain+Sagar+Tank+Bund+Hyderabad','Park at Secunderabad end and walk east to west.','Secunderabad Metro',1,1),

('Hussain Sagar Buddha Statue','Religious',4.4,8,2.0,'17.5-metre, 320-tonne monolithic Buddha statue carved from a single granite rock (1985–1992). Installed on Gibson Island after its first installation attempt sank it in 1990. Illuminated at night.','320-tonne single-piece granite statue,17.5 metres tall,Sank during 1990 installation,Reached by motorboat from Lumbini Park',60,60,'Evening when illuminated; avoid monsoon','Boat service: 8:00 AM – 8:30 PM (last boat).','Gibson Island, Hussain Sagar Lake, Hyderabad',17.4239,78.4738,'https://maps.google.com/?q=Buddha+Statue+Hussain+Sagar','Buy boat tickets at Lumbini Park or NTR Gardens. ~90 min total.','Secunderabad (then auto)',0,0),

('Necklace Road','Lakes & Waterfront',4.4,8,1.5,'6 km road hugging the southern shore of Hussain Sagar. People''s Plaza hosts an open-air amphitheatre. A jogging track runs the full length with 20+ food stalls.','6 km lakeside promenade,People''s Plaza amphitheatre,Jogging track and cycling path,20+ food stalls',0,0,'Evening 5–9 PM for full atmosphere','Open 24 hours. Food stalls: 5 PM – 11 PM.','Necklace Road, Hyderabad 500004',17.4172,78.4668,'https://maps.google.com/?q=Necklace+Road+Hyderabad','Walk or hire a cycle. Illuminated lake at night is worth it.','Lakdikapul Metro',1,1),

('Lumbini Park','Entertainment',4.3,8,1.5,'Well-maintained park on western shore of Hussain Sagar. Boating to Buddha Statue, musical fountain among India''s largest, and 3D laser show on a water screen nightly.','Musical fountain — among India''s largest,3D laser show on water screen,Boat service to Buddha Statue,Beautifully lit at night',20,20,'Evening from 6 PM for fountain and laser show','Daily: 9:00 AM – 9:00 PM. Laser show: 7:00 PM and 8:00 PM.','Lumbini Park, Tank Bund Road, Hyderabad 500004',17.4213,78.4698,'https://maps.google.com/?q=Lumbini+Park+Hyderabad','Arrive 6:30 PM for fountain, boat ride and laser show. Budget 2 hours.','Lakdikapul Metro',0,0),

('NTR Gardens','Entertainment',4.3,8,1.5,'Beautiful lakeside garden on Tank Bund with toy train, boating, musical fountain show and children''s play area.','Toy train,Boating,Musical fountain,Children play area',20,20,'Evening 5–8 PM','8:30 AM – 8:30 PM.','Tank Bund, Hyderabad',17.4300,78.4720,'https://maps.google.com/?q=NTR+Gardens+Hyderabad','Toy train popular with kids. Musical fountain at 6/7/8 PM.','Assembly',0,0),

('Sanjeevaiah Park','Nature & Parks',4.1,8,1.0,'Large manicured park along Necklace Road with lawns, flower beds and walking paths alongside Hussain Sagar lake.','Manicured lawns,Flower gardens,Lake views,Evening walks',10,10,'Morning or evening','6:00 AM – 8:00 PM.','Necklace Road, Hyderabad',17.4200,78.4650,'https://maps.google.com/?q=Sanjeevaiah+Park+Hyderabad','Combine with Necklace Road evening walk.','Lakdikapul',0,0),

('Birla Mandir','Religious',4.7,8,1.5,'Built from 2,000 tonnes of white Rajasthani marble atop 280-foot Naubath Pahad hill, 1976. Dedicated to Lord Venkateswara. Blends South Indian, Rajasthani and Utkala styles. Stunning sunset views of Hussain Sagar.','2,000 tonnes of white Rajasthani marble,Blend of 3 architectural styles,Panoramic Hussain Sagar lake views,Spectacular sunset point',0,0,'Evenings 4–8 PM for sunset views','Daily: 7:00 AM – 12:00 PM and 3:00 PM – 9:00 PM.','Naubath Pahad Hill, Khairatabad, Hyderabad 500004',17.4062,78.4691,'https://maps.google.com/?q=Birla+Mandir+Hyderabad','No cameras or mobiles inside. Modest dress mandatory.','Lakdikapul Metro',1,1),

('Birla Science Museum & Planetarium','Museum',4.4,8,2.5,'Founded 1985 beside Hussain Sagar. Interactive science galleries (dinosaur fossils, space exploration) and Birla Planetarium with sky shows in Telugu, Hindi and English.','Dinosaur gallery with real fossils,Chandrayaan and ISRO models,Planetarium shows in 3 languages,Adjacent to Birla Mandir',80,200,'Late morning; confirm Planetarium show times on arrival','Daily: 10:30 AM – 8:15 PM. Planetarium: 11:30 AM, 1 PM, 3 PM, 4:30 PM, 6 PM.','Naubath Pahad, Khairatabad, Hyderabad 500004',17.4081,78.4672,'https://maps.google.com/?q=Birla+Science+Museum+Hyderabad','Planetarium tickets sell out on weekends. Do both museums same visit.','Lakdikapul Metro',0,0),

('Snow World','Entertainment',4.2,8,2.0,'South India''s largest indoor snow park. Maintains -5°C throughout its 10,000 sq ft arena. Skiing, snowball fights, igloo experience and tobogganing. Jackets, gloves and boots provided.','Temperature maintained at -5°C,Skiing and tobogganing,Snowball fight arena,Igloo experience',400,400,'Weekday mornings for fewest visitors','Daily: 11:00 AM – 9:00 PM.','Lower Tank Bund Road, Hyderabad 500080',17.4299,78.4688,'https://maps.google.com/?q=Snow+World+Hyderabad','Thermal wear provided. Keep children close — ice is slippery.','Secunderabad Metro',0,0),

('Jalavihar Water Park','Entertainment',4.1,8,4.0,'Government-operated water park beside Hussain Sagar. Wave pool, multiple slides, children''s zone and 1,000-metre serpentine ride. Significantly cheaper than private parks.','Affordable government water park,Wave pool and serpentine 1 km ride,Alongside Hussain Sagar,Children''s dedicated zone',220,220,'Weekday mornings for shortest crowds','Daily: 11:00 AM – 8:00 PM.','Lumbini Park Road, Tank Bund, Hyderabad 500004',17.4209,78.4659,'https://maps.google.com/?q=Jalavihar+Water+Park+Hyderabad','Much cheaper than Wonderla. Carry a change of clothes.','Lakdikapul Metro',0,0),

-- ── GACHIBOWLI & NANAKRAMGUDA ─────────────────────────────────
('Gachibowli Indoor Stadium','Entertainment',4.2,9,2.0,'World-class sports complex hosting badminton, table tennis, boxing and indoor sports. Has hosted national and international tournaments.','World-class indoor sports,Badminton,Table tennis,International tournaments',0,0,'During events','During events.','Gachibowli Sports Complex, Hyderabad',17.4401,78.3489,'https://maps.google.com/?q=Gachibowli+Indoor+Stadium','Check event schedules online.','Raidurg',0,0),

('Kokapet Lake','Lakes & Waterfront',4.0,9,1.0,'Serene lake in Kokapet near the Financial District. Popular for morning walks and bird watching. Migratory birds in winter.','Morning walks,Bird watching,Peaceful lake,Financial district',0,0,'Early morning 6–8 AM','Open all day.','Kokapet, Hyderabad',17.4200,78.3400,'https://maps.google.com/?q=Kokapet+Lake+Hyderabad','Good for early morning walks.','Raidurg',0,1),

('Financial District Skyline Walk','Nature & Parks',4.1,9,1.0,'Pedestrian promenade in the Nanakramguda Financial District flanked by glass towers of major banks and IT companies. Evening walk offers a glimpse of modern Hyderabad.','Modern glass tower architecture,Corporate financial district,Evening promenade,Modern Hyderabad experience',0,0,'Evening 6–8 PM','Open all day.','Nanakramguda Financial District, Hyderabad',17.4100,78.3400,'https://maps.google.com/?q=Nanakramguda+Financial+District+Hyderabad','Best in the evening when office buildings are lit.','Raidurg Metro',0,1),

('Gachibowli Stadium','Entertainment',4.2,9,2.0,'Multi-purpose sports complex hosting athletics, football, kabaddi. Used for the 2003 Afro-Asian Games. Regularly hosts state and national-level sporting events.','Multi-sport complex,Athletics and football events,2003 Afro-Asian Games venue',0,0,'During events','During events.','Gachibowli, Hyderabad 500032',17.4350,78.3500,'https://maps.google.com/?q=Gachibowli+Stadium+Hyderabad','Check event schedules. Complex also has swimming pool and gym.','Raidurg Metro',0,0),

-- ── LB NAGAR & UPPAL ──────────────────────────────────────────
('Nehru Zoological Park','Nature & Parks',4.5,10,4.0,'One of India''s largest zoos at 380 acres, established 1959. 1,500+ animals across 138 species. Tiger and Lion Safari (open-top vehicle), Jurassic Park section and rare nocturnal animal house.','1,500+ animals across 138 species,Africa elephant breeding pair — only in South India,Tiger and Lion Safari,Jurassic Park — life-size dinosaur replicas',80,400,'Weekday mornings 9 AM when animals most active','Tue–Sun: 8:30 AM – 5:00 PM. Closed Mondays.','Mir Alam Tank Road, Hyderabad 500064',17.3503,78.4536,'https://maps.google.com/?q=Nehru+Zoo+Hyderabad','Arrive at 9 AM. Safari from 10 AM. Electric vehicle ₹30. Plan 4 hours.','Mehdipatnam Metro (then auto)',1,0),

('Pochampally Ikat Village','Shopping',4.5,10,3.0,'UNESCO-listed Ikat silk weaving village 40 km from Hyderabad. Famous for geometric Pochampally sarees with the globally recognised double Ikat weave.','UNESCO Ikat weaving,Handloom silk sarees,Artisan workshops,GI certified craft',0,0,'Weekday mornings','9:00 AM – 6:00 PM.','Pochampally, Nalgonda District',17.3717,78.6025,'https://maps.google.com/?q=Pochampally+Village','Buy directly from weavers.','LB Nagar (then cab 25 km)',1,1),

('Uppal Cricket Stadium','Entertainment',4.4,10,2.0,'Rajiv Gandhi International Cricket Stadium — one of India''s premier cricket venues hosting Test matches, ODIs and IPL games.','International Test cricket,IPL venue,World-class stadium,Easy metro access',0,0,'During matches','During events only.','Uppal, Hyderabad',17.4044,78.5589,'https://maps.google.com/?q=Rajiv+Gandhi+International+Stadium+Uppal','Check match schedule online. Metro direct to Uppal.','Uppal',0,0),

('Nagarjunasagar Dam','Nature & Parks',4.6,10,8.0,'One of the world''s largest masonry dams, 150 km from Hyderabad. Nagarjuna Sagar lake with Buddhist ruins island museum and scenic reservoir.','Massive masonry dam,Buddhist ruins island,Nagarjunakonda museum,Scenic lake',0,0,'October to March','8:00 AM – 5:00 PM.','Nagarjunasagar, Nalgonda District',16.5749,79.3129,'https://maps.google.com/?q=Nagarjunasagar+Dam','Full day trip. Boat to Nagarjunakonda island for Buddhist ruins.','None nearby (cab from city)',1,1),

('Mir Alam Tank','Lakes & Waterfront',4.1,10,1.5,'Historic reservoir built 1806 by Mir Alam, Prime Minister of Hyderabad. Adjacent to Nehru Zoo, scenic bund walk with views of the water.','Historic 1806 reservoir,Adjacent to Nehru Zoo,Scenic bund walks,Nizam-era heritage',0,0,'Morning or evening walk','Open all day.','Mir Alam Tank Road, Hyderabad 500064',17.3500,78.4550,'https://maps.google.com/?q=Mir+Alam+Tank+Hyderabad','Combine with Nehru Zoo visit.','Mehdipatnam Metro (then auto)',0,1),

('Chintamani Market LB Nagar','Shopping',4.0,10,1.5,'Main commercial market of LB Nagar. Wholesale and retail shops for textiles, electronics and fresh produce. Thursday market is particularly busy.','Eastern Hyderabad commercial hub,Wholesale textiles and electronics,Thursday weekly market',0,0,'Morning 10 AM – 1 PM or evening 5–8 PM','9:00 AM – 9:00 PM.','LB Nagar, Hyderabad 500074',17.3479,78.5520,'https://maps.google.com/?q=LB+Nagar+Market+Hyderabad','Thursday market is the best day. Carry cash.','LB Nagar Metro',0,1),

-- ── SHAMSHABAD ────────────────────────────────────────────────
('Rajiv Gandhi International Airport','Heritage',4.5,11,1.0,'One of India''s busiest modern airports, opened 2008. Architectural landmark with Kakatiya-inspired motifs and art installations celebrating Telangana heritage.','Kakatiya-inspired architecture,Art installations on Telangana culture,Award-winning airport design',0,0,'Any time','Open 24 hours.','Shamshabad, Hyderabad 500108',17.2403,78.4294,'https://maps.google.com/?q=Hyderabad+Airport','Viewing gallery and GMR Aero Mall food court worth a visit.','Airport Metro',0,1),

('Shamshabad Weekly Market','Shopping',4.0,11,1.5,'Traditional weekly market serving surrounding villages. Fresh produce, livestock, handmade goods, Telangana textiles and local snacks at very affordable prices.','Traditional village market,Handmade Telangana crafts,Very affordable prices,Authentic local experience',0,0,'Sunday mornings 6–11 AM','Sundays: 6:00 AM – 1:00 PM.','Shamshabad Town, Hyderabad',17.2500,78.4000,'https://maps.google.com/?q=Shamshabad+Market+Hyderabad','Go early for best selection. Sunday only. Cash.','Airport Metro',0,1),

('Kasu Brahmananda Reddy Wildlife Sanctuary','Nature & Parks',4.1,11,2.0,'Protected forest reserve near the Outer Ring Road. Good trail network, diverse flora and bird watching. Quieter alternative to KBR Park in Jubilee Hills.','Protected forest reserve,Bird watching trails,Peaceful nature walks,Less crowded',0,0,'Morning 6–10 AM','Daylight hours.','Near Shamshabad, Hyderabad',17.2600,78.4100,'https://maps.google.com/?q=Shamshabad+Forest+Hyderabad','Carry water and wear good shoes. Mornings best for birds.','Airport Metro',0,1),

('Osman Sagar South Bund','Lakes & Waterfront',4.0,11,1.5,'Southern approach to Osman Sagar reservoir through Shamshabad. Quieter and less crowded than the main Gandipet bund with views of the lake and Deccan landscape.','Quiet lake views,Rocky Deccan landscape,Less crowded than main bund,Sunset destination',0,0,'Evening 4–6 PM','Open all day.','Shamshabad side, Osman Sagar, Hyderabad',17.2800,78.3700,'https://maps.google.com/?q=Osman+Sagar+Lake+Hyderabad','Best for a peaceful drive and sunset.','None nearby',0,1),

('Wanderlust Café Shamshabad','Food & Dining',4.2,11,1.0,'Popular highway café on Shamshabad–Hyderabad road. Irani chai, South Indian breakfast and biryani. Open 24 hours for airport traffic.','Open 24 hours,Irani chai and biryani,Airport travellers hub,South Indian breakfast',0,0,'Any time — busiest 5–9 AM and 7–11 PM','Open 24 hours.','NH44, Shamshabad, Hyderabad',17.2500,78.4200,'https://maps.google.com/?q=Shamshabad+Highway+Cafe','Convenient stop before or after airport.','Airport Metro',0,1),

-- ── HAYATHNAGAR & RAMOJI ──────────────────────────────────────
('Ramoji Film City','Entertainment',4.7,12,8.0,'Guinness World Record holder — world''s largest film studio complex at 1,666 acres. Theme park, working film studio, hotel resort and entertainment venue. 50+ themed sets, 50+ rides and 5 live shows.','Guinness World Record — 1,666 acres,Bollywood and Tollywood active sets,50+ rides and themed attractions,Chance to spot ongoing film shoots',1150,1150,'Weekdays for shortest crowds; arrive by 9 AM','Daily: 9:00 AM – 5:30 PM. Last entry: 2:00 PM.','Ramoji Film City, Hayathnagar, Hyderabad 501512',17.2543,78.6812,'https://maps.google.com/?q=Ramoji+Film+City+Hyderabad','Full day minimum. Book online for ₹150 discount. Eat before entry.','LB Nagar Metro (then bus/cab 40 min)',1,0),

('Nehru Zoo Lion Safari','Entertainment',4.5,12,1.5,'Open-top vehicle safari through Lion and Tiger enclosures at Nehru Zoological Park — one of the most thrilling wildlife experiences in South India.','Open-top vehicle,Bengal tigers and African lions,Thrilling safari experience',120,200,'Morning 10 AM – 12 PM','Tue–Sun: 10:00 AM – 4:00 PM.','Nehru Zoo, Hyderabad',17.3503,78.4536,'https://maps.google.com/?q=Nehru+Zoo+Hyderabad','Book safari ticket inside zoo. Goes fast — arrive early.','Mehdipatnam (then auto)',1,0),

('Ramoji Film City Studio Tour','Entertainment',4.8,12,4.0,'Behind-the-scenes look at active film and TV productions inside Ramoji Film City. Costume departments, prop stores, edit suites and often spot ongoing Bollywood/Tollywood shoots.','Active film production access,Costume and prop departments,Spot ongoing film shoots',1150,1150,'Weekday morning for best chance of active shoots','9:00 AM – 5:30 PM (included in main ticket).','Ramoji Film City, Hayathnagar, Hyderabad 501512',17.2543,78.6812,'https://maps.google.com/?q=Ramoji+Film+City+Hyderabad','Included in main Ramoji ticket. Weekdays have higher chance of active shoots.','LB Nagar Metro (then cab 40 min)',1,0),

('Hayathnagar Organic Farm Trail','Nature & Parks',4.0,12,2.0,'Organic farms on the rural outskirts of Hayathnagar offering guided farm tours, harvest experiences and farm-to-table meals. A refreshing escape into the Deccan countryside.','Organic farm tours,Harvest experiences,Farm-to-table meals,Deccan countryside escape',200,200,'Morning 8–11 AM','Pre-booking required: 9:00 AM – 1:00 PM.','Hayathnagar Outskirts, Hyderabad',17.3000,78.6500,'https://maps.google.com/?q=Hayathnagar+Hyderabad','Pre-book at least 2 days ahead.','None nearby',0,0),

-- ── KUKATPALLY & KPHB ─────────────────────────────────────────
('IKEA Hyderabad (Kukatpally)','Shopping',4.3,13,3.0,'India''s second and largest IKEA store, 400,000 sq ft with 7,500+ products. The 1,000-seat restaurant serves Swedish meatballs, Indian thalis and Hyderabadi biryani.','India''s largest IKEA store,400,000 sq ft showroom,1,000-seat restaurant with Hyderabadi biryani,Playground and children''s area',0,0,'Weekday afternoons for minimum crowds','Daily: 10:00 AM – 11:00 PM.','Survey No. 84, Hitec City Road, Kukatpally, Hyderabad 500072',17.4617,78.3722,'https://maps.google.com/?q=IKEA+Hyderabad','Restaurant worth visiting even if not shopping. Weekends extremely crowded.','KPHB Metro (then shuttle)',0,0),

('Forum Sujana Mall (Kukatpally)','Shopping',4.2,13,2.5,'North Hyderabad''s large shopping mall with 300+ stores including H&M and Zara, a multiplex, food court and entertainment zone.','300+ stores including H&M and Zara,Multiplex cinema,Large food court,Bowling alley and VR entertainment',0,0,'Afternoon 2–8 PM; weekdays less crowded','Daily: 11:00 AM – 10:00 PM.','Kukatpally Housing Board Colony, Hyderabad 500072',17.4940,78.3960,'https://maps.google.com/?q=Forum+Sujana+Mall+Kukatpally','Multiplex and food court are highlights. Free parking.','KPHB Metro',0,0),

('KPHB Colony Market','Shopping',4.0,13,1.5,'One of North Hyderabad''s largest residential markets. Vegetable vendors, clothing shops, street food stalls. Lively and authentic slice of Hyderabadi daily life.','Large residential colony market,Fresh vegetables and produce,Street food stalls,Affordable daily shopping',0,0,'Morning 7–11 AM or evening 5–8 PM','6:00 AM – 10:00 PM.','KPHB Colony, Kukatpally, Hyderabad 500072',17.4940,78.3960,'https://maps.google.com/?q=KPHB+Colony+Hyderabad','Very local experience. Best for fresh produce.','KPHB Metro',0,1),

('Sarath City Capital Mall','Shopping',4.3,13,3.0,'One of South India''s largest malls at over 2 million sq ft. 300+ stores, food court, multiplex, bowling alley, ice rink and indoor gaming zone.','2 million sq ft — South India''s largest,300+ stores,Indoor ice rink,Bowling alley and gaming zone',0,0,'Afternoon 2–8 PM; weekdays for fewer crowds','Daily: 11:00 AM – 10:30 PM.','Kondapur Main Road, Hyderabad 500084',17.4598,78.3642,'https://maps.google.com/?q=Sarath+City+Capital+Mall+Hyderabad','Ice rink is unique in Hyderabad. Book in advance on weekends.','Raidurg Metro',0,0),

('Kukatpally Tank Bund Lake','Lakes & Waterfront',4.0,13,1.0,'Local lake in Kukatpally with a small garden and walking path. Used by residents for morning walks and evening relaxation.','Neighbourhood lake,Walking path,Evening relaxation',0,0,'Morning 6–9 AM or evening 5–7 PM','Open all day.','Kukatpally, Hyderabad 500072',17.4940,78.3900,'https://maps.google.com/?q=Kukatpally+Lake+Hyderabad','Peaceful local lake. Good for morning walks.','KPHB Metro',0,1),

-- ── KONDAPUR & KOTHAGUDA ──────────────────────────────────────
('EPTRI Botanical Garden','Nature & Parks',4.2,14,2.0,'270-acre Botanical Garden in Kondapur with 3,000+ plant species, cactus greenhouse (200+ varieties), bamboo forest, orchid house and bonsai garden with century-old specimens.','3,000+ plant species in 270 acres,Cactus greenhouse 200+ varieties,Bonsai garden with century-old specimens,Orchid house and bamboo forest',20,100,'Morning or evening; weekdays for uncrowded exploration','Daily: 9:30 AM – 5:30 PM.','Botanical Garden Road, Kondapur, Hyderabad 500084',17.4603,78.3622,'https://maps.google.com/?q=Botanical+Garden+Kondapur+Hyderabad','Wear comfortable shoes — 3–4 km of walking to see it all.','Raidurgam Metro',0,0),

('Kothaguda Crossroads Food Zone','Food & Dining',4.3,14,1.5,'Vibrant food zone at Kothaguda junction with restaurants, cafés and food trucks. From quick biryani to artisan coffee and global cuisine. Very popular with IT professionals.','IT crowd food hub,Artisan coffee cafés,Food trucks and quick bites,Global and Indian cuisine mix',0,0,'Lunch 12–2 PM and evening 6–10 PM','9:00 AM – 12:00 AM.','Kothaguda, Kondapur, Hyderabad 500084',17.4600,78.3700,'https://maps.google.com/?q=Kothaguda+Kondapur+Hyderabad','Great for trying multiple cuisines in one area.','Raidurg Metro',0,0),

('Kondapur Farmers Market','Shopping',4.2,14,1.0,'Weekend organic farmers market. Local farmers sell fresh produce, organic vegetables, honey, homemade jams and artisan food products directly.','Organic farmers market,Fresh local produce,Homemade and artisan foods,Weekend community market',0,0,'Saturday and Sunday mornings 8 AM – 12 PM','Sat–Sun: 8:00 AM – 1:00 PM.','Kondapur, Hyderabad 500084',17.4600,78.3600,'https://maps.google.com/?q=Kondapur+Hyderabad','Arrive early for best selection. Bring your own bags.','Raidurg Metro',0,1),

-- ── CHILKUR & GANDIPET ────────────────────────────────────────
('Osman Sagar (Gandipet) Lake','Lakes & Waterfront',4.3,15,2.0,'Built in 1920 by the 6th Nizam by damming the Musi River. At 46 km² one of the largest lakes in the Deccan. The 3 km dam bund walk has spectacular views of the Deccan plateau.','Built 1920 — historic Musi river reservoir,3 km scenic bund walk,Spectacular sunset destination,Adjacent to Mrugavani Park and Chilkur Temple',0,0,'Evening 4–6 PM for dramatic sunset','Open 24 hours. Boat hire: 9 AM – 6 PM.','Gandipet, Hyderabad 500086',17.3227,78.3147,'https://maps.google.com/?q=Osman+Sagar+Lake+Hyderabad','Best part of Gandipet day trip: Chilkur + Mrugavani + Osman Sagar sunset.','Mehdipatnam (then auto 25 km)',0,1),

('Chilkur Balaji Temple','Religious',4.5,15,2.0,'500-year-old temple of Lord Venkateswara at edge of Osman Sagar. Unique in India — no hundi (donation box). Devotees perform 11 pradakshinas praying for visa approval. Up to 1 lakh visitors on peak Sundays.','500-year-old Sri Venkateswara temple,No donation accepted — unique in India,Visa Balaji Temple — famous for visa prayers',0,0,'Tuesday or Thursday mornings for fewer crowds','Daily: 6:00 AM – 12:30 PM and 3:00 PM – 8:30 PM.','Chilkur Village, Near Gandipet, Hyderabad 500075',17.3383,78.3167,'https://maps.google.com/?q=Chilkur+Balaji+Temple+Hyderabad','Avoid Sundays. Combine with Osman Sagar and Mrugavani.','Mehdipatnam (then auto 25 km)',0,1),

('Mrugavani National Park','Nature & Parks',4.3,15,2.5,'3.5 km² national park bordering Osman Sagar, declared 1994. Protects 600+ plant species, 100+ bird species including rare painted storks. The 6 km trekking trail through mixed deciduous forest is excellent.','Painted storks and paradise flycatchers,6 km trekking trail,Spotted deer visible from trail,Osman Sagar Reservoir views',25,100,'Weekday mornings for birds and deer','Tue–Sun: 9:00 AM – 5:30 PM. Closed Mondays.','Chilkur Road, Near Gandipet, Hyderabad 500075',17.3320,78.3117,'https://maps.google.com/?q=Mrugavani+National+Park+Hyderabad','Combine with Chilkur Balaji and Osman Sagar same day.','Mehdipatnam (then auto 25 km)',0,0),

('Osman Sagar Bund Walk','Lakes & Waterfront',4.3,15,1.5,'3 km scenic embankment walk along Osman Sagar reservoir with Deccan plateau views. Perfect sunset walk with groundnut and chai vendors.','3 km scenic walk,Deccan plateau views,Sunset destination,Street food vendors',0,0,'Evening 4–6 PM for sunset','Open all day.','Gandipet Bund, Hyderabad',17.3227,78.3147,'https://maps.google.com/?q=Osman+Sagar+Lake+Hyderabad','Extraordinary sunsets. Groundnuts and chai at the bund.','Mehdipatnam (then auto 25 km)',0,1),

('Mrugavani Nature Trail','Nature & Parks',4.3,15,2.5,'6 km marked trekking trail through Mrugavani National Park with spotted deer, jackals, porcupines and 100+ bird species.','6 km nature trail,Spotted deer,Jackals,100+ birds',25,100,'Weekday mornings','Tue–Sun: 9:00 AM – 5:30 PM.','Chilkur Road, Gandipet, Hyderabad',17.3320,78.3117,'https://maps.google.com/?q=Mrugavani+National+Park+Hyderabad','Wear trekking shoes. Carry binoculars and water.','Mehdipatnam (then auto 25 km)',0,0),

-- ── AMEERPET ──────────────────────────────────────────────────
('Birla Mandir Hilltop View','Nature & Parks',4.5,16,1.0,'The hilltop garden at Birla Mandir offers panoramic views of Hussain Sagar Lake and the twin cities skyline. Best at sunset.','Panoramic lake views,Twin cities skyline,Sunset photography,Free garden',0,0,'Evening 5–8 PM for sunset','7:00 AM – 9:00 PM.','Naubath Pahad, Khairatabad, Hyderabad',17.4062,78.4691,'https://maps.google.com/?q=Birla+Mandir+Hyderabad','Best at sunset. Free garden access separate from temple entry.','Lakdikapul',0,1),

-- ── BEGUMPET & SOMAJIGUDA ─────────────────────────────────────
('Begumpet Airport Heritage Site','Heritage',4.2,17,1.0,'Old Begumpet Airport established 1930, now an Air Force base. The vintage terminal building is one of the finest Art Deco structures in Hyderabad.','Art Deco terminal from 1930,India''s oldest surviving airport building,Aviation heritage,Colonial-era architecture',0,0,'Morning visits','9:00 AM – 5:00 PM (public areas).','Begumpet, Hyderabad 500016',17.4531,78.4672,'https://maps.google.com/?q=Begumpet+Airport+Hyderabad','Exterior viewing only. Art Deco facade is beautiful to photograph.','Begumpet Metro',0,1),

('Hyderabad Golf Club','Entertainment',4.3,17,4.0,'One of India''s oldest golf clubs established 1920. 18-hole championship course in a beautifully landscaped setting. Visitors can use the driving range and colonial-era clubhouse restaurant.','1920 colonial golf club,18-hole championship course,Colonial clubhouse restaurant',500,500,'Morning tee times 6–10 AM','Daily: 6:00 AM – 7:00 PM.','Near Begumpet, Hyderabad 500016',17.4400,78.4600,'https://maps.google.com/?q=Hyderabad+Golf+Club','Call ahead for visitor access. Dress code enforced.','Begumpet Metro',0,0),

('Prasads IMAX','Entertainment',4.5,17,3.0,'One of the largest IMAX screens in Asia. 72-foot screen with Dolby surround sound on the banks of Hussain Sagar. Hollywood blockbusters, Telugu films and IMAX documentaries.','One of Asia''s largest IMAX screens,72-foot screen,Dolby surround sound,Hussain Sagar lakeside',300,300,'Evening shows 6 PM and 9 PM','Daily: 10:00 AM – 11:30 PM.','NTR Marg, Somajiguda, Hyderabad 500082',17.4225,78.4672,'https://maps.google.com/?q=Prasads+IMAX+Hyderabad','Book online well in advance for new releases.','Lakdikapul Metro',1,0),

('Somajiguda Circle Food Street','Food & Dining',4.3,17,1.5,'One of Hyderabad''s most active lunch and evening dining destinations. Multiple restaurants serving Andhra thalis, biryani, kebabs and Irani chai.','Office lunch hub,Andhra thali restaurants,Biryani and kebab options,Irani chai corners',0,0,'Lunch 12:30–2:30 PM and evening 6–9 PM','7:00 AM – 11:00 PM.','Somajiguda Circle, Hyderabad 500082',17.4280,78.4530,'https://maps.google.com/?q=Somajiguda+Hyderabad','Best for quick affordable Hyderabadi lunch. Cash preferred.','Ameerpet Metro',0,1),

('Raj Bhavan Hyderabad','Heritage',4.3,17,1.0,'Official residence of the Governor of Telangana. Magnificent heritage building in 100+ acres of landscaped gardens. Occasionally open to public during Republic Day and Independence Day.','Governor''s official residence,100+ acres of gardens,Heritage colonial architecture',0,0,'Public events only — check schedule','During public events.','Raj Bhavan Road, Somajiguda, Hyderabad 500082',17.4350,78.4600,'https://maps.google.com/?q=Raj+Bhavan+Hyderabad','Gardens open during Republic Day and Independence Day.','Ameerpet Metro',0,1),

-- ── TARNAKA & MALKAJGIRI ──────────────────────────────────────
('Osmania University Campus','Heritage',4.5,18,1.5,'Beautiful colonial-era university campus built in 1917. The Arts College building is an architectural masterpiece blending Islamic, Kakatiya and European styles.','1917 colonial architecture,Arts College masterpiece,Indo-Islamic style,Heritage campus walk',0,0,'Morning 8–11 AM','7:00 AM – 6:00 PM.','Osmania University, Hyderabad',17.4167,78.5333,'https://maps.google.com/?q=Osmania+University+Hyderabad','Walk through the campus. Arts College building is the highlight.','Osmania University',1,1),

('Keesara Gutta Shiva Temple','Religious',4.4,18,1.5,'Ancient hilltop Shiva temple 30 km from Hyderabad. Popular pilgrimage site with panoramic views from the rocky summit.','Ancient hilltop temple,Panoramic views,Sunrise views,Pilgrimage site',0,0,'Early morning for sunrise','6:00 AM – 8:00 PM.','Keesara Gutta, Hyderabad',17.5000,78.5667,'https://maps.google.com/?q=Keesara+Gutta+Temple+Hyderabad','Climb is steep but manageable. Beautiful sunrise views.','None nearby',0,1),

-- ── DILSUKHNAGAR ──────────────────────────────────────────────
('Dilsukhnagar Market','Shopping',4.1,19,2.0,'One of Hyderabad''s largest commercial markets serving southern suburbs. Clothing, electronics, jewellery, footwear and household goods at wholesale and retail prices.','Large southern Hyderabad market,Clothing and electronics at low prices,Authentic local street food',0,0,'Morning 10 AM – 1 PM or evening 5–8 PM','9:00 AM – 9:00 PM.','Dilsukhnagar Main Road, Hyderabad 500060',17.3689,78.5267,'https://maps.google.com/?q=Dilsukhnagar+Market+Hyderabad','Bargain at street stalls. Good for everyday goods.','Dilsukhnagar Metro',0,1),

('Dilsukhnagar Street Food Lane','Food & Dining',4.4,19,1.5,'Authentic and affordable street food lanes of southern Hyderabad. Andhra-style spicy chaat, dosas, biryani stalls and Irani chai. A true local experience.','Authentic southern Hyderabad street food,Andhra-style spicy chaat,Affordable biryani stalls',0,0,'Evening 5–9 PM','Most stalls: 6:00 AM – 11:00 PM.','Dilsukhnagar Main Road, Hyderabad 500060',17.3689,78.5267,'https://maps.google.com/?q=Dilsukhnagar+Street+Food+Hyderabad','Cash only. Andhra preparations are very spicy — ask for less.','Dilsukhnagar Metro',0,1),

('Chilkalguda Lake','Lakes & Waterfront',3.9,19,1.0,'Local lake in the Dilsukhnagar area for morning walks and evening relaxation. Migratory birds visit during winter months.','Local residential lake,Morning walking track,Migratory birds in winter',0,0,'Morning 6–8 AM or evening 5–7 PM','Open all day.','Chilkalguda, Dilsukhnagar, Hyderabad',17.3750,78.5300,'https://maps.google.com/?q=Chilkalguda+Lake+Hyderabad','Good for an early morning walk.','Dilsukhnagar Metro',0,1),

('Bagh Lingampally Lake','Nature & Parks',3.8,19,1.0,'Quiet neighbourhood lake near Dilsukhnagar popular for morning jogging and evening walks. Small garden with benches surrounds the lake.','Neighbourhood lake,Morning jogging track,Evening walking garden',0,0,'Morning 6–9 AM','6:00 AM – 8:00 PM.','Bagh Lingampally, Near Dilsukhnagar, Hyderabad',17.3600,78.5200,'https://maps.google.com/?q=Bagh+Lingampally+Hyderabad','Local experience. Best in the early morning.','Dilsukhnagar Metro',0,1),

-- ── MEHDIPATNAM & TOLICHOWKI ──────────────────────────────────
('Shah Ghouse Café & Restaurant','Food & Dining',4.7,20,1.0,'One of Hyderabad''s most visited biryani institutions on Tolichowki Road. Traditional kachchi method biryani. The morning mutton biryani sells out by 11 AM.','Morning biryani sells out by 11 AM,Kachchi gosht biryani — traditional method,Haleem available outside Ramzan',0,0,'For morning biryani arrive by 9 AM. Regular meals: 11 AM – 3 PM','Daily: 6:00 AM – 11:30 PM.','Tolichowki, Hyderabad 500008',17.3967,78.4167,'https://maps.google.com/?q=Shah+Ghouse+Tolichowki+Hyderabad','Morning biryani is in a league of its own. Go before 9 AM. Cash only.','Mehdipatnam Metro (then auto)',1,1),

('Shah Ghouse Original Tolichowki','Food & Dining',4.8,20,1.0,'The original Shah Ghouse branch — considered by many the city''s finest biryani. Morning biryani sells out by 11 AM. Haleem also excellent outside Ramzan.','Original branch,Morning biryani sells out by 11 AM,Kachchi gosht biryani',0,0,'Morning 6–11 AM for best biryani','6:00 AM – 11:30 PM.','Tolichowki Main Road, Hyderabad',17.3967,78.4167,'https://maps.google.com/?q=Shah+Ghouse+Tolichowki','Morning biryani is in a league of its own. Arrive by 9 AM.','Mehdipatnam',1,1),

('Sarvi Restaurant Tolichowki','Food & Dining',4.6,20,1.0,'Beloved Tolichowki institution. Famous for charcoal-grilled seekh kababs, boti kababs and Hyderabadi pathar gosht (meat on a granite slab). Often considered the best kabab destination in Hyderabad.','Best charcoal seekh kababs in Hyderabad,Pathar gosht — meat on granite slab,Boti kabab and shami kabab',0,0,'Dinner 7–11 PM when grills are at their best','Daily: 12:00 PM – 12:00 AM.','Tolichowki, Hyderabad 500008',17.3967,78.4150,'https://maps.google.com/?q=Sarvi+Restaurant+Tolichowki+Hyderabad','Order seekh kabab + boti kabab + roomali roti.','Mehdipatnam Metro',1,1),

('Tolichowki Irani Hotel Row','Food & Dining',4.5,20,1.5,'Celebrated cluster of authentic Irani and traditional Hyderabadi hotels. Old City–style breakfast, Irani chai, Osmania biscuits, haleem and biryani at unchanged prices.','Cluster of traditional Hyderabadi hotels,Old City–style breakfast,Affordable Irani chai and biryani',0,0,'Morning 6–10 AM for breakfast; lunch 12–3 PM','6:00 AM – 10:00 PM.','Tolichowki Main Road, Hyderabad 500008',17.3967,78.4167,'https://maps.google.com/?q=Tolichowki+Hyderabad','Shah Ghouse and Sarvi are the top names here.','Mehdipatnam Metro',1,1),

('Mehdipatnam Bus Station Area Market','Shopping',3.9,20,1.0,'Busy market surrounding Mehdipatnam Bus Station. Street vendors, wholesale textiles, fruit markets and street food stalls.','Busy local market,Wholesale textiles,Fresh produce,Street food stalls',0,0,'Morning 8 AM – 12 PM','7:00 AM – 9:00 PM.','Mehdipatnam, Hyderabad 500028',17.3950,78.4350,'https://maps.google.com/?q=Mehdipatnam+Hyderabad','Very local experience. Cash only. Watch belongings.','Mehdipatnam Metro',0,1),

-- ── MIYAPUR & CHANDANAGAR ─────────────────────────────────────
('IKEA Hyderabad Restaurant','Food & Dining',4.3,21,1.0,'The 1,000-seat IKEA restaurant serving Swedish meatballs, Hyderabadi biryani, Indian thalis and Swedish desserts. Unique East-meets-West dining experience.','Swedish meatballs,Hyderabadi biryani in IKEA,1,000 seats,Swedish-Indian fusion',0,0,'Lunch 12–2 PM','10:00 AM – 11:00 PM.','IKEA Hyderabad, Kukatpally',17.4617,78.3722,'https://maps.google.com/?q=IKEA+Hyderabad','Restaurant worthwhile even if not shopping. Very affordable.','KPHB (then shuttle)',0,1),

('Miyapur Lake','Lakes & Waterfront',3.9,21,1.0,'Neighbourhood lake in Miyapur with a walking path and seating areas. Popular for morning walks and evening relaxation.','Neighbourhood lake,Walking path,Evening relaxation,Migratory birds in winter',0,0,'Morning 6–9 AM or evening 5–7 PM','Open all day.','Miyapur, Hyderabad 500049',17.4950,78.3450,'https://maps.google.com/?q=Miyapur+Lake+Hyderabad','Migratory birds visit December–February.','Miyapur Metro',0,1),

('Chandanagar Weekly Market','Shopping',4.0,21,1.5,'Large weekly market serving western suburbs. Fresh produce, clothing, household items and street food. Busiest on Sundays.','Weekly Sunday market,Fresh produce and vegetables,Affordable clothing,Street food vendors',0,0,'Sunday mornings 7 AM – 1 PM','Sundays: 7:00 AM – 2:00 PM.','Chandanagar, Hyderabad 500050',17.4900,78.3300,'https://maps.google.com/?q=Chandanagar+Hyderabad','Sunday only. Go early for best selection.','Miyapur Metro (then auto)',0,1),

-- ── KOMPALLY & MEDCHAL ────────────────────────────────────────
('Ananthagiri Hills Trek','Nature & Parks',4.5,22,5.0,'Scenic hill range 90 km from Hyderabad with coffee plantations, waterfalls and forest trails. Popular trekking day trip.','Trekking,Coffee plantations,Waterfalls,Forest trails,Day trip',0,0,'June to October for waterfalls','Daylight hours.','Ananthagiri, Vikarabad District',17.3333,77.9667,'https://maps.google.com/?q=Ananthagiri+Hills+Vikarabad','Day trip from Hyderabad. Hire local guide for trekking.','None nearby (cab from city)',1,1),

('Manjeera Wildlife Sanctuary','Nature & Parks',4.3,22,3.0,'Crocodile sanctuary on Manjeera River 90 km from Hyderabad. Home to mugger crocodiles, painted storks and river birds. Boat safari available.','Mugger crocodiles,Painted storks,Boat safari,River birds',50,100,'October to March','8:00 AM – 5:00 PM.','Manjeera, Sangareddy District',17.7667,77.9833,'https://maps.google.com/?q=Manjeera+Wildlife+Sanctuary','Binoculars essential.','None nearby (cab from city)',0,0),

-- ── PATANCHERU & SANGAREDDY ───────────────────────────────────
('Sanghi Temple','Religious',4.5,23,2.0,'Magnificent temple complex 25 km from Hyderabad. Stunning South Indian Dravidian architecture with elaborate carvings. Temple tram available.','Dravidian architecture,Elaborate carvings,Temple tram,Peaceful atmosphere',0,0,'Any time','6:00 AM – 8:00 PM.','Sanghi Nagar, Patancheru, Hyderabad',17.5667,78.2167,'https://maps.google.com/?q=Sanghi+Temple+Hyderabad','Take the temple tram. Beautiful architecture.','None nearby',0,1),

-- ── YAPRAL & ALWAL ────────────────────────────────────────────
('Alwal Cantonment Heritage Walk','Heritage',4.1,24,1.5,'Part of the historic Secunderabad Cantonment established by the British in the early 19th century. Tree-lined avenues, colonial-era bungalows, old churches and military barracks.','British colonial bungalows,19th century cantonment layout,Tree-lined military avenues',0,0,'Morning 7–10 AM for peaceful walk','Open all day (public roads).','Alwal, Secunderabad Cantonment, Hyderabad',17.4900,78.5200,'https://maps.google.com/?q=Alwal+Cantonment+Hyderabad','Walking only. Best on weekday mornings.','None nearby',0,1),

('Yapral Lake','Lakes & Waterfront',4.0,24,1.0,'Peaceful lake in Yapral area for morning walks and bird watching. Attracts migratory birds in winter including painted storks and waders.','Peaceful lake setting,Migratory birds in winter,Morning walks',0,0,'Morning 6–9 AM for birds','Open all day.','Yapral, Secunderabad, Hyderabad',17.4800,78.5400,'https://maps.google.com/?q=Yapral+Lake+Hyderabad','Carry binoculars in winter for migratory birds.','None nearby',0,1),

('Trimulgherry Fort Ruins','Heritage',4.0,24,1.0,'Ruins of a 19th-century British military fort at Trimulgherry. Stone walls, old barracks and gun emplacements give a sense of the British colonial military presence.','British military fort ruins,19th century military history,Stone walls and gun emplacements',0,0,'Morning or evening','Daylight hours.','Trimulgherry, Secunderabad, Hyderabad',17.4750,78.5300,'https://maps.google.com/?q=Trimulgherry+Fort+Hyderabad','Wear good shoes. Uneven ground.','None nearby',0,1),

('Alwal Irani Chai Corner','Food & Dining',4.2,24,0.5,'Authentic Irani chai shops in Alwal serving the traditional Hyderabadi breakfast — strong milky chai with Osmania biscuits and bun maska.','Authentic Irani chai,Osmania biscuits,Bun maska,Local cantonment atmosphere',0,0,'Early morning 6–9 AM','5:00 AM – 11:00 PM.','Alwal Main Road, Secunderabad, Hyderabad',17.4900,78.5100,'https://maps.google.com/?q=Alwal+Hyderabad','Standing chai experience. Very affordable and local.','None nearby',0,1),

-- ── MEDAK & NIZAMABAD ROAD ────────────────────────────────────
('Medak Cathedral','Religious',4.7,25,1.5,'One of the largest churches in Asia built in 1924. Stunning Gothic architecture with spectacular stained glass windows depicting biblical scenes.','Largest church in Asia,Gothic architecture 1924,Stunning stained glass windows',0,0,'Any time — Sunday mass is spectacular','6:00 AM – 8:00 PM.','Medak Town, Medak District',17.6167,78.0833,'https://maps.google.com/?q=Medak+Cathedral','100 km from Hyderabad. Combine with Medak Fort same day.','None nearby (cab from city)',1,1),

('Medak Fort','Heritage',4.3,25,2.0,'Ancient fort built by the Kakatiyas in the 12th century on a rocky hilltop in Medak. Panoramic views and rich multi-dynasty history.','12th century Kakatiya fort,Hilltop panoramic views,Multi-dynasty history',0,0,'October to March, morning','Daylight hours.','Medak Town, Medak District',17.6200,78.0800,'https://maps.google.com/?q=Medak+Fort','Combine with Medak Cathedral. 100 km from Hyderabad.','None nearby',0,1);

-- ================================================================
-- VIEW
-- ================================================================
CREATE OR REPLACE VIEW v_places_full AS
SELECT tp.*, a.area_name, a.zone,
  CASE WHEN tp.entry_fee_indian = 0    THEN 'Free'
       WHEN tp.entry_fee_indian < 100  THEN 'Budget'
       WHEN tp.entry_fee_indian < 500  THEN 'Moderate'
       ELSE 'Premium' END AS fee_tier
FROM tourist_places tp JOIN areas a ON tp.area_id = a.id;

-- ================================================================
-- VERIFY
-- ================================================================
SELECT COUNT(*) AS total_areas  FROM areas;
SELECT COUNT(*) AS total_places FROM tourist_places;
SELECT a.area_name, COUNT(tp.id) AS place_count
FROM areas a LEFT JOIN tourist_places tp ON tp.area_id = a.id
GROUP BY a.id, a.area_name ORDER BY place_count DESC;
SELECT '✅ BharatNavX database loaded successfully!' AS status;

-- ================================================================
-- BHARATNAVX — AUTH DATABASE
-- Separate database for user authentication
-- Run this ONCE in MySQL Workbench
-- ================================================================

CREATE DATABASE IF NOT EXISTS bharatnavx_auth CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE bharatnavx_auth;

CREATE TABLE IF NOT EXISTS users (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    full_name       VARCHAR(100) NOT NULL,
    email           VARCHAR(150) NOT NULL UNIQUE,
    username        VARCHAR(80)  NOT NULL UNIQUE,
    password_hash   VARCHAR(256) NOT NULL,
    profile_pic     VARCHAR(300) DEFAULT NULL,
    is_google       TINYINT(1)   DEFAULT 0,
    google_id       VARCHAR(200) DEFAULT NULL,
    is_verified     TINYINT(1)   DEFAULT 0,
    reset_token     VARCHAR(200) DEFAULT NULL,
    reset_expires   DATETIME     DEFAULT NULL,
    created_at      TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    last_login      TIMESTAMP    DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

SELECT '✅ bharatnavx_auth database and users table created!' AS status;

-- Switch to the tourism database first
USE hyderabad_tourism;

-- Now add the full-text index
ALTER TABLE tourist_places ADD FULLTEXT(place_name, category, description, features);

DESCRIBE tourist_places;

USE hyderabad_tourism;
DESCRIBE tourist_places;

-- 1. Switch to your database
USE hyderabad_tourism;

-- 2. Make sure the text 'fonts' match perfectly for these three columns
ALTER TABLE tourist_places 
MODIFY name VARCHAR(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
MODIFY description TEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
MODIFY highlights TEXT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- 3. Create the Search Index (Excluding 'category' because it's an ENUM)
ALTER TABLE tourist_places 
ADD FULLTEXT idx_search (name, description, highlights);

SHOW DATABASES;
USE bharatnavx_auth;
SHOW TABLES;

ALTER TABLE users ADD COLUMN is_admin BOOLEAN DEFAULT FALSE;
UPDATE users SET is_admin = 1 WHERE email = 'peddadaramya468@gmail.com';
SELECT email, is_admin FROM users WHERE email = 'peddadaramya468@gmail.com';

-- ════ DEMO ADMIN CREDENTIALS FOR TESTING ════
-- These credentials will be shown on login page for easy testing
-- Regular User: testuser / Test@123
-- Admin User: admin / AdminPass123
-- Email: admin@bharatnavx.com

-- First ensure demo users exist (run ONCE only)
-- Regular Demo User
INSERT INTO users (full_name, username, email, password_hash, is_admin) 
SELECT 'Test User', 'testuser', 'test@example.com', '7b52009b64fd0a2a49e6d8a939753077792b0554fc1ba1a96f97db2ecdd54e8e', 0
WHERE NOT EXISTS (SELECT 1 FROM users WHERE username = 'testuser');

-- Admin Demo User  
INSERT INTO users (full_name, username, email, password_hash, is_admin) 
SELECT 'BharatNavX Admin', 'admin', 'admin@bharatnavx.com', 'b84d82e72ff90cc30f2e69ed2f8aafbcc9e54a6c1a86c2e1ef66de24d0f28e4e', 1
WHERE NOT EXISTS (SELECT 1 FROM users WHERE username = 'admin');

ALTER TABLE `hyderabad_tourism`.`localities_data` 
ADD COLUMN `id` INT AUTO_INCREMENT PRIMARY KEY FIRST;

CREATE TABLE password_reset_codes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    otp_code VARCHAR(6) NOT NULL,
    expires_at DATETIME NOT NULL,
    used BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (user_id) REFERENCES users(id)
);