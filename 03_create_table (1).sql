DROP TABLE IF EXISTS New_table;

INSERT INTO Correspondence (track_number, type_id, weight, length, width, height, sender_id, stamp_amount)
SELECT 'RU100000901',
       (SELECT type_id FROM Types_of_correspondence WHERE type_name = 'Посылка'),
       5.00, 999.00, 30.00, 20.00,
       (SELECT sender_id FROM Correspondence LIMIT 1),
       100.00
WHERE NOT EXISTS (SELECT 1 FROM Correspondence WHERE track_number = 'RU100000901');

INSERT INTO Correspondence (track_number, type_id, weight, length, width, height, sender_id, stamp_amount)
SELECT '  RU100000902',
       (SELECT type_id FROM Types_of_correspondence WHERE type_name = 'Маленькая посылка'),
       1.00, 20.00, 999.00, 10.00,
       (SELECT sender_id FROM Correspondence LIMIT 1),
       50.00
WHERE NOT EXISTS (SELECT 1 FROM Correspondence WHERE track_number = '  RU100000902');

SELECT c.track_number, c.weight, c.length, c.width, c.height,
       t.type_id, t.type_name, t.packaging,
       t.min_length, t.max_length,
       t.min_width, t.max_width,
       t.min_height, t.max_height
INTO New_table
FROM Correspondence c
JOIN Types_of_correspondence t ON t.type_id = c.type_id
WHERE t.packaging = 'Конверт';
