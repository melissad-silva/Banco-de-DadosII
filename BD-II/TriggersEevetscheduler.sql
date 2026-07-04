/*TRABALHO TRIGGERS E EVET SCHEDULER
1) Crie uma trigger, que dispare antes de um evento de inserção na tabela pessoa, para verificar se o
atributo email possui a letra @. Se não possuir cancele a inserção apresentando uma mensagem de
erro.
2) Faça uma trigger que atualize automaticamente o estoque da tabela produto quando determinado
produto for comprado. Também gere automaticamente o valor da coluna “valor_total” na tabela
compra.
3) Crie uma trigger que no momento de registro de uma venda, de baixa no estoque do produto
vendido, considere como valor unitário do produto o preço armazenado na tabela produto acrescido
de 30%, e também faça o calculo automático do valor total da venda. Garanta que a quantidade
vendida esteja disponível em estoque, se não tiver retorne uma mensagem e cancela a venda.
4) Crei uma rotina que incremente o preço de todos os produtos em 1% a cada minuto durante 5
minutos a partir de um momento específico.
POSTE O RELATÓRIO NO MOODLE COM O CÓDIGO SQL E O PRINT QUE COMPROVE O FUNCIONAMENTO DE
CADA UMA DAS QUESTÕES*/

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

/* 1) Trigger para validar email na tabela pessoa */
delimiter $$
drop trigger if exists validar_email$$
create trigger validar_email before insert on transacao_pessoa for each row
begin
    if new.email not like '%@%' then
        signal sqlstate '45000' set message_text = 'Erro: O email deve conter a letra @.';
    end if;
end $$
delimiter ;

--para testar a trigger, tente inserir um registro com email inválido:
INSERT INTO transacao_pessoa (nome, email, telefone) VALUES ('João Silva', 'joao.silvaemail.com', '41 99877-6655'); -- Isso deve gerar um erro

/* 2) Trigger para atualizar estoque e valor total na tabela compra */

delimiter $$
drop trigger if exists atualizar_estoque_compra$$
create trigger atualizar_estoque_compra before insert on transacao_compra for each row
BEGIN
    set new.valor_total = NEW.quantidade * NEW.valor_unitario;

    update transacao_produto 
    set estoque = estoque + NEW.quantidade
    where codigo = NEW.codigo_produto;
end $$

delimiter ;

-- Para testar a trigger, insira uma nova compra:
INSERT INTO transacao_compra (codigo_produto, pessoa_codigo, quantidade, valor_unitario, valor_total) 
VALUES (5, 2, 20, 45.50, 0); -- O valor_total será atualizado automaticamente e o estoque do produto 5 será reduzido em 20 unidades

/* 3)  Crie uma trigger que no momento de registro de uma venda, de baixa no estoque do produto vendido, considere como valor unitário do produto o preço armazenado na tabela produto acrescido de 30%, e também faça o cálculo automático do valor total da venda. Garanta que a quantidade vendida esteja disponível em estoque, se não tiver retorne uma mensagem e cancelar a venda.
*/

delimiter $$
drop trigger if exists registrar_venda$$
create trigger registrar_venda before insert on transacao_venda for each row
BEGIN
    DECLARE estoque_atual INT;
    DECLARE preco_produto FLOAT;

    -- Verificar o estoque atual do produto
    SELECT estoque, preco INTO estoque_atual, preco_produto FROM transacao_produto WHERE codigo = NEW.codigo_produto;

    -- Verificar se a quantidade vendida está disponível em estoque
    IF NEW.quantidade > estoque_atual THEN
        SIGNAL sqlstate '45000' SET message_text = 'Erro: Quantidade vendida excede o estoque disponível.';
    ELSE
        -- Atualizar o valor unitário com acréscimo de 30%
        SET NEW.valor_unitario = preco_produto * 1.30;
        -- Calcular o valor total da venda
        SET NEW.valor_total = NEW.quantidade * NEW.valor_unitario;

        UPDATE transacao_produto
        SET estoque = estoque - NEW.quantidade
        WHERE codigo = NEW.codigo_produto;
    END IF;
END $$

delimiter ; 

-- Para testar a trigger, insira uma nova venda:
INSERT INTO transacao_venda (codigo_produto, codigo_pessoa, quantidade, valor_unitario, valor_total) 
VALUES (5, 2, 10, 0, 0); -- O valor_unitario e valor_total serão calculados automaticamente, e o estoque do produto 5 será reduzido em 10 unidades      


/*4) Crei uma rotina que incremente o preço de todos os produtos em 1% a cada minuto durante 5
minutos a partir de um momento específico.*/

delimiter $$
drop procedure if exists incrementar_preco_produtos$$   
create procedure incrementar_preco_produtos()
BEGIN
    DECLARE i INT DEFAULT 0;

    WHILE i < 5 DO
        UPDATE transacao_produto
        SET preco = preco * 1.01; -- Incrementa o preço em 1%

        -- Espera por 1 minuto antes de continuar para o próximo incremento
        DO SLEEP(60);
        
        SET i = i + 1;
    END WHILE;
END $$      
delimiter ;

-- Para testar a procedure, basta chamá-la:
CALL incrementar_preco_produtos(); -- Isso iniciará o processo de incremento de preços a cada minuto por 5 minutos. Você pode verificar os preços dos produtos antes e depois para confirmar o funcionamento.