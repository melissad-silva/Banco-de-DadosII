-- Stored Procedures para a base Sakila

-- 1) Lista dos filmes, e seus respectivos clientes, que foram devolvidos, mas não foram pagos.
DELIMITER $$

DROP PROCEDURE IF EXISTS sp_filmes_devolvidos_nao_pagos$$
CREATE PROCEDURE sp_filmes_devolvidos_nao_pagos()
BEGIN
SELECT f.titulo, c.primeiro_nome, c.ultimo_nome
    FROM aluguel a
    INNER JOIN pagamento p ON a.aluguel_id = p.aluguel_id
    INNER JOIN cliente c ON a.cliente_id = c.cliente_id
    INNER JOIN inventario i ON a.inventario_id = i.inventario_id
    INNER JOIN filme f ON i.filme_id = f.filme_id
WHERE a.data_de_devolucao IS NOT NULL AND p.valor = 0;
END$$

DELIMITER ;

CALL sp_filmes_devolvidos_nao_pagos();

-- 2) Lista de atores relacionados ao filme mais locado desde o início do banco de dados.
DELIMITER $$

DROP PROCEDURE IF EXISTS sp_atores_filme_mais_locado$$
CREATE PROCEDURE sp_atores_filme_mais_locado()
BEGIN
SELECT CONCAT(a.primeiro_nome, ' ', a.ultimo_nome) AS 'Nome dos Atores'
    FROM ator a
    INNER JOIN filme_ator fa ON a.ator_id = fa.ator_id
    INNER JOIN filme f ON fa.filme_id = f.filme_id
WHERE f.filme_id = (
    SELECT i.filme_id
    FROM aluguel al
    INNER JOIN inventario i ON al.inventario_id = i.inventario_id
    GROUP BY i.filme_id
    ORDER BY COUNT(*) DESC
    LIMIT 1
);
END$$

DELIMITER ;

CALL sp_atores_filme_mais_locado();

-- 3) Lista de clientes que não alugam filmes a mais de X meses.
DELIMITER $$
DROP PROCEDURE IF EXISTS sp_clientes_nao_alugam $$
CREATE PROCEDURE sp_clientes_nao_alugam(IN meses INT)
BEGIN
    SELECT c.primeiro_nome, c.ultimo_nome, c.email, MAX(a.data_de_aluguel) AS ultima_locacao
    FROM cliente c
    LEFT JOIN aluguel a ON c.cliente_id = a.cliente_id
    GROUP BY c.cliente_id, c.primeiro_nome, c.ultimo_nome, c.email
    HAVING TIMESTAMPDIFF(MONTH, MAX(a.data_de_aluguel), NOW()) > meses OR MAX(a.data_de_aluguel) IS NULL;
END $$
DELIMITER ;

CALL sp_clientes_nao_alugam(240);

-- 4) Quanto foi recebido em um determinado mês por categoria de filme.
DELIMITER $$
DROP PROCEDURE IF EXISTS sp_receita_mes_categoria $$
CREATE PROCEDURE sp_receita_mes_categoria(IN ano INT, IN mes INT)
BEGIN
    SELECT cat.nome AS categoria, SUM(p.valor) AS receita
    FROM pagamento p
    JOIN aluguel a ON p.aluguel_id = a.aluguel_id
    JOIN inventario i ON a.inventario_id = i.inventario_id
    JOIN filme f ON i.filme_id = f.filme_id
    JOIN filme_categoria fc ON f.filme_id = fc.filme_id
    JOIN categoria cat ON fc.categoria_id = cat.categoria_id
    WHERE YEAR(p.data_de_pagamento) = ano AND MONTH(p.data_de_pagamento) = mes
    GROUP BY cat.categoria_id, cat.nome;
END $$
DELIMITER ;

CALL sp_receita_mes_categoria(2005, 5);

-- 5) Relação de filmes onde o idioma do filme é igual ao idioma original.
DELIMITER $$
DROP PROCEDURE IF EXISTS sp_filmes_idioma_igual $$
CREATE PROCEDURE sp_filmes_idioma_igual()
BEGIN
    SELECT f.titulo, i1.nome AS idioma, i2.nome AS idioma_original
    FROM filme f
    JOIN idioma i1 ON f.idioma_id = i1.idioma_id
    LEFT JOIN idioma i2 ON f.idioma_original_id = i2.idioma_id
    WHERE f.idioma_id = f.idioma_original_id;
END $$
DELIMITER ;

