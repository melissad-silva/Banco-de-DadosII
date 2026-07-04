-- Criação da tabela pessoa
CREATE TABLE transacao_pessoa (
    codigo INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(45),
    email VARCHAR(45),
    telefone VARCHAR(45)
);

-- Criação da tabela transacao_produto
CREATE TABLE transacao_produto (
    codigo INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(45),
    estoque INT,
    preco FLOAT
);

-- Criação da tabela venda
CREATE TABLE transacao_venda (
    codigo INT AUTO_INCREMENT PRIMARY KEY,
    codigo_produto INT,
    codigo_pessoa INT,
    quantidade INT,
    valor_unitario FLOAT,
    valor_total FLOAT,
    FOREIGN KEY (codigo_produto) REFERENCES transacao_produto(codigo),
    FOREIGN KEY (codigo_pessoa) REFERENCES transacao_pessoa(codigo)
);

-- Criação da tabela compra
CREATE TABLE transacao_compra (
    codigo INT AUTO_INCREMENT PRIMARY KEY,
    codigo_produto INT,
    pessoa_codigo INT,
    quantidade INT,
    valor_unitario FLOAT,
    valor_total FLOAT,
    FOREIGN KEY (codigo_produto) REFERENCES transacao_produto(codigo),
    FOREIGN KEY (pessoa_codigo) REFERENCES transacao_pessoa(codigo)
);

-- Criação da tabela historico (essencial para a procedure)
CREATE TABLE transacao_historico (
    codigo INT AUTO_INCREMENT PRIMARY KEY,
    usuario_logado VARCHAR(45),
    comando_sql TEXT,
    data_hora DATETIME
);


-- insert povoamento
INSERT INTO transacao_pessoa (nome, email, telefone) VALUES ('Admin Sistema', 'admin@ifpr.edu.br', '0000-0000');
INSERT INTO transacao_produto (nome, estoque, preco) VALUES ('Teclado Mecânico', 50, 250.00), ('Mouse Gamer', 100, 120.00);
INSERT INTO transacao_pessoa (nome, email, telefone) VALUES 
('Ana Souza', 'ana.souza@email.com', '41 99988-7766'),
('Carlos Roberto', 'carlos.beto@provedor.com', '41 3422-1010'),
('Luciana Lima', 'lu_lima@rh.com.br', '11 98765-4321');

INSERT INTO transacao_produto (nome, estoque, preco) VALUES 
('Monitor 24 Polegadas', 15, 890.00),
('Cabo HDMI 2.0', 200, 45.50),
('Cadeira Ergonômica', 8, 1200.00),
('Webcam Full HD', 25, 320.00);

-- Compra de 10 Monitores da Ana Souza (ID 2)
INSERT INTO transacao_compra (codigo_produto, pessoa_codigo, quantidade, valor_unitario, valor_total) 
VALUES (3, 2, 10, 800.00, 8000.00);

-- Compra de 50 Cabos HDMI do Carlos (ID 3)
INSERT INTO transacao_compra (codigo_produto, pessoa_codigo, quantidade, valor_unitario, valor_total) 
VALUES (4, 3, 50, 30.00, 1500.00);

-- Venda de 2 Webcams para Luciana (ID 4)
INSERT INTO transacao_venda (codigo_produto, codigo_pessoa, quantidade, valor_unitario, valor_total) 
VALUES (6, 4, 2, 320.00, 640.00);

-- Venda de 1 Monitor para Carlos (ID 3)
INSERT INTO transacao_venda (codigo_produto, codigo_pessoa, quantidade, valor_unitario, valor_total) 
VALUES (3, 3, 1, 890.00, 890.00);

CALL sp_sqlexec('INSERT INTO produto(nome, estoque, precio) VALUES (\'Monitor\', 10, 800)', @retorno);
CALL sp_sqlexec('UPDATE produto SET estoque = 9 WHERE codigo = 1', @retorno);



