/*ATIVIDADE UTILIZANDO O CONCEITO DE CURSORES
1) Crie a seguinte tabela:
create table cursores(codigo int not null, data datetime not null, temperatura real not null, descricao
varchar(45));]
2) Insira os seguintes registros:
insert into cursores(codigo,data,temperatura) values (1,now(),10);
insert into cursores(codigo,data,temperatura) values (2,now(),1);
insert into cursores(codigo,data,temperatura) values (3,now(),15);
insert into cursores(codigo,data,temperatura) values (4,now(),25);
insert into cursores(codigo,data,temperatura) values (5,now(),2);
insert into cursores(codigo,data,temperatura) values (6,now(),18);
insert into cursores(codigo,data,temperatura) values (7,now(),30);
insert into cursores(codigo,data,temperatura) values (8,now(),23);
insert into cursores(codigo,data,temperatura) values (9,now(),19);
insert into cursores(codigo,data,temperatura) values (10,now(),14);

3) Construa uma stored procedure utilizando o conceito de cursores que preencha o campo
descricao da tabela cursores. A regra de preenchimento é a seguinte: Se a temperatura for
menor ou igual a 10 atribua “frio”, se menor ou igual a 20 “normal”, caso contrário “quente”*/

DELIMITER $$
DROP PROCEDURE IF EXISTS sp_atualiza_descricao_temp $$
CREATE PROCEDURE sp_atualiza_descricao_temp()
BEGIN
    DECLARE controle_linhas int default 0;
    DECLARE var_codigo int;
    DECLARE var_temp real;
    DECLARE cursorDescricao CURSOR FOR SELECT codigo, temperatura FROM cursores;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET controle_linhas = 1;
    OPEN cursorDescricao;

    MeuLoop: LOOP
        FETCH cursorDescricao INTO var_codigo, var_temp;
        IF var_temp <= 10 THEN
            UPDATE cursores SET descricao = 'frio' WHERE codigo = var_codigo;
        ELSEIF var_temp <= 20 THEN
            UPDATE cursores SET descricao = 'normal' WHERE codigo = var_codigo;
        ELSE
            UPDATE cursores SET descricao = 'quente' WHERE codigo = var_codigo;
        END IF;

        IF controle_linhas = 1 THEN
            LEAVE MeuLoop;
        END IF;
    END LOOP MeuLoop;

    CLOSE cursorDescricao;

END $$
DELIMITER ;

CALL sp_atualiza_descricao_temp();

/*************************************************************************************************************/
/*ATIVIDADE: Criar uma Stored Procedure utilizando o conceito de Cursores que divida 
os Condados que possuem mais de 2.000.000 de habitantes em 2 condados. E 
atualizar a tabela de entrada conforme esta regra.*/

-- Criação da tabela
CREATE TABLE sp_condados (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    populacao INT NOT NULL
);

-- Inserção de dados
INSERT INTO sp_condados (nome, populacao) VALUES ('Kings', 2736074), ('Queens', 2405464), ('New York', 1694251), ('Suffolk', 1525920), ('Bronx', 1472654), 
('Nassau', 1395774), ('Westchester', 1004457), ('Erie', 954236);

DELIMITER $$
DROP PROCEDURE IF EXISTS sp_dividir_condados $$
CREATE PROCEDURE sp_dividir_condados()
BEGIN
    DECLARE controle_linhas int default 0;
    DECLARE var_id int;
    DECLARE var_nome VARCHAR(100);
    DECLARE var_populacao INT;
    DECLARE cursorCondados CURSOR FOR SELECT id, nome, populacao FROM sp_condados;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET controle_linhas = 1;
    OPEN cursorCondados;

    MeuLoop: LOOP
        FETCH cursorCondados INTO var_id, var_nome, var_populacao;
        IF var_populacao > 2000000 THEN
            UPDATE sp_condados SET populacao = populacao / 2 WHERE id = var_id; 
            DELETE FROM sp_condados WHERE id = var_id; -- Remove o condado original
            INSERT INTO sp_condados (nome, populacao) VALUES (CONCAT(var_nome, ' - 1'), var_populacao / 2);
            INSERT INTO sp_condados (nome, populacao) VALUES (CONCAT(var_nome, ' - 2'), var_populacao / 2);
        END IF;

        IF controle_linhas = 1 THEN
            LEAVE MeuLoop;
        END IF;
    END LOOP MeuLoop;

    CLOSE cursorCondados;

END $$
DELIMITER ;

call sp_dividir_condados();