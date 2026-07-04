CREATE TABLE produtos_json (
id INT AUTO_INCREMENT PRIMARY KEY,
nome VARCHAR(100),
detalhes JSON
);

INSERT INTO produtos_json (nome, detalhes) VALUES
('Notebook Gamer', '{ "marca": "Dell", "preco": 4500, "estoque": 10, "especificacoes": {
"ram": "16GB", "ssd": "512GB" } }'),
('Smartphone', '{ "marca": "Samsung", "preco": 2500, "estoque": 15, "especificacoes":
{ "ram": "8GB", "armazenamento": "128GB" } }');
('Fone de Ouvido', '{ "marca": "Sony", "preco": 800, "estoque": 30, "especificacoes":
{ "tipo": "over-ear", "conectividade": "Bluetooth" } }');

/*Responder às seguintes perguntas utilizando consultas SQL:*/

/*1. Qual a marca e especificações de armazenamento do Smartphone?*/
-- Seleção: marca e especificações de armazenamento do produto com nome 'Smartphone'
SELECT
	JSON_UNQUOTE(JSON_EXTRACT(detalhes, '$.marca')) AS marca,
	JSON_UNQUOTE(JSON_EXTRACT(detalhes, '$.especificacoes.armazenamento')) AS especificacao_armazenamento
FROM produtos_json
WHERE nome = 'Smartphone';


/*2. Quantos produtos estão com estoque maior que 10 unidades?*/
--Seleção: nome e quantidade de produtos com estoque maior que 10 unidades
SELECT nome, JSON_EXTRACT(detalhes, '$.estoque') AS estoque 
FROM produtos_json
WHERE JSON_EXTRACT(detalhes, '$.estoque') > 10;



/*3. Como você pode adicionar um novo atributo chamado desconto dentro do JSON do produto Notebook Gamer?*/
-- Atualização: adiciona o atributo 'desconto' com valor 10% ao JSON do produto 'Notebook Gamer'
UPDATE produtos_json
SET detalhes = JSON_SET(detalhes, '$.desconto', '10%')
WHERE nome = 'Notebook Gamer';

-- listar o produto atualizado para verificar a adição do novo atributo
SELECT nome, detalhes ->> '$.desconto' AS desconto FROM produtos_json
WHERE nome = 'Notebook Gamer'; 