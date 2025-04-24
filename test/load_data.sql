CREATE TABLE IF NOT EXISTS raw_data ("date" date, expenses decimal(10, 2),
                                                           "type" varchar(10));

TRUNCATE TABLE raw_data;


DROP TABLE IF EXISTS dbdd;


INSERT INTO raw_data
VALUES ('2022-01-01', 143.5, 'Present'),
       ('2022-01-01', 25, 'Clothes'),
       ('2022-01-01', 25, 'Gaming'),
       ('2022-01-01', 24, 'Clothes'),
       ('2022-01-02', 3.75, 'Coffee'),
       ('2022-01-03', 30, 'Revolut'),
       ('2022-01-03', 40, 'Revolut'),
       ('2022-01-03', 3, 'AppStore'),
       ('2022-01-03', 35, 'Supermarket'),
       ('2022-01-03', 11, 'Taxes'),
       ('2022-01-05', 33, 'Plants'),
       ('2022-01-08', 22, 'Taxes');


CREATE TABLE dbdd AS
SELECT *,
       extract('day'
               FROM "date") AS "day",
       extract('year'
               FROM "date") AS "year"
FROM raw_data ;

-- COALESCE

SELECT *,
       extract('day'
               FROM "date") AS "day",
       extract('year'
               FROM "date") AS "year"
FROM raw_data;

WITH ds AS
  (SELECT date, sum(expenses) AS expenses
   FROM dbdd
   GROUP BY 1),
     c AS
  (SELECT *
   FROM calendar
   WHERE "date" < '2022-02-01'::date),
     fs AS
  (SELECT c."date",
          coalesce(ds.expenses, 0) AS expenses
   FROM c
   LEFT JOIN ds USING("date"))
SELECT *,
       coalesce(fs.expenses - lag(fs.expenses) OVER (
                                                     ORDER BY "date"), 0) AS "delta"
FROM fs;

-- Rank vs Dense Rank vs Row Number
WITH ds AS
  (SELECT "type", sum(expenses) AS expenses
   FROM dbdd
   GROUP BY 1)
SELECT ds.*,
   row_number() OVER (ORDER BY expenses DESC),
   rank() OVER (ORDER BY expenses),
   dense_rank() OVER (ORDER BY expenses)
FROM ds;

-- Calculating Running Totals
SELECT "date", expenses, sum(expenses) OVER (ORDER BY "date") AS acc_expenses FROM dbdd;
