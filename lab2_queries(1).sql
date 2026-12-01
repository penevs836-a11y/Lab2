/* ======================================================================
   Лабораторная работа №2. Создание запросов (PostgreSQL)
   Вариант 25. База данных: Post_Office_25

   Таблицы:
     Types_of_correspondence - виды корреспонденции
        (type_id, type_name, packaging, min_weight, max_weight,
         min_length, max_length, min_width, max_width,
         min_height, max_height, ...)
     Correspondence - отправления
        (track_number, type_id, weight, length, width, height,
         sender_id, ...)

   КАК ЗАПУСКАТЬ:
     Выполняйте запросы строго по порядку, каждый отдельно:
     выделите нужный блок мышкой и нажмите F5 (или кнопку ▶).
     pgAdmin показывает результат только последнего запроса
     из выделенного, а сообщения (INSERT 0 N, UPDATE N, DELETE N)
     смотрите на вкладке Messages.

   ВАЖНО:
     - Запрос 3 пересоздаёт New_table. После запросов 4-6 его
       повторно НЕ запускать, иначе изменения пропадут.
     - Запрос 5 (UPDATE) выполнять один раз: при повторе размеры
       вырастут ещё на 1 см.

   ИСПОЛЬЗОВАННЫЕ ВСТРОЕННЫЕ ФУНКЦИИ И ОПЕРАТОРЫ:
     ABS(x)            - модуль числа (запрос 2)
     TRUNC(x)          - отбрасывает дробную часть числа (запрос 5)
     ILIKE             - сравнение с шаблоном без учёта регистра
                         (запросы 1, 3, 5, 7)
     BETWEEN           - проверка попадания значения в диапазон (запрос 4)
     ~ (регулярное выражение) - поиск по шаблону (запрос 6)
     CASE ... END      - условное выражение (запрос 7)

   ИСПОЛЬЗОВАННЫЕ АГРЕГАТНЫЕ ФУНКЦИИ:
     COUNT(DISTINCT x) - количество различных значений в группе (запрос 7)
   ====================================================================== */


/* ----------------------------------------------------------------------
   ПОДГОТОВКА ТЕСТОВЫХ ДАННЫХ (выполнить один раз перед запросами)
   Нужна отправка с размерами вне допустимого диапазона вида,
   чтобы запрос 4 было на чём показать.
   В Correspondence есть обязательные столбцы (sender_id и др.),
   поэтому строка копируется из существующей и меняются только
   нужные поля.
   ---------------------------------------------------------------------- */
DROP TABLE IF EXISTS tmp_row;

CREATE TEMP TABLE tmp_row AS
SELECT * FROM Correspondence WHERE track_number = 'RU100000001';

UPDATE tmp_row
SET track_number = 'RU100000099',
    type_id      = 3,        -- вид «Посылка»
    weight       = 2.50,
    length       = 999,      -- заведомо больше max_length
    width        = 999,
    height       = 999;

INSERT INTO Correspondence
SELECT * FROM tmp_row
WHERE NOT EXISTS (
    SELECT 1 FROM Correspondence WHERE track_number = 'RU100000099'
);

-- если такая строка уже была, просто делаем размеры заведомо большими
UPDATE Correspondence
SET length = 999, width = 999, height = 999
WHERE track_number = 'RU100000099';


/* ----------------------------------------------------------------------
   ЗАПРОС 1 (выборка)
   Вывести трек-номера для всей корреспонденции, отправленной в конвертах.
   «Конверт» - это значение в столбце packaging (Конверт, Защитный
   конверт, Папка-конверт), поэтому фильтр по нему, а не по type_name.
   ---------------------------------------------------------------------- */
SELECT c.track_number
FROM Correspondence c
JOIN Types_of_correspondence t ON t.type_id = c.type_id
WHERE t.packaging ILIKE '%конверт%';


