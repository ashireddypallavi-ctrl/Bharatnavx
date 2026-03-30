-- ============================================================================
-- BHARATNAVX - PRODUCTION DEPLOYMENT VERIFICATION SCRIPT
-- Use this to verify that the production database is correctly set up
-- ============================================================================

USE hyderabad_tourism;

-- ============================================================================
-- VERIFICATION 1: Data Integrity Check
-- ============================================================================
PRINT 'VERIFICATION 1: DATA INTEGRITY CHECK';
PRINT '=====================================';

-- Show total counts
SELECT 
    'TOURIST PLACES' as `Entity`,
    COUNT(*) as `Count`,
    CASE WHEN COUNT(*) = 42 THEN '✓ PASS' ELSE '✗ FAIL' END as `Status`
FROM tourist_places

UNION ALL

SELECT 
    'AREAS',
    COUNT(*),
    CASE WHEN COUNT(*) = 25 THEN '✓ PASS' ELSE '✗ FAIL' END
FROM areas

UNION ALL

SELECT 
    'CATEGORIES',
    COUNT(*),
    CASE WHEN COUNT(*) = 8 THEN '✓ PASS' ELSE '✗ FAIL' END
FROM categories;

PRINT '';

-- ============================================================================
-- VERIFICATION 2: No NULL Values Check
-- ============================================================================
PRINT 'VERIFICATION 2: NO NULL VALUES CHECK';
PRINT '====================================';

SELECT 
    'Name field' as `Field`,
    COUNT(*) as `NULL_Count`,
    CASE WHEN COUNT(*) = 0 THEN '✓ PASS' ELSE '✗ FAIL' END as `Status`
FROM tourist_places 
WHERE name IS NULL

UNION ALL

SELECT 
    'Description field',
    COUNT(*),
    CASE WHEN COUNT(*) = 0 THEN '✓ PASS' ELSE '✗ FAIL' END
FROM tourist_places 
WHERE description IS NULL

UNION ALL

SELECT 
    'Address field',
    COUNT(*),
    CASE WHEN COUNT(*) = 0 THEN '✓ PASS' ELSE '✗ FAIL' END
FROM tourist_places 
WHERE address IS NULL;

PRINT '';

-- ============================================================================
-- VERIFICATION 3: Category Distribution
-- ============================================================================
PRINT 'VERIFICATION 3: CATEGORY DISTRIBUTION';
PRINT '====================================';

SELECT 
    c.name as `Category`,
    COUNT(tp.id) as `Places Count`,
    CASE 
        WHEN c.name = 'Heritage' AND COUNT(tp.id) >= 6 THEN '✓ OK'
        WHEN c.name = 'Religious' AND COUNT(tp.id) >= 4 THEN '✓ OK'
        WHEN c.name = 'Museum' AND COUNT(tp.id) >= 5 THEN '✓ OK'
        WHEN c.name = 'Food' AND COUNT(tp.id) >= 7 THEN '✓ OK'
        WHEN c.name = 'Shopping' AND COUNT(tp.id) >= 6 THEN '✓ OK'
        WHEN c.name = 'Entertainment' AND COUNT(tp.id) >= 8 THEN '✓ OK'
        WHEN c.name = 'Lakes' AND COUNT(tp.id) >= 4 THEN '✓ OK'
        WHEN c.name = 'Nature' AND COUNT(tp.id) >= 2 THEN '✓ OK'
        ELSE '✗ INSUFFICIENT'
    END as `Status`
FROM categories c
LEFT JOIN tourist_places tp ON c.id = tp.category_id
GROUP BY c.id, c.name
ORDER BY `Places Count` DESC;

PRINT '';

-- ============================================================================
-- VERIFICATION 4: Area Distribution
-- ============================================================================
PRINT 'VERIFICATION 4: AREA DISTRIBUTION (Sample)';
PRINT '=========================================';

SELECT 
    a.name as `Area`,
    COUNT(tp.id) as `Places`,
    GROUP_CONCAT(c.name SEPARATOR ', ') as `Categories`
FROM areas a
LEFT JOIN tourist_places tp ON a.id = tp.area_id
LEFT JOIN categories c ON tp.category_id = c.id
GROUP BY a.id, a.name
ORDER BY COUNT(tp.id) DESC
LIMIT 10;

PRINT '';

-- ============================================================================
-- VERIFICATION 5: Data Completeness (Sample)
-- ============================================================================
PRINT 'VERIFICATION 5: DATA COMPLETENESS (Sample Places)';
PRINT '===============================================';

SELECT 
    name as `Name`,
    CHAR_LENGTH(description) as `Desc Length`,
    entry_fee_indian as `Indian Fee`,
    entry_fee_foreign as `Foreign Fee`,
    opening_time as `Open`,
    closing_time as `Close`,
    CASE 
        WHEN entry_fee_indian > 0 AND CHAR_LENGTH(description) > 100 AND opening_time IS NOT NULL THEN '✓ Complete'
        ELSE '⚠ Check'
    END as `Status`
FROM tourist_places
ORDER BY RAND()
LIMIT 5;

PRINT '';

-- ============================================================================
-- VERIFICATION 6: Database Performance
-- ============================================================================
PRINT 'VERIFICATION 6: QUERY PERFORMANCE';
PRINT '================================';

-- Verify indexes exist
SHOW INDEX FROM tourist_places 
WHERE Column_name IN ('area_id', 'category_id', 'rating');

PRINT '';

-- ============================================================================
-- VERIFICATION 7: Auth Database Check (if exists)
-- ============================================================================
PRINT 'VERIFICATION 7: AUTH DATABASE CHECK';
PRINT '==================================';

SELECT 
    'Demo users' as `Entity`,
    COUNT(*) as `Count`,
    CASE WHEN COUNT(*) >= 2 THEN '✓ PASS' ELSE '✗ FAIL' END as `Status`
FROM bharatnavx_auth.users;

PRINT '';

-- ============================================================================
-- SAMPLE DATA QUERIES
-- ============================================================================
PRINT 'SAMPLE DATA QUERIES (First 3 of each)';
PRINT '===================================';

-- Sample Heritage Places
SELECT 'HERITAGE PLACES' as `Category`;
SELECT * FROM tourist_places 
WHERE category_id = (SELECT id FROM categories WHERE name = 'Heritage')
LIMIT 3;

PRINT '';

-- Sample Food Places
SELECT 'FOOD PLACES' as `Category`;
SELECT name, area_id, rating FROM tourist_places 
WHERE category_id = (SELECT id FROM categories WHERE name = 'Food')
LIMIT 3;

PRINT '';

-- Sample Areas
SELECT 'SAMPLE AREAS' as `Category`;
SELECT * FROM areas LIMIT 3;

PRINT '';

-- ============================================================================
-- FINAL VERIFICATION SUMMARY
-- ============================================================================
PRINT 'FINAL VERIFICATION SUMMARY';
PRINT '=========================';

SELECT CONCAT(
    'Database Status: ',
    IF(
        (SELECT COUNT(*) FROM tourist_places) = 42
        AND (SELECT COUNT(*) FROM areas) = 25
        AND (SELECT COUNT(*) FROM categories) = 8,
        '✓ READY FOR PRODUCTION',
        '✗ NEEDS ATTENTION'
    )
) as `Overall Status`;

PRINT '';
PRINT 'If all checks show ✓ PASS, the database is ready for deployment!';
PRINT '';

-- ============================================================================
-- END OF VERIFICATION SCRIPT
-- ============================================================================
