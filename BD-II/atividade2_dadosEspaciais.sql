/* ATIVIDADE
Gerar a mail list com nome e email dos 100 clientes mais proximos
de cada loja, sem repetir cliente em mais de uma lista.

Altere o valor de @loja_desejada para 1 ou 2 antes de executar.
*/

SET @loja_desejada = 1;

WITH distancias AS (
    SELECT
        s.store_id,
        c.customer_id,
        CONCAT(c.first_name, ' ', c.last_name) AS nome,
        c.email,
        ST_Distance(ac.location, al.location) AS distancia
    FROM store AS s
    JOIN address AS al
        ON al.address_id = s.address_id
    JOIN customer AS c
        ON 1 = 1
    JOIN address AS ac
        ON ac.address_id = c.address_id
),
cliente_loja_unica AS (
    SELECT
        store_id,
        customer_id,
        nome,
        email,
        distancia,
        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY distancia, store_id
        ) AS rn_cliente
    FROM distancias
),
top_100_por_loja AS (
    SELECT
        store_id,
        customer_id,
        nome,
        email,
        ROW_NUMBER() OVER (
            PARTITION BY store_id
            ORDER BY distancia, customer_id
        ) AS rn_loja
    FROM cliente_loja_unica
    WHERE rn_cliente = 1
)
SELECT
    nome,
    email
FROM top_100_por_loja
WHERE store_id = @loja_desejada
  AND rn_loja <= 100
ORDER BY nome;