/* ----------------------------------------------------------------------
   ЗАПРОС 2 (выборка)
   Вывести виды корреспонденции, для которых средние значения длины,
   ширины и высоты являются пропорциональными.
   Пропорциональность понимается как L/W = W/H, то есть соседние
   отношения средних значений равны (с допуском 0.01).
   Среднее = (min + max) / 2.0 (2.0, чтобы деление было не целочисленным).
   ---------------------------------------------------------------------- */
SELECT t.type_name
FROM Types_of_correspondence t
WHERE ABS(
        ((t.min_length + t.max_length) / 2.0) / ((t.min_width  + t.max_width)  / 2.0)
      - ((t.min_width  + t.max_width)  / 2.0) / ((t.min_height + t.max_height) / 2.0)
      ) < 0.01;


/* ----------------------------------------------------------------------
   ЗАПРОС 3 (создание таблицы из запроса)
   Создать таблицу с данными запроса 1: с указанием веса, длины,
   ширины, высоты и всей информации о видах корреспонденции.
   DROP TABLE IF EXISTS нужен, чтобы скрипт можно было перезапускать.
   ---------------------------------------------------------------------- */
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

-- проверка: должны быть отправления в конвертах
SELECT * FROM New_table ORDER BY track_number;


/* ----------------------------------------------------------------------
   ЗАПРОС 4 (INSERT ... SELECT)
   Добавить в созданную таблицу трек-номера посылок, у которых длина,
   ширина или высота выходят за допустимый диапазон своего вида.
   Условие NOT IN исключает строки, которые уже есть в New_table,
   поэтому дублей не будет.
   ---------------------------------------------------------------------- */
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

-- проверка: должны добавиться новые строки (в том числе RU100000099)
SELECT * FROM New_table ORDER BY track_number;


/* ----------------------------------------------------------------------
   ЗАПРОС 5 (UPDATE)
   В созданной таблице для всех посылок, упакованных в конверты и
   имеющих дробный вес, увеличить все размеры на 1 см.
   Дробный вес: weight <> TRUNC(weight) (есть дробная часть).
   ВЫПОЛНЯТЬ ОДИН РАЗ.
   ---------------------------------------------------------------------- */
UPDATE New_table
SET length = length + 1,
    width  = width  + 1,
    height = height + 1
WHERE packaging ILIKE '%конверт%'
  AND weight <> TRUNC(weight);

-- проверка: у конвертов с дробным весом размеры выросли на 1
SELECT track_number, packaging, weight, length, width, height
FROM New_table
ORDER BY track_number;


/* ----------------------------------------------------------------------
   Тестовая строка для запроса 6
   Трек-номер с двумя пробелами в начале (копия существующей строки),
   чтобы было что удалять.
   ---------------------------------------------------------------------- */
INSERT INTO New_table
SELECT '  RU100000555', type_id, weight, length, width, height,
       packaging, type_name,
       min_length, max_length, min_width, max_width, min_height, max_height
FROM New_table
WHERE track_number = 'RU100000001'
  AND NOT EXISTS (SELECT 1 FROM New_table WHERE track_number = '  RU100000555');


/* ----------------------------------------------------------------------
   ЗАПРОС 6 (DELETE)
   Удалить все посылки, трек-номера которых содержат более одного
   пробела в начале или в конце номера.
   Регулярные выражения:
     '^ {2,}'  - два и более пробела в начале строки
     ' {2,}$'  - два и более пробела в конце строки
   ---------------------------------------------------------------------- */
DELETE FROM New_table
WHERE track_number ~ '^ {2,}'
   OR track_number ~ ' {2,}$';

-- проверка: строки с пробелами в номере исчезли
SELECT * FROM New_table ORDER BY track_number;


/* ----------------------------------------------------------------------
   ЗАПРОС 7 (групповой запрос)
   Посчитать, сколько различных видов упаковки использовалось для
   конвертов, бандеролей и посылок.
   Корреспонденция делится на три категории (CASE), и для каждой
   считается число различных значений упаковки: COUNT(DISTINCT ...).
   ---------------------------------------------------------------------- */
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
