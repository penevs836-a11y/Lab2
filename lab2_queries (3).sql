-- Лабораторная работа №2. Создание запросов. Вариант 25


-- Вывести трек-номера для всей корреспонденции, отправленной в конвертах.
SELECT c.track_number
FROM Correspondence c
JOIN Types_of_correspondence t ON t.type_id = c.type_id
WHERE t.packaging ILIKE '%конверт%';

-- Вывести виды корреспонденции, для которых средние значения длины, ширины и высоты являются пропорциональными.
SELECT type_name
FROM (
    SELECT type_name,
           (min_length + max_length) / 2.0 AS l,
           (min_width  + max_width)  / 2.0 AS w,
           (min_height + max_height) / 2.0 AS h
    FROM Types_of_correspondence
) s
WHERE ABS(l / w - w / h) < 0.01
   OR ABS(w / l - l / h) < 0.01
   OR ABS(l / h - h / w) < 0.01;


-- Создать таблицу, содержащую данные 1 запроса с указанием веса, длины, ширины и высоты, а также всей информации о видах корреспонденции.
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


-- Добавить в созданную таблицу трек-номера посылок, длина, ширина или высота которых выходит за рамки обусловленного диапазона.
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


-- В созданной таблице для всех посылок, упакованных в конверты и имеющих дробный вес, увеличить все размеры на 1 см.
UPDATE New_table
SET length = length + 1,
    width  = width  + 1,
    height = height + 1
WHERE packaging ILIKE '%конверт%'
  AND weight <> TRUNC(weight);

SELECT * FROM New_table ORDER BY track_number;


-- Удалить все посылки, трек-номера которых содержат более одного пробела в начале или конце номера.
DELETE FROM New_table
WHERE track_number ~ '^ {2,}'
   OR track_number ~ ' {2,}$';

SELECT * FROM New_table ORDER BY track_number;


-- Посчитать сколько различных видов упаковки использовалось для конвертов, бандеролей и посылок.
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