delimiter $$
drop procedure if exists sp_sqlexec$$
create procedure sp_sqlexec(in comando_sql text,out cod_retorno tinyint)
begin
    declare aux_str text;
    declare aux_user varchar(45);
    	
	declare exit handler for sqlexception 
    begin
        get diagnostics condition 1 @sqlstate_sp = returned_sqlstate, @error_sp = message_text;
        set cod_retorno=1;
        rollback;
    end;
	
	declare exit handler for sqlwarning
	begin
		get diagnostics condition 1
    	@sqlstate_sp = returned_sqlstate,
    	@error_sp = message_text;
		set cod_retorno=2;
		rollback;
	end;
	
	start transaction;
		set @s=comando_sql;
		prepare stmt from @s;
		execute stmt;
		deallocate prepare stmt;
		set aux_str = lower(comando_sql);
		
        insert into transacao_historico(usuario_logado, comando_sql, data_hora) 
        values (aux_user, comando_sql, now());
		set cod_retorno=0;
	commit;
end $$
delimiter ;

delimiter $$ -- Altera o delimitador padrão (;) para ($$), permitindo que o MySQL não encerre a procedure precocemente ao encontrar pontos e vírgulas internos[cite: 88].

drop procedure if exists sp_sqlexec$$ -- Remove a procedure se ela já existir para evitar erro de "já existe" ao rodar o script novamente[cite: 88].

create procedure sp_sqlexec(in comando_sql text, out cod_retorno tinyint) -- Cria a procedure recebendo o comando SQL (entrada) e preparando uma variável de status (saída)[cite: 17, 40].
begin -- Inicia o corpo lógico da procedure[cite: 40].
    declare aux_str text; -- Declara uma variável interna para manipulação de texto (não usada efetivamente no fluxo final, mas disponível)[cite: 40].
    declare aux_user varchar(45); -- Declara uma variável para armazenar o nome do usuário que está executando o comando[cite: 40].
        
    -- Tratamento de Erro Grave (SQLEXCEPTION)
    declare exit handler for sqlexception -- Define um manipulador que "pula" para cá se qualquer erro de SQL ocorrer durante a execução[cite: 60, 73].
    begin
        get diagnostics condition 1 @sqlstate_sp = returned_sqlstate, @error_sp = message_text; -- Captura o código de estado e a mensagem de erro real do MySQL para as variáveis globais[cite: 63, 76].
        set cod_retorno=1; -- Define o código de retorno como 1 para avisar o usuário que a operação falhou[cite: 76].
        rollback; -- Cancela todas as alterações feitas desde o 'start transaction' para manter a integridade dos dados.
    end;
    
    -- Tratamento de Avisos (SQLWARNING)
    declare exit handler for sqlwarning -- Define um manipulador para avisos (warnings) que não impedem a execução, mas exigem atenção[cite: 60, 73].
    begin
        get diagnostics condition 1 @sqlstate_sp = returned_sqlstate, @error_sp = message_text; -- Captura os detalhes do aviso[cite: 63, 76].
        set cod_retorno=2; -- Define o retorno como 2 para indicar que funcionou, mas com ressalvas[cite: 76].
        rollback; -- No rigor deste código, o professor optou por cancelar a operação mesmo em caso de aviso[cite: 44].
    end;
    
    start transaction; -- Inicia o bloco transacional: a partir daqui, nada é definitivo no disco até o 'commit'.
        set @s=comando_sql; -- Atribui o texto do comando recebido a uma variável de sessão (@s)[cite: 17].
        prepare stmt from @s; -- "Prepara" o comando: o MySQL analisa a sintaxe e cria um plano de execução para a string de texto[cite: 17, 19].
        execute stmt; -- Executa efetivamente o comando SQL que foi enviado por parâmetro[cite: 17, 19].
        deallocate prepare stmt; -- Libera o comando da memória do servidor após a execução para economizar recursos[cite: 17].
        
        set aux_str = lower(comando_sql); -- Converte o comando para minúsculo (útil para padronização de buscas posteriores no log)[cite: 18].
        set aux_user = (select user()); -- Captura o usuário e o host atual (ex: 'root@localhost')[cite: 78, 85].
        
        -- Registro de Auditoria (Tabela Historico do Modelo)
        insert into historico(usuario_logado,comando_sql,data_hora) values (aux_user,comando_sql,now()); -- Grava quem fez o quê e quando na tabela de histórico.
        
        set cod_retorno=0; -- Define sucesso total (0) se chegou até aqui sem disparar os handlers[cite: 76].
    commit; -- Grava permanentemente todas as alterações (o comando execute + o insert no histórico) no banco de dados.
