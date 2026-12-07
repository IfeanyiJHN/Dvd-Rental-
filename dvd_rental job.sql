
-- 1 Find all rented films
SELECT
    f.film_id,
    f.title,
    COUNT(r.rental_id) AS total_rentals
FROM film AS f
INNER JOIN inventory AS i
    ON f.film_id = i.film_id
INNER JOIN rental AS r
    ON i.inventory_id = r.inventory_id
GROUP BY
    f.film_id,
    f.title
ORDER BY total_rentals DESC;
-- ----------------------------- --------------------------------
-- Reconcile rentals against payments
SELECT
    COUNT(DISTINCT r.rental_id) AS Total_Rentals,
    COUNT(DISTINCT p.rental_id) AS Rentals_With_Payment,
    COUNT(DISTINCT CASE
        WHEN p.rental_id IS NULL
        THEN r.rental_id
    END) AS Rentals_Without_Payment,
    COUNT(DISTINCT CASE
        WHEN p.rental_id IS NOT NULL
        THEN r.rental_id
    END) AS Paid_Rentals,
    COUNT(p.payment_id) AS Total_Payment_Records,
    SUM(p.amount) AS Total_Revenue
FROM rental r
LEFT JOIN payment p
    ON r.rental_id = p.rental_id;
    
    -- ------------------------------------------------ ----------------
    -- Identify rentals without payment records
    SELECT
    r.rental_id,
    r.customer_id,
    r.inventory_id,
    r.rental_date,
    r.return_date
FROM rental r
LEFT JOIN payment p
    ON r.rental_id = p.rental_id
WHERE p.rental_id IS NULL;

-- ---------------------------------------------
-- Identify payments without matching rentals
SELECT
    p.payment_id,
    p.rental_id,
    p.customer_id,
    p.amount,
    p.payment_date
FROM payment p
LEFT JOIN rental r
    ON p.rental_id = r.rental_id
WHERE r.rental_id IS NULL;

-- --------------------------------------- -- --------------
-- Final comparison: Rental vs Payment
SELECT
    'Rental Table' AS Data_Source,
    COUNT(rental_id) AS Total_Records
FROM rental
UNION ALL
SELECT
    'Payment Table' AS Data_Source,
    COUNT(payment_id) AS Total_Records
FROM payment;

    -- -------------------- ---------------------- ---------
    -- n02 Films with No Physical Copies
    SELECT
    f.film_id,
    f.title,
    f.rating,
    f.rental_rate,
    f.replacement_cost
FROM film AS f
LEFT JOIN inventory AS i
    ON f.film_id = i.film_id
WHERE i.inventory_id IS NULL
ORDER BY f.title;
-- Explanation (Simple English)
-- SELECT: Displays the film details.
-- FROM film: Starts with all films in the database.
-- LEFT JOIN inventory: Checks whether each film has a physical copy.
-- ON f.film_id = i.film_id: Matches films with their inventory records.
-- WHERE i.inventory_id IS NULL: Returns films without any physical copies.
-- ORDER BY f.title: Arranges the results alphabetically.

-- Alternative: Count the films with no physical copies
SELECT
    COUNT(*) AS films_without_physical_copies
FROM film AS f
WHERE NOT EXISTS (
    SELECT 1
    FROM inventory AS i
    WHERE i.film_id = f.film_id
);

-- No 3 Attribute rentals to the Inventory Store
SELECT
    i.store_id,
    COUNT(r.rental_id) AS total_rentals
FROM rental AS r
INNER JOIN inventory AS i
    ON r.inventory_id = i.inventory_id
GROUP BY
    i.store_id
ORDER BY
    total_rentals DESC;

-- Attribute rentals to the Staff Store
SELECT
    s.store_id,
    COUNT(r.rental_id) AS total_rentals
FROM rental AS r
INNER JOIN staff AS s
    ON r.staff_id = s.staff_id
GROUP BY
    s.store_id
ORDER BY
    total_rentals DESC;
-- Attribute rentals to the Customer's Registered Store
SELECT
    c.store_id,
    COUNT(r.rental_id) AS total_rentals
FROM rental AS r
INNER JOIN customer AS c
    ON r.customer_id = c.customer_id
GROUP BY
    c.store_id
ORDER BY
    total_rentals DESC;
    
-- Compare all three attribution methods
SELECT
    i.store_id AS inventory_store,
    s.store_id AS staff_store,
    c.store_id AS customer_store,
    COUNT(r.rental_id) AS total_rentals
FROM rental AS r
INNER JOIN inventory AS i
    ON r.inventory_id = i.inventory_id
INNER JOIN staff AS s
    ON r.staff_id = s.staff_id
INNER JOIN customer AS c
    ON r.customer_id = c.customer_id
GROUP BY
    i.store_id,
    s.store_id,
    c.store_id
ORDER BY
    total_rentals DESC;
    
-- Calculate estimated profit for the entire business
SELECT
    SUM(p.amount) AS total_revenue,
    (SELECT SUM(replacement_cost)
        FROM inventory AS i
        INNER JOIN film AS f
            ON i.film_id = f.film_id) AS total_replacement_cost,
    SUM(p.amount) -
    (SELECT SUM(replacement_cost)
        FROM inventory AS i
        INNER JOIN film AS f
            ON i.film_id = f.film_id) AS estimated_profit
FROM payment AS p;

-- Limitations of this profit measure
-- ou should clearly state these limitations in your project:
-- 1. Missing operating expenses: The database does not provide salaries, electricity bills, rent or maintenance costs.
-- 2. Replacement cost is not rental expense: The replacement cost represents the estimated cost of replacing a film, not the amount spent every time the film is rented.
-- 3. Revenue is not profit: The payment amount represents money received from customers, not the money remaining after expenses.
-- 4. Missing depreciation information: The database does not show how the value of film inventory changes over time.
-- 5. Missing other business expenses: Additional expenses may affect the actual financial performance of each store.