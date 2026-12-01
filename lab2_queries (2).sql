-- Лабораторная работа №2. Создание запросов. Вариант 25


-- Созданы запросы на выборку и проверена корректность их работы

-- Выборка 1: трек-номера корреспонденции, отправленной в конвертах
SELECT c.track_number
FROM Correspondence c
JOIN Types_of_correspondence t ON t.type_id = c.type_id
WHERE t.packaging ILIKE '%конверт%';

-- Выборка 2: виды корреспонденции с пропорциональными средними длиной, шириной и высотой
WITH avg_sizes AS (
    SELECT type_name,
           (min_length + max_length) / 2.0 AS l,
           (min_width  + max_width)  / 2.0 AS w,
           (min_height + max_height) / 2.0 AS h
    FROM Types_of_correspondence
),
ordered AS (
    SELECT type_name,
           LEAST(l, w, h)    AS a,
           l + w + h - LEAST(l, w, h) - GREATEST(l, w, h) AS b,
           GREATEST(l, w, h) AS c
    FROM avg_sizes
)
SELECT type_name
FROM ordered
WHERE a > 0
  AND ABS(b * b - a * c) <= 0.01 * b * b;


-- Создан запрос на создание таблицы и проверена корректность его работы
DROP TABLE IF EXISTS New_table;

CREATE TABLE New_table AS
SELECT c.track_number, c.type_id, c.weight, c.length, c.width, c.height,
       t.packaging, t.type_name,
       t.min_length, t.max_length,
       t.min_width,  t.max_width,
       t.min_height, t.max_height
FROM Correspondence c
JOIN Types_of_correspondence t ON t.type_id = c.type_id
WHERE t.packaging ILIKE '%конверт%';

SELECT * FROM New_table ORDER BY track_number;


-- Создан запрос на добавление и проверена корректность его работы
INSERT INTO New_table
SELECT c.track_number, c.type_id, c.weight, c.length, c.width, c.height,
       t.packaging, t.type_name,
       t.min_length, t.max_length,
       t.min_width,  t.max_width,
       t.min_height, t.max_height
FROM Correspondence c
JOIN Types_of_correspondence t ON t.type_id = c.type_id
WHERE (c.length NOT BETWEEN t.min_length AND t.max_length
    OR c.width  NOT BETWEEN t.min_width  AND t.max_width
    OR c.height NOT BETWEEN t.min_height AND t.max_height)
  AND c.track_number NOT IN (SELECT track_number FROM New_table);

SELECT * FROM New_table ORDER BY track_number;


-- Создан запрос на изменение и проверена корректность его работы
UPDATE New_table
SET length = length + 1,
    width  = width  + 1,
    height = height + 1
WHERE packaging ILIKE '%конверт%'
  AND weight <> TRUNC(weight);

SELECT * FROM New_table ORDER BY track_number;


-- Создан запрос на удаление и проверена корректность его работы
DELETE FROM New_table
WHERE track_number ~ '^ {2,}'
   OR track_number ~ ' {2,}$';

SELECT * FROM New_table ORDER BY track_number;


-- Создан групповой запрос и проверена корректность возвращаемых им данных
SELECT CASE
           WHEN t.packaging ILIKE '%конверт%'   THEN 'Конверты'
           WHEN t.type_name ILIKE '%бандероль%' THEN 'Бандероли'
           WHEN t.type_name ILIKE '%посылк%'    THEN 'Посылки'
       END AS category,
       COUNT(DISTINCT t.packaging) AS packaging_kinds
FROM Correspondence c
JOIN Types_of_correspondence t ON t.type_id = c.type_id
WHERE t.packaging ILIKE '%конверт%'
   OR t.type_name ILIKE '%бандероль%'
   OR t.type_name ILIKE '%посылк%'
GROUP BY 1;