end $$ -- Encerra o corpo da procedure usando o delimitador especial[cite: 40].
delimiter ; -- Restaura o delimitador padrão do MySQL para o ponto e vírgula (;).

call sp_sqlexec('insert into transacao_pessoa(nome,email,telefone) values (\'joao da silva\',\'joao@gmail.com\',\'123123\')',@retorno);
select @retorno;
select @sqlstate_sp;
select @error_sp;

CALL sp_sqlexec('INSERT INTO transacao_pessoa(nome,email,telefone) VALUES (\'Alice Oliveira\',\'alice@email.com\',\'41 99111-1111\')', @retorno);
CALL sp_sqlexec('INSERT INTO transacao_pessoa(nome,email,telefone) VALUES (\'Bruno Santos\',\'bruno@email.com\',\'41 99222-2222\')', @retorno);
CALL sp_sqlexec('INSERT INTO transacao_pessoa(nome,email,telefone) VALUES (\'Carla Dias\',\'carla@email.com\',\'41 99333-3333\')', @retorno);
CALL sp_sqlexec('INSERT INTO transacao_pessoa(nome,email,telefone) VALUES (\'Daniel Ferreira\',\'daniel@email.com\',\'41 99444-4444\')', @retorno);
CALL sp_sqlexec('INSERT INTO transacao_pessoa(nome,email,telefone) VALUES (\'Elena Rocha\',\'elena@email.com\',\'41 99555-5555\')', @retorno);
CALL sp_sqlexec('INSERT INTO transacao_pessoa(nome,email,telefone) VALUES (\'Fabio Lima\',\'fabio@email.com\',\'41 99666-6666\')', @retorno);
CALL sp_sqlexec('INSERT INTO transacao_pessoa(nome,email,telefone) VALUES (\'Gisele Costa\',\'gisele@email.com\',\'41 99777-7777\')', @retorno);
CALL sp_sqlexec('INSERT INTO transacao_pessoa(nome,email,telefone) VALUES (\'Hugo Mendes\',\'hugo@email.com\',\'41 99888-8888\')', @retorno);
CALL sp_sqlexec('INSERT INTO transacao_pessoa(nome,email,telefone) VALUES (\'Iara Nunes\',\'iara@email.com\',\'41 99999-9999\')', @retorno);
CALL sp_sqlexec('INSERT INTO transacao_pessoa(nome,email,telefone) VALUES (\'Jorge Silva\',\'jorge@email.com\',\'41 99000-0000\')', @retorno);
select @retorno;
select @sqlstate_sp;
select @error_sp;

CALL sp_sqlexec('INSERT INTO transacao_produto(nome,estoque,preco) VALUES (\'Notebook Dell\', 10, 4500.00)', @retorno);
CALL sp_sqlexec('INSERT INTO transacao_produto(nome,estoque,preco) VALUES (\'Smartphone Samsung\', 25, 2100.00)', @retorno);
CALL sp_sqlexec('INSERT INTO transacao_produto(nome,estoque,preco) VALUES (\'Tablet Apple\', 15, 3200.00)', @retorno);
CALL sp_sqlexec('INSERT INTO transacao_produto(nome,estoque,preco) VALUES (\'Fone Bluetooth\', 100, 150.00)', @retorno);
CALL sp_sqlexec('INSERT INTO transacao_produto(nome,estoque,preco) VALUES (\'Monitor LG 29\', 8, 1300.00)', @retorno);
CALL sp_sqlexec('INSERT INTO transacao_produto(nome,estoque,preco) VALUES (\'Teclado Logitech\', 40, 250.00)', @retorno);
CALL sp_sqlexec('INSERT INTO transacao_produto(nome,estoque,preco) VALUES (\'Mouse Razer\', 30, 180.00)', @retorno);
CALL sp_sqlexec('INSERT INTO transacao_produto(nome,estoque,preco) VALUES (\'Roteador TP-Link\', 50, 220.00)', @retorno);
CALL sp_sqlexec('INSERT INTO transacao_produto(nome,estoque,preco) VALUES (\'Impressora HP\', 12, 850.00)', @retorno);
CALL sp_sqlexec('INSERT INTO transacao_produto(nome,estoque,preco) VALUES (\'SSD 1TB Kingston\', 60, 420.00)', @retorno);
select @retorno;
select @sqlstate_sp;
select @error_sp;

