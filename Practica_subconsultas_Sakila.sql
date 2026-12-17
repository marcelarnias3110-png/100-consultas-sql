
USE sakila;


-- EJERCICIO 1
-- Obtén los clientes residentes en países donde exista al menos un cliente
-- registrado cuyo importe total pagado sea igual o superior a 200. Ese
-- cliente de referencia puede ser el propio cliente mostrado y puede estar
-- activo o inactivo. Su total incluye todos sus pagos, también los que no
-- tienen alquiler asociado. La residencia se determina mediante
-- customer.address_id, address.city_id y city.country_id. Muestra
-- customer_id, first_name, last_name y country, una sola vez por cliente,
-- aunque en su país existan varios clientes que alcancen 200. El cliente
-- mostrado no necesita tener pagos ni alquileres. Excluye a quienes no
-- tengan un país identificable. Ordena por country y customer_id.


SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    co.country
FROM customer AS c
JOIN address AS a
    ON a.address_id = c.address_id
JOIN city AS ci
    ON ci.city_id = a.city_id
JOIN country AS co
    ON co.country_id = ci.country_id
WHERE EXISTS (
    SELECT 1
    FROM customer AS c2
    JOIN address AS a2
        ON a2.address_id = c2.address_id
    JOIN city AS ci2
        ON ci2.city_id = a2.city_id
    JOIN payment AS p2
        ON p2.customer_id = c2.customer_id
    WHERE ci2.country_id = co.country_id
    GROUP BY c2.customer_id
    HAVING SUM(p2.amount) >= 200
)
ORDER BY co.country, c.customer_id;






-- EJERCICIO 3
-- Construye la distribución de copias físicas según su número de
-- alquileres. Muestra numero_alquileres y numero_copias, con una fila por
-- cada cantidad que tenga al menos una copia. Incluye todas las filas de
-- inventory, asignando cero a las copias nunca alquiladas. Cada rental_id
-- cuenta una vez, esté devuelto o pendiente. Si el inventario está vacío,
-- el resultado estará vacío. Ordena por numero_alquileres ascendente.


SELECT
    alquileres_por_copia.numero_alquileres,
    COUNT(*) AS numero_copias
FROM (
    SELECT
        i.inventory_id,
        COUNT(r.rental_id) AS numero_alquileres
    FROM inventory AS i
    LEFT JOIN rental AS r
        ON r.inventory_id = i.inventory_id
    GROUP BY i.inventory_id
) AS alquileres_por_copia
GROUP BY alquileres_por_copia.numero_alquileres
ORDER BY alquileres_por_copia.numero_alquileres ASC;






-- EJERCICIO 5
-- Obtén los clientes que hayan realizado al menos un pago cuyo amount sea
-- igual al mayor importe de pago individual registrado en todo el sistema.
-- Para cada uno muestra customer_id, first_name, last_name y total_pagado,
-- que debe sumar todos sus pagos, no solo los de importe máximo, incluidos
-- los que no tienen alquiler asociado. Incluye todos los clientes empatados
-- en haber abonado ese importe máximo, una vez por cliente. Si no hay pagos,
-- el resultado estará vacío. Ordena por total_pagado descendente y
-- customer_id ascendente.


SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    (
        SELECT SUM(p2.amount)
        FROM payment AS p2
        WHERE p2.customer_id = c.customer_id
    ) AS total_pagado
FROM customer AS c
WHERE EXISTS (
    SELECT 1
    FROM payment AS p
    WHERE p.customer_id = c.customer_id
      AND p.amount = (SELECT MAX(amount) FROM payment)
)
ORDER BY total_pagado DESC, c.customer_id ASC;





-- EJERCICIO 7
-- Obtén los alquileres cuya película tenga una duración estrictamente
-- superior a la duración media de los títulos distintos que ha alquilado el
-- cliente de ese alquiler. La referencia incluye todo el historial del
-- cliente, tanto anterior como posterior al alquiler examinado; el propio
-- título participa una vez. Cada película de referencia cuenta una sola vez
-- aunque se haya alquilado repetidamente o en varias tiendas. Ignora las
-- duraciones nulas al calcular la media y excluye alquileres de películas
-- con duración nula; si no hay ninguna duración conocida de referencia, no
-- se cumple la comparación. Considera alquileres devueltos o pendientes.
-- Muestra rental_id, customer_id, film_id, title y length, una fila por
-- alquiler. Ordena por customer_id y rental_id.


SELECT
    r.rental_id,
    r.customer_id,
    f.film_id,
    f.title,
    f.length
FROM rental AS r
JOIN inventory AS i
    ON i.inventory_id = r.inventory_id
JOIN film AS f
    ON f.film_id = i.film_id
WHERE f.length IS NOT NULL
  AND f.length > (
      SELECT AVG(f2.length)
      FROM film AS f2
      WHERE f2.length IS NOT NULL
        AND EXISTS (
            SELECT 1
            FROM rental AS r2
            JOIN inventory AS i2
                ON i2.inventory_id = r2.inventory_id
            WHERE r2.customer_id = r.customer_id
              AND i2.film_id = f2.film_id
        )
  )
ORDER BY r.customer_id, r.rental_id;


