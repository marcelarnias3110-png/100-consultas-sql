use sakila;
select first_name, last_name, amount from customer join payment using (customer_id) where first_name =
(select first_name from customer where first_name = 'MARY' );

-- peliculas mas caras que el promedio
select * from film where rental_rate > (select avg(rental_rate) from film);


-- Películas de la categoría Horror
SELECT title
FROM film
WHERE film_id IN (
 SELECT film_id
 FROM film_category
 WHERE category_id = (
 SELECT category_id
 FROM category
 WHERE name = 'Horror'
 )
);


-- IN Y NOT IN

/*Ejercicio 1: Clientes que han alquilado películas de la categoría Action
Objetivo: obtener el nombre, apellido y correo electrónico de los clientes
 que hayan alquilado al menos una película perteneciente a la categoría Action.*/

SELECT 
    customer_id, first_name, last_name, email
FROM
    customer
WHERE
    customer_id IN (SELECT 
             customer_id,inventory_id
        FROM
            rental 
            where );
           
           
           
           
           
           
           SELECT
    customer_id,
    first_name,
    last_name,
    email
FROM customer
WHERE customer_id IN (
    SELECT customer_id
    FROM rental
    WHERE inventory_id IN (
        SELECT inventory_id
        FROM inventory
        WHERE film_id IN (
            SELECT film_id
            FROM film_category
            WHERE category_id IN (
                SELECT category_id
                FROM category
                WHERE name = 'Action'
            )
        )
    )
)
ORDER BY last_name, first_name;





/*Clientes que han alquilado películas de la categoría Comedy.

Tu objetivo es obtener:
- customer_id
- first_name
- last_name
- email
Condiciones:
1. Utiliza exclusivamente la tabla customer en la consulta principal.
2. Utiliza subconsultas con IN.
3. No utilices JOIN.
4. No muestres clientes repetidos.
5. Ordena por apellido de forma ascendente.
Tablas que puedes necesitar:
- customer
- rental
- inventory
- film_category
- category*/

select  customer_id
, first_name
, last_name
, email
from customer 
where customer_id in (select customer_id from rental where inventory_id in
 (select inventory_id from inventory where film_id in 
 (select film_id from film_category where category_id in
 (select category_id from category where name = 'comedy'
) ))) order by first_name, last_name ;




-- ANY Y SOME


-- Más larga que al menos una película NC-17
SELECT title, length
FROM film
WHERE length > ANY (
 SELECT length
 FROM film
 WHERE rating = 'NC-17'
);






/*Ejercicio: Películas más largas que alguna película PG
Dificultad media
Objetivo: obtener las películas de Sakila cuya duración sea superior a la duración de al menos una película con clasificación PG.

Debes mostrar:
- film_id
- title
- length
- rating
Condiciones:
1. Utiliza la tabla film.
2. Utiliza una subconsulta con ANY.
3. No utilices JOIN.
4. Ordena por duración de mayor a menor.*/


SELECT 
    film_id, title, length, rating
FROM
    film
WHERE
    length > ANY (SELECT 
            length
        FROM
            film
        WHERE
            rating = 'PG');



/*Siguiente reto: un poco más difícil
Dificultad media-alta
Título: Películas más largas que todas las películas PG.

Quiero que obtengas:
- film_id
- title
- length
- rating
Condiciones:
1. Utiliza la tabla film.
2. Utiliza una subconsulta.
3. Utiliza el operador ALL.
4. No utilices JOIN.
5. Ordena por duración descendente.
Pista: cambia la lógica del ejercicio anterior. Ahora la película tiene que superar todas las duraciones devueltas por la subconsulta.*/





SELECT 
    film_id, title, length, rating
FROM
    film
WHERE
    length > ALL (SELECT 
            length
        FROM
            film
            where rating = 'pg'
        ORDER BY length DESC);



-- exist y not exist




SELECT 
    film_id
FROM
    film f
WHERE
   EXISTS( SELECT 
            1
        FROM
            film_category fc
            where f.film_id = fc.film_id);
            
            
            
            SELECT 
    film_id
FROM
    film
WHERE
    NOT EXISTS( SELECT 
            film_id
        FROM
            film_category);
            
            
            
            
            select category_id from category c where not exists (select 1 from film_category fc where c.category_id = fc.category_id );
            
            
            
            
            
/*Obtén los clientes residentes en países donde exista al menos un cliente registrado cuyo
importe total pagado sea igual o superior a 200. Ese cliente de referencia puede ser
el propio cliente mostrado y puede estar activo o inactivo. Su total incluye todos sus
pagos, también los que no tienen alquiler asociado. La residencia se determina mediante 
customer.address_id, address.city_id y city.country_id. Muestra customer_id,
first_name, last_name y country, una sola vez por cliente, aunque en su país existan varios
clientes que alcancen 200. El cliente mostrado no necesita tener pagos ni alquileres.
Excluye a quienes no tengan un país identificable. Ordena por country y customer_id.*/

SELECT 
    c.customer_id, 
    c.first_name, 
    c.last_name, 
    co.country
FROM
    customer AS c
        JOIN
    address AS a ON c.address_id = a.address_id
        JOIN
    city AS ci ON ci.city_id = a.city_id
        JOIN
    country AS co ON co.country_id = ci.country_id 
    where exists (select 1 from  customer AS c2
        JOIN
    address AS a2 ON c2.address_id = a2.address_id
        JOIN
    city AS ci2 ON ci2.city_id = a2.city_id
        JOIN
    country AS co2 ON co2.country_id = ci2.country_id
         JOIN payment AS p2
        ON p2.customer_id = c2.customer_id
     WHERE ci2.country_id = co.country_id
    GROUP BY c2.customer_id
    HAVING SUM(p2.amount) >= 200)
    group by co.country, c.customer_id;
    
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