CALL sp_sqlexec('INSERT INTO transacao_compra(codigo_produto,pessoa_codigo,quantidade,valor_unitario,valor_total) VALUES (1, 1, 5, 4000.00, 20000.00)', @retorno);
CALL sp_sqlexec('INSERT INTO transacao_compra(codigo_produto,pessoa_codigo,quantidade,valor_unitario,valor_total) VALUES (2, 2, 10, 1800.00, 18000.00)', @retorno);
CALL sp_sqlexec('INSERT INTO transacao_compra(codigo_produto,pessoa_codigo,quantidade,valor_unitario,valor_total) VALUES (3, 3, 5, 2900.00, 14500.00)', @retorno);
CALL sp_sqlexec('INSERT INTO transacao_compra(codigo_produto,pessoa_codigo,quantidade,valor_unitario,valor_total) VALUES (4, 4, 50, 100.00, 5000.00)', @retorno);
CALL sp_sqlexec('INSERT INTO transacao_compra(codigo_produto,pessoa_codigo,quantidade,valor_unitario,valor_total) VALUES (5, 5, 4, 1100.00, 4400.00)', @retorno);
CALL sp_sqlexec('INSERT INTO transacao_compra(codigo_produto,pessoa_codigo,quantidade,valor_unitario,valor_total) VALUES (6, 6, 20, 200.00, 4000.00)', @retorno);
CALL sp_sqlexec('INSERT INTO transacao_compra(codigo_produto,pessoa_codigo,quantidade,valor_unitario,valor_total) VALUES (7, 7, 15, 140.00, 2100.00)', @retorno);
CALL sp_sqlexec('INSERT INTO transacao_compra(codigo_produto,pessoa_codigo,quantidade,valor_unitario,valor_total) VALUES (8, 8, 30, 180.00, 5400.00)', @retorno);
CALL sp_sqlexec('INSERT INTO transacao_compra(codigo_produto,pessoa_codigo,quantidade,valor_unitario,valor_total) VALUES (9, 9, 6, 700.00, 4200.00)', @retorno);
CALL sp_sqlexec('INSERT INTO transacao_compra(codigo_produto,pessoa_codigo,quantidade,valor_unitario,valor_total) VALUES (10, 10, 40, 350.00, 14000.00)', @retorno);
select @retorno;
select @sqlstate_sp;
select @error_sp;

CALL sp_sqlexec('INSERT INTO transacao_venda(codigo_produto,codigo_pessoa,quantidade,valor_unitario,valor_total) VALUES (1, 10, 1, 4500.00, 4500.00)', @retorno);
CALL sp_sqlexec('INSERT INTO transacao_venda(codigo_produto,codigo_pessoa,quantidade,valor_unitario,valor_total) VALUES (2, 9, 2, 2100.00, 4200.00)', @retorno);
CALL sp_sqlexec('INSERT INTO transacao_venda(codigo_produto,codigo_pessoa,quantidade,valor_unitario,valor_total) VALUES (3, 8, 1, 3200.00, 3200.00)', @retorno);
CALL sp_sqlexec('INSERT INTO transacao_venda(codigo_produto,codigo_pessoa,quantidade,valor_unitario,valor_total) VALUES (4, 7, 5, 150.00, 750.00)', @retorno);
CALL sp_sqlexec('INSERT INTO transacao_venda(codigo_produto,codigo_pessoa,quantidade,valor_unitario,valor_total) VALUES (5, 6, 1, 1300.00, 1300.00)', @retorno);
CALL sp_sqlexec('INSERT INTO transacao_venda(codigo_produto,codigo_pessoa,quantidade,valor_unitario,valor_total) VALUES (6, 5, 2, 250.00, 500.00)', @retorno);
CALL sp_sqlexec('INSERT INTO transacao_venda(codigo_produto,codigo_pessoa,quantidade,valor_unitario,valor_total) VALUES (7, 4, 3, 180.00, 540.00)', @retorno);
CALL sp_sqlexec('INSERT INTO transacao_venda(codigo_produto,codigo_pessoa,quantidade,valor_unitario,valor_total) VALUES (8, 3, 4, 220.00, 880.00)', @retorno);
CALL sp_sqlexec('INSERT INTO transacao_venda(codigo_produto,codigo_pessoa,quantidade,valor_unitario,valor_total) VALUES (9, 2, 1, 850.00, 850.00)', @retorno);
CALL sp_sqlexec('INSERT INTO transacao_venda(codigo_produto,codigo_pessoa,quantidade,valor_unitario,valor_total) VALUES (10, 1, 10, 420.00, 4200.00)', @retorno);
select @retorno;
select @sqlstate_sp;
select @error_sp;

