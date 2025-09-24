-- 1
SELECT s.customer_id, SUM(price) AS total
FROM sales s 
JOIN menu m ON s.product_id = m.product_id
GROUP BY customer_id;

-- 2
SELECT customer_id, COUNT(DISTINCT order_date) AS total 
FROM sales
GROUP BY customer_id;

-- 3
SELECT s.customer_id, m.product_name
FROM sales s
JOIN menu m ON s.product_id = m.product_id
JOIN (
    SELECT customer_id, MIN(order_date) AS primera_fecha
    FROM sales
    GROUP BY customer_id
) primera_compra
ON s.customer_id = primera_compra.customer_id
AND s.order_date = primera_compra.primera_fecha;

-- 4
SELECT m.product_name, COUNT(s.product_id) AS total_compras
FROM sales s
JOIN menu m ON s.product_id = m.product_id
GROUP BY m.product_name
ORDER BY total_compras DESC
LIMIT 1;
WITH producto_mas_comprado AS (
    SELECT 
        s.product_id,
        COUNT(*) AS total_compras
    FROM sales s
    GROUP BY s.product_id
    ORDER BY total_compras DESC
    LIMIT 1
)
SELECT s.customer_id, m.product_name, COUNT(*) AS veces_comprado
FROM sales s
JOIN producto_mas_comprado pmc ON s.product_id = pmc.product_id
JOIN menu m ON s.product_id = m.product_id
GROUP BY s.customer_id, m.product_name
ORDER BY veces_comprado DESC;

-- 5
WITH compras_por_cliente_producto AS (
    SELECT 
        s.customer_id,
        s.product_id,
        COUNT(*) AS veces_comprado
    FROM sales s
    GROUP BY s.customer_id, s.product_id
),
ranked_compras AS (
    SELECT
        c.customer_id,
        c.product_id,
        c.veces_comprado,
        ROW_NUMBER() OVER (PARTITION BY c.customer_id ORDER BY c.veces_comprado DESC, c.product_id ASC) AS rn
    FROM compras_por_cliente_producto c
)
SELECT
    r.customer_id,
    m.product_name,
    r.veces_comprado
FROM ranked_compras r
JOIN menu m ON r.product_id = m.product_id
WHERE r.rn = 1
ORDER BY r.customer_id;

-- 6
SELECT mb.customer_id, m.product_name, s.order_date
FROM members mb
LEFT JOIN sales s ON mb.customer_id = s.customer_id AND s.order_date >= mb.join_date
LEFT JOIN menu m ON s.product_id = m.product_id
WHERE s.order_date = (
    SELECT MIN(s2.order_date)
    FROM sales s2
    WHERE s2.customer_id = mb.customer_id
	AND s2.order_date >= mb.join_date
)
ORDER BY mb.customer_id;

-- 7
SELECT s.customer_id, m.product_name, s.order_date
FROM sales s
JOIN members mb ON s.customer_id = mb.customer_id
JOIN menu m ON s.product_id = m.product_id
WHERE s.order_date < mb.join_date
AND s.order_date = (
    SELECT MAX(s2.order_date)
    FROM sales s2
    WHERE s2.customer_id = s.customer_id
      AND s2.order_date < mb.join_date
)
ORDER BY s.customer_id;

-- 8
SELECT 
    mb.customer_id,
    COUNT(s.product_id) AS total_articulos,
    COALESCE(SUM(m.price), 0) AS total_gastado
FROM members mb
LEFT JOIN sales s ON mb.customer_id = s.customer_id AND s.order_date < mb.join_date
LEFT JOIN menu m ON s.product_id = m.product_id
GROUP BY mb.customer_id
ORDER BY mb.customer_id;

-- 9
SELECT mb.customer_id,
    SUM(
        CASE 
            WHEN m.product_id = 1 THEN m.price * 10 * 2  -- sushi 2x
            ELSE m.price * 10
        END
    ) AS puntos_totales
FROM members mb
JOIN sales s ON mb.customer_id = s.customer_id AND s.order_date >= mb.join_date
JOIN menu m ON s.product_id = m.product_id
GROUP BY mb.customer_id
ORDER BY mb.customer_id;

-- 10
SELECT
    mb.customer_id,
    SUM(
        CASE
            WHEN s.order_date BETWEEN mb.join_date AND DATE_ADD(mb.join_date, INTERVAL 6 DAY)
                THEN m.price * 10 * 2  -- doble puntos toda la primera semana
            WHEN m.product_id = 1
                THEN m.price * 10 * 2  -- sushi fuera de la primera semana
            ELSE
                m.price * 10          -- resto de productos fuera de la primera semana
        END
    ) AS puntos_totales
FROM members mb
JOIN sales s ON mb.customer_id = s.customer_id
JOIN menu m ON s.product_id = m.product_id
WHERE mb.customer_id IN ('A', 'B')
  AND s.order_date >= mb.join_date
  AND s.order_date <= '2021-01-31'
GROUP BY mb.customer_id
ORDER BY mb.customer_id;

-- 11
SELECT mb.customer_id,
    SUM(
        CASE
            WHEN s.order_date BETWEEN mb.join_date AND DATE_ADD(mb.join_date, INTERVAL 6 DAY)
                THEN 20  -- 20 puntos fijos por cada compra en la primera semana
            WHEN m.product_id = 1
                THEN m.price * 10 * 2  -- sushi fuera de primera semana
            ELSE
                m.price * 10          -- otros productos fuera de primera semana
        END
    ) AS puntos_totales
FROM members mb
JOIN sales s ON mb.customer_id = s.customer_id
JOIN menu m ON s.product_id = m.product_id
WHERE s.order_date >= mb.join_date
  AND s.order_date <= '2021-01-31'
GROUP BY mb.customer_id
ORDER BY mb.customer_id;

