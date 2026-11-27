INSERT INTO New_table
SELECT c.track_number, c.weight, c.length, c.width, c.height,
       t.type_id, t.type_name, t.packaging,
       t.min_length, t.max_length,
       t.min_width, t.max_width,
       t.min_height, t.max_height
FROM Correspondence c
JOIN Types_of_correspondence t ON t.type_id = c.type_id
WHERE (c.length NOT BETWEEN t.min_length AND t.max_length
   OR c.width NOT BETWEEN t.min_width AND t.max_width
   OR c.height NOT BETWEEN t.min_height AND t.max_height)
  AND c.track_number NOT IN (SELECT track_number FROM New_table);
