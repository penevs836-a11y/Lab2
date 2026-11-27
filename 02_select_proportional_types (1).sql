SELECT *
FROM Types_of_correspondence
WHERE (min_length + max_length) / (min_width + max_width)
    = (min_width + max_width) / (min_height + max_height);
