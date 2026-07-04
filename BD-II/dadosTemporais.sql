/* ATIVIDADE - DADOS TEMPORAIS
Script em formato simples para facilitar a execucao no phpMyAdmin/MySQL.

Entrega:
- lista com 20 registros aleatorios
- relatorio 1: maiores de 60 anos por sexo
- relatorio 2: mes com mais aniversariantes
- relatorio 3: sobrenome mais repetido
- relatorio 4: ano de nascimento da pessoa mais velha
*/

DROP FUNCTION IF EXISTS numero_aleatorio;

CREATE FUNCTION numero_aleatorio(minimo INT, maximo INT)
RETURNS INT
NOT DETERMINISTIC
RETURN FLOOR(RAND() * (maximo - minimo + 1)) + minimo;

DROP TABLE IF EXISTS lista_temporal_teste;

CREATE TABLE lista_temporal_teste (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome_completo VARCHAR(120) NOT NULL,
    sexo VARCHAR(10) NOT NULL,
    data_nascimento DATE NOT NULL,
    idade INT NOT NULL
);

INSERT INTO lista_temporal_teste (nome_completo, sexo, data_nascimento, idade)
WITH RECURSIVE sequencia AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1
    FROM sequencia
    WHERE n < 20
),
base AS (
    SELECT
        n,
        CASE numero_aleatorio(0, 1)
            WHEN 0 THEN 'Feminino'
            ELSE 'Masculino'
        END AS sexo,
        numero_aleatorio(1, 10) AS nome_idx,
        numero_aleatorio(1, 12) AS sobrenome_idx,
        DATE_ADD(
            '1931-01-01',
            INTERVAL numero_aleatorio(0, DATEDIFF(CURDATE(), '1931-01-01')) DAY
        ) AS data_nascimento
    FROM sequencia
)
SELECT
    CONCAT(
        CASE
            WHEN sexo = 'Feminino' THEN ELT(
                nome_idx,
                'Ana', 'Beatriz', 'Carla', 'Daniela', 'Eduarda',
                'Fernanda', 'Gabriela', 'Helena', 'Juliana', 'Mariana'
            )
            ELSE ELT(
                nome_idx,
                'Andre', 'Bruno', 'Carlos', 'Diego', 'Eduardo',
                'Felipe', 'Gustavo', 'Henrique', 'Joao', 'Marcos'
            )
        END,
        ' ',
        ELT(
            sobrenome_idx,
            'Silva', 'Souza', 'Oliveira', 'Santos', 'Lima', 'Pereira',
            'Costa', 'Rodrigues', 'Almeida', 'Nascimento', 'Gomes', 'Araujo'
        )
    ) AS nome_completo,
    sexo,
    data_nascimento,
    TIMESTAMPDIFF(YEAR, data_nascimento, CURDATE()) AS idade
FROM base;

/* Lista gerada */
SELECT
    nome_completo AS Nome_Completo,
    sexo AS Sexo,
    DATE_FORMAT(data_nascimento, '%d/%m/%Y') AS Data_Nascimento,
    idade AS Idade
FROM lista_temporal_teste
ORDER BY nome_completo;

/* 1) Numero de pessoas com mais de 60 anos agrupados por sexo */
SELECT
    sexo AS Sexo,
    COUNT(*) AS Quantidade_Maiores_60
FROM lista_temporal_teste
WHERE idade > 60
GROUP BY sexo
ORDER BY sexo;

/* 2) Mes do ano com mais aniversariantes */
SELECT
    CASE mes
        WHEN 1 THEN 'Janeiro'
        WHEN 2 THEN 'Fevereiro'
        WHEN 3 THEN 'Marco'
        WHEN 4 THEN 'Abril'
        WHEN 5 THEN 'Maio'
        WHEN 6 THEN 'Junho'
        WHEN 7 THEN 'Julho'
        WHEN 8 THEN 'Agosto'
        WHEN 9 THEN 'Setembro'
        WHEN 10 THEN 'Outubro'
        WHEN 11 THEN 'Novembro'
        WHEN 12 THEN 'Dezembro'
    END AS Mes_Com_Mais_Aniversariantes,
    total_aniversariantes AS Total_Aniversariantes
FROM (
    SELECT
        MONTH(data_nascimento) AS mes,
        COUNT(*) AS total_aniversariantes
    FROM lista_temporal_teste
    GROUP BY MONTH(data_nascimento)
    ORDER BY total_aniversariantes DESC, mes
    LIMIT 1
) AS resumo_mes;

/* 3) Sobrenome que mais se repetiu */
SELECT
    SUBSTRING_INDEX(nome_completo, ' ', -1) AS Sobrenome_Mais_Repetido,
    COUNT(*) AS Total_Repeticoes
FROM lista_temporal_teste
GROUP BY SUBSTRING_INDEX(nome_completo, ' ', -1)
ORDER BY Total_Repeticoes DESC, Sobrenome_Mais_Repetido
LIMIT 1;

/* 4) Ano de nascimento da pessoa mais velha */
SELECT
    YEAR(data_nascimento) AS Ano_Nascimento_Pessoa_Mais_Velha
FROM lista_temporal_teste
ORDER BY data_nascimento
LIMIT 1;


SELECT COUNT(*) FROM lista_temporal_teste;

SELECT * FROM lista_temporal_teste;

/* 1) Numero de pessoas com mais de 60 anos agrupados por sexo */
SELECT
    sexo AS Sexo,
    COUNT(*) AS Quantidade_Maiores_60
FROM lista_temporal_teste
WHERE idade > 60
GROUP BY sexo
ORDER BY sexo;

/* 2) Mes do ano com mais aniversariantes */
SELECT
    CASE mes
        WHEN 1 THEN 'Janeiro'
        WHEN 2 THEN 'Fevereiro'
        WHEN 3 THEN 'Marco'
        WHEN 4 THEN 'Abril'
        WHEN 5 THEN 'Maio'
        WHEN 6 THEN 'Junho'
        WHEN 7 THEN 'Julho'
        WHEN 8 THEN 'Agosto'
        WHEN 9 THEN 'Setembro'
        WHEN 10 THEN 'Outubro'
        WHEN 11 THEN 'Novembro'
        WHEN 12 THEN 'Dezembro'
    END AS Mes_Com_Mais_Aniversariantes,
    total_aniversariantes AS Total_Aniversariantes
FROM (
    SELECT
        MONTH(data_nascimento) AS mes,
        COUNT(*) AS total_aniversariantes
    FROM lista_temporal_teste
    GROUP BY MONTH(data_nascimento)
    ORDER BY total_aniversariantes DESC, mes
    LIMIT 1
) AS resumo_mes;

/* 3) Sobrenome que mais se repetiu */
SELECT
    SUBSTRING_INDEX(nome_completo, ' ', -1) AS Sobrenome_Mais_Repetido,
    COUNT(*) AS Total_Repeticoes
FROM lista_temporal_teste
GROUP BY SUBSTRING_INDEX(nome_completo, ' ', -1)
ORDER BY Total_Repeticoes DESC, Sobrenome_Mais_Repetido
LIMIT 1;

/* 4) Ano de nascimento da pessoa mais velha */
SELECT
    YEAR(data_nascimento) AS Ano_Nascimento_Pessoa_Mais_Velha
FROM lista_temporal_teste
ORDER BY data_nascimento
LIMIT 1;