-- Лабораторная №2. Создание запросов. Вариант 25 (Post_Office_25)


-- 1. Выборка: трек-номера корреспонденции, отправленной в конвертах
SELECT c.track_number
FROM Correspondence c
JOIN Types_of_correspondence t ON t.type_id = c.type_id
WHERE t.packaging ILIKE '%конверт%';


-- 2. Выборка: виды корреспонденции с пропорциональными средними длиной, шириной и высотой
SELECT t.type_name
FROM Types_of_correspondence t
WHERE ABS(
        ((t.min_length + t.max_length) / 2.0) / ((t.min_width  + t.max_width)  / 2.0)
      - ((t.min_width  + t.max_width)  / 2.0) / ((t.min_height + t.max_height) / 2.0)
      ) < 0.01;


-- 3. Создание таблицы New_table из данных запроса 1 (вес, размеры, информация о видах)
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


-- 4. INSERT SELECT: добавление посылок, у которых длина, ширина или высота выходят за допустимый диапазон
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


-- 5. UPDATE: для посылок в конвертах с дробным весом увеличить все размеры на 1 см
UPDATE New_table
SET length = length + 1,
    width  = width  + 1,
    height = height + 1
WHERE packaging ILIKE '%конверт%'
  AND weight <> TRUNC(weight);


-- 6. DELETE: удаление посылок, у которых в начале или в конце трек-номера больше одного пробела
DELETE FROM New_table
WHERE track_number ~ '^ {2,}'
   OR track_number ~ ' {2,}$';


-- 7. Групповой запрос: количество различных видов упаковки для конвертов, бандеролей и посылок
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