CALL sp_filmes_idioma_igual();

-- 6) Qual o nome do funcionário que mais realizou locações em um determinado período.
DELIMITER $$
DROP PROCEDURE IF EXISTS sp_funcionario_mais_locacoes $$
CREATE PROCEDURE sp_funcionario_mais_locacoes(IN data_inicio DATETIME, IN data_fim DATETIME)
BEGIN
    SELECT f.primeiro_nome, f.ultimo_nome, COUNT(a.aluguel_id) AS total_locacoes
    FROM funcionario f
    JOIN aluguel a ON f.funcionario_id = a.funcionario_id
    WHERE a.data_de_aluguel BETWEEN data_inicio AND data_fim
    GROUP BY f.funcionario_id, f.primeiro_nome, f.ultimo_nome
    ORDER BY total_locacoes DESC
    LIMIT 1;
END $$
DELIMITER ;

CALL sp_funcionario_mais_locacoes('2005-05-24', '2005-05-25');

-- 7) Retorne o número de filmes disponíveis em uma determinada loja.
DELIMITER $$
DROP PROCEDURE IF EXISTS sp_filmes_disponiveis_loja $$
CREATE PROCEDURE sp_filmes_disponiveis_loja(IN loja_id INT)
BEGIN
    SELECT COUNT(*) AS filmes_disponiveis
    FROM inventario i
    WHERE i.loja_id = loja_id;
END $$
DELIMITER ;

CALL sp_filmes_disponiveis_loja(1);

-- 8) Lista de filmes e respectivos clientes que não devolveram os filmes na data prevista.
--    Assume máximo de empréstimo = max_dias (dias).
--    O resultado esperado é 14112 registros; aqui mostramos apenas o início da lista.
DELIMITER $$
DROP PROCEDURE IF EXISTS sp_filmes_atrasados $$
CREATE PROCEDURE sp_filmes_atrasados(IN max_dias INT)
BEGIN
    SELECT f.titulo, c.primeiro_nome, c.ultimo_nome, a.data_de_aluguel,
        DATE_ADD(a.data_de_aluguel, INTERVAL max_dias DAY) AS data_prevista
    FROM aluguel a
    JOIN cliente c ON a.cliente_id = c.cliente_id
    JOIN inventario i ON a.inventario_id = i.inventario_id
    JOIN filme f ON i.filme_id = f.filme_id
    WHERE a.data_de_devolucao IS NULL
    AND DATE_ADD(a.data_de_aluguel, INTERVAL max_dias DAY) < (
        SELECT MAX(data_de_aluguel) FROM aluguel
    );
END $$
DELIMITER ;

CALL sp_filmes_atrasados(2);

-- 9) Número de clientes ativos, mês a mês, desde a implantação do banco de dados.
DELIMITER $$
DROP PROCEDURE IF EXISTS sp_clientes_ativos_mes $$
CREATE PROCEDURE sp_clientes_ativos_mes()
BEGIN
    SELECT YEAR(c.data_criacao) AS ano, MONTH(c.data_criacao) AS mes, COUNT(*) AS clientes_ativos
    FROM cliente c
    WHERE c.ativo = 1
    GROUP BY YEAR(c.data_criacao), MONTH(c.data_criacao)
    ORDER BY ano, mes;
END $$
DELIMITER ;

CALL sp_clientes_ativos_mes();

-- 10) Lista de clientes que gostam de uma determinada categoria de filme.
--    Assume que gostar = alugar 3 ou mais vezes a mesma categoria.
--    Retorna email + quantidade de locações nessa categoria.
DELIMITER $$
DROP PROCEDURE IF EXISTS sp_emails_clientes_categoria $$
CREATE PROCEDURE sp_emails_clientes_categoria(IN categoria_nome VARCHAR(25))
BEGIN
    SELECT c.email, COUNT(*) AS quantidade_locacoes
    FROM cliente c
    JOIN aluguel a ON c.cliente_id = a.cliente_id
    JOIN inventario i ON a.inventario_id = i.inventario_id
    JOIN filme f ON i.filme_id = f.filme_id
    JOIN filme_categoria fc ON f.filme_id = fc.filme_id
    JOIN categoria cat ON fc.categoria_id = cat.categoria_id
    WHERE cat.nome = categoria_nome
    GROUP BY c.cliente_id, c.email
    HAVING COUNT(*) >= 3
    ORDER BY c.email;
END $$
DELIMITER ;

CALL sp_emails_clientes_categoria('Action');