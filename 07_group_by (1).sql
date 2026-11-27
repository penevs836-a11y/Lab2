SELECT category, COUNT(DISTINCT packaging) AS packaging_kinds
FROM (
    SELECT CASE
               WHEN t.packaging ILIKE '%конверт%' THEN 'Конверты'
               WHEN t.type_name ILIKE '%бандерол%' THEN 'Бандероли'
               WHEN t.type_name ILIKE '%посылк%' THEN 'Посылки'
           END AS category,
           t.packaging
    FROM Correspondence c
    JOIN Types_of_correspondence t ON t.type_id = c.type_id
) s
WHERE category IS NOT NULL
GROUP BY category;