DELIMITER $$
DROP PROCEDURE IF EXISTS sp_relatorio_auditoria$$
CREATE PROCEDURE sp_relatorio_auditoria(
    IN p_usuario VARCHAR(45), 
    IN p_data_inicio DATETIME, 
    IN p_data_fim DATETIME
)
BEGIN
    SELECT 
        codigo,
        usuario_logado,
        comando_sql,
        data_hora
    FROM transacao_historico
    WHERE (usuario_logado = p_usuario OR usuario_logado IS NULL) 
    AND data_hora BETWEEN p_data_inicio AND p_data_fim
    AND (comando_sql LIKE 'INSERT%' 
        OR comando_sql LIKE 'UPDATE%' 
        OR comando_sql LIKE 'DELETE%')
    ORDER BY data_hora DESC;
END $$
DELIMITER ;

CALL sp_sqlexec('INSERT INTO transacao_produto(nome, estoque, precio) VALUES (\'Produto Teste\', 1, 10.0)', @retorno);
SELECT @retorno; -- Deve retornar 0
SELECT * FROM transacao_historico; -- Agora deve ter pelo menos uma linha aqui!


-- 1. Testando o INSERT
CALL sp_sqlexec('INSERT INTO transacao_produto(nome, estoque, preco) VALUES (\'Pendrive 64GB\', 50, 45.00)', @retorno);

-- 2. Testando o UPDATE (Aumentando o estoque do produto que acabamos de criar)
CALL sp_sqlexec('UPDATE produto SET estoque = 60 WHERE nome = \'Pendrive 64GB\'', @retorno);

-- 3. Testando o DELETE (Removendo um registro de teste)
-- Vamos inserir um temporário e deletar em seguida
CALL sp_sqlexec('INSERT INTO transacao_pessoa(nome, email, telefone) VALUES (\'Teste Delecao\', \'teste@email.com\', \'000\')', @retorno);
CALL sp_sqlexec('DELETE FROM transacao_pessoa WHERE nome = \'Teste Delecao\'', @retorno);

-- 1. Gerar um INSERT
CALL sp_sqlexec('INSERT INTO transacao_pessoa (nome, email) VALUES (\'Teste Relatorio\', \'teste@ifpr.edu.br\')', @ret);

-- 2. Gerar um UPDATE
CALL sp_sqlexec('UPDATE transacao_pessoa SET nome = \'Teste Atualizado\' WHERE email = \'teste@ifpr.edu.br\'', @ret);

-- 3. Gerar um DELETE
CALL sp_sqlexec('DELETE FROM transacao_pessoa WHERE email = \'teste@ifpr.edu.br\'', @ret);

UPDATE transacao_historico 
SET usuario_logado = 'tads25_melissa_gabrielly@localhost' 
WHERE usuario_logado IS NULL;

-- Chamada da rotina de auditoria
CALL sp_relatorio_auditoria('tads25_melissa_gabrielly@localhost', '2026-03-28 00:00:00', '2026-03-28 23:59:59');

-- Busca operações do dia 01/01/2026 até hoje
CALL sp_relatorio_auditoria('tads25_melissa_gabrielly@localhost', '2026-01-01 00:00:00', NOW());

SELECT * FROM transacao_historico; -- Verifique se os 3 comandos acima aparecem aqui!