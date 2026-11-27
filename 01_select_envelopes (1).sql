SELECT c.track_number
FROM Correspondence c
JOIN Types_of_correspondence t ON t.type_id = c.type_id
WHERE t.packaging = 'Конверт';
