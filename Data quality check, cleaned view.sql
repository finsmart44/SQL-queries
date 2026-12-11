--Data quality check
--transaction ID Needs to be unique and 11 letters in length
SELECT transaction_ID
FROM sales
GROUP BY transaction_ID
HAVING COUNT(transaction_ID)>1 OR LENGTH(transaction_ID)!=11;

--item Non-valid names need to be shown as 'UNKNOWN'

SELECT item
FROM sales
WHERE item IN ('MISSING', 'NULL', 'UNKNOWN', 'ERROR')OR item IS NULL;

--quantity Needs to be a whole number
SELECT Quantity 
FROM sales
WHERE Quantity != CAST(Quantity AS INTEGER);

--unit_price Needs to be a decimal number
SELECT unit_price
FROM sales
WHERE unit_price != CAST(unit_price AS DECIMAL) OR unit_price IS NULL;

--total_spent Needs to be multiplication of quantity and unit_price
SELECT total_spent
FROM sales
WHERE total_spent !=(Quantity*unit_price);

--payment_method Non-valid values need to be shown as 'UNKNOWN'

SELECT payment_method
FROM sales
WHERE payment_method IN ('MISSING', 'NULL', 'UNKNOWN', 'ERROR') OR payment_method IS NULL;

--location Non-valid values need to be shown as 'UNKNOWN'

SELECT location
FROM sales
WHERE location IN('MISSING', 'NULL', 'UNKNOWN', 'ERROR') OR location IS NULL;

--transaction_date Needs to be a valid date

SELECT transaction_date
FROM sales
WHERE date(transaction_date) IS NULL;

--drop view to check creation 
DROP VIEW IF EXISTS sales_cleaned;

---Create clean view 'sales_cleaned'

CREATE VIEW sales_cleaned
AS
SELECT 
transaction_id,
--map as unknown
	CASE WHEN item  NOT IN ('MISSING', 'NULL', 'UNKNOWN', 'ERROR')OR item IS NOT NULL THEN item else 'UNKNOWN' END AS item,
	--map as unknown
	CASE WHEN payment_method  NOT IN('MISSING', 'NULL', 'UNKNOWN', 'ERROR')OR payment_method IS NOT NULL THEN payment_method else 'UNKNOWN' END AS payment_method,
	CASE WHEN location  NOT IN('MISSING', 'NULL', 'UNKNOWN', 'ERROR') OR location IS NOT NULL THEN location ELSE 'UNKNOWN' END AS location,
	--Create a new field which calculates quantity * unit_price for rows with valid quantity and unit_price
	quantity * unit_price AS total_calc_spent,
	Quantity ,
	unit_price
FROM Sales
--remove rows	
WHERE Quantity  = CAST(Quantity AS INTEGER)
AND unit_price = CAST(unit_price AS DECIMAL) AND unit_price IS NOT NULL
AND  date(transaction_date) IS NOT NULL AND DATE(transaction_date) < DATE('NOW');

--Analysing whether quantity bought depends from product price
--The result show that our cafe's pricing does not affect the quantity purchased.

SELECT Quantity,
	ROUND(AVG(unit_price),2) 
FROM sales_cleaned
GROUP BY quantity
ORDER BY Quantity;


