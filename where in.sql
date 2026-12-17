use sakila;
select customer_id from customer where customer_id in ('1,3,5');


/*Objetivo: obtener todas las películas que pertenecen a la categoría Action.

Quiero que muestres:
- film_id
- title
- description
- rating
Condiciones:
1. Utiliza WHERE IN.
2. Utiliza subconsultas.
3. No utilices JOIN.
4. Ordena los resultados alfabéticamente por título.
Tablas que necesitas:
- film
- film_category
- category*/


SELECT 
    film_id, title, description, rating
FROM
    film
WHERE
    film_id IN (SELECT 
            film_id
        FROM
            film_category
        WHERE
            category_id IN (SELECT 
                    category_id
                FROM
                    category where name = 'action'));