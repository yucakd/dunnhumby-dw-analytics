-- 01 Database Exploration | Explore all tables in the database 
USE DunnhumbyAnalytics;

SELECT 
    TABLE_CATALOG, 
    TABLE_SCHEMA, 
    TABLE_NAME, 
    TABLE_TYPE
FROM INFORMATION_SCHEMA.TABLES;

-- 01 Database Exploration | Explore all columns and data types (tüm kolonları ve veri tiplerini listele)
USE DunnhumbyAnalytics;

SELECT 
    TABLE_NAME, 
    COLUMN_NAME, 
    DATA_TYPE, 
    IS_NULLABLE, 
    CHARACTER_MAXIMUM_LENGTH
FROM INFORMATION_SCHEMA.COLUMNS
ORDER BY TABLE_NAME, ORDINAL_POSITION;