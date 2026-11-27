UPDATE New_table
SET length = length + 1,
    width = width + 1,
    height = height + 1
WHERE packaging = 'Конверт'
  AND weight <> TRUNC(weight);
