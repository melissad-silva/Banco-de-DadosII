STORED PROCEDURE: Criação de uma procedure para listar veículos por cor, usando Snowflake Scripting (SQL Procedural).
-- CREATE OR REPLACE PROCEDURE: Cria a procedure ou atualiza se ela já existir.
-- sp_listar_veiculos_por_cor: É o nome da "função" que estamos criando.
-- (p_cor VARCHAR): É o parâmetro de entrada (a cor que o usuário quer filtrar).
CREATE OR REPLACE PROCEDURE sp_listar_veiculos_por_cor(p_cor VARCHAR)
RETURNS TABLE()       -- Define que o retorno desta procedure será uma tabela de dados
LANGUAGE SQL          -- Especifica que a lógica interna está escrita em SQL (Snowflake Scripting)
AS
$$                    -- Início do corpo da procedure (delimitador)
DECLARE
    -- DECLARE: Espaço para definir variáveis e objetos antes da execução.
    -- RESULTSET: É um objeto que armazena temporariamente o resultado de uma consulta.
    -- :p_cor: O sinal de dois pontos indica que estamos usando o valor que veio no parâmetro.
    res RESULTSET DEFAULT (SELECT placa, modelo, status FROM bd2_veiculo WHERE cor = :p_cor);
BEGIN
    -- BEGIN / END: Delimitam o bloco de execução lógica.
    -- RETURN TABLE(res): Retorna o conjunto de dados armazenado no RESULTSET para quem chamou a procedure.
    RETURN TABLE(res);
END;
$$; -- Fim do corpo da procedure

-- CALL: Comando usado para executar a Stored Procedure.
-- Passamos 'Prata' como argumento para o parâmetro p_cor.
CALL sp_listar_veiculos_por_cor('Prata');


/****************************************************************************************************************************************/
/****************************************************************************************************************************************/

CURSOR: comando para criar um cursor que percorre os modelos de veículos e conta quantos existem.
Diferença de Sintaxe: No MySQL, o cursor geralmente precisa de um "Handler" para saber quando parar. No Snowflake, o loop FOR registro IN c1 gerencia o fim do arquivo automaticamente, tornando o código mais limpo.
Bloco Anônimo: EXECUTE IMMEDIATE, permite rodar scripts procedurais sem precisar criar (e depois deletar) uma Stored Procedure permanente.


-- O comando EXECUTE IMMEDIATE permite rodar um bloco de código anônimo (SQL Scripting)
-- Os símbolos $$ delimitam o início e o fim do bloco de código
EXECUTE IMMEDIATE $$
DECLARE
    -- Declaração de variáveis locais para armazenar dados durante a execução
    v_modelo_nome STRING; -- Variável para guardar o nome do modelo (tipo texto)
    v_contador INT DEFAULT 0; -- Variável numérica inicializada em 0 para contar as iterações

    -- DEFINIÇÃO DO CURSOR: Criamos um ponteiro chamado 'c1' que armazenará 
    -- o resultado da consulta SELECT abaixo para ser processado linha a linha
    c1 CURSOR FOR SELECT descricao FROM bd2_modelo;

BEGIN
    -- OPEN: Comando que executa a consulta associada ao cursor e prepara o conjunto de dados
    OPEN c1;

    -- ESTRUTURA DE REPETIÇÃO (LOOP): O cursor percorre o conjunto de resultados
    -- 'registro' é uma variável temporária que representa a linha atual do loop
    FOR registro IN c1 DO
        -- Atribui o valor da coluna 'descricao' da linha atual para a variável v_modelo_nome
        v_modelo_nome := registro.descricao;
        
        -- Incrementa o contador em +1 a cada linha percorrida pelo cursor
        v_contador := v_contador + 1;
    END FOR; -- O loop termina automaticamente quando o cursor chega na última linha

    -- CLOSE: Fecha o cursor e libera os recursos de memória do servidor
    CLOSE c1;
    
    -- RETURN: Comando final que exibe o resultado formatado no console do Snowflake
    -- O símbolo || é usado para concatenar (juntar) o texto com o valor da variável
    RETURN 'O cursor percorreu ' || v_contador || ' modelos de veículos.';
END;
$$;


/****************************************************************************************************************************************/
/****************************************************************************************************************************************/

TRANSAÇÃO: Exemplo de transação para inserir uma locadora e seu telefone, garantindo que ambos os passos sejam atômicos (ou seja, ambos acontecem ou nenhum acontece).
No MySQL, você usaria START TRANSACTION, COMMIT e ROLLBACK. No Snowflake, o comando é BEGIN TRANSACTION, COMMIT e ROLLBACK, mas a sintaxe é mais simples e direta.

-- Inicia a transação
BEGIN TRANSACTION;

-- Passo 1: Insere a locadora
INSERT INTO bd2_locadora (cnpj, razao_social, endereco) 
VALUES ('1554009988577', 'Locadora Teste Trnsação', 'Av. das Laranjeiras, 80');

-- Passo 2: Define a variável usando o ID da linha acima
SET ultimo_id = (SELECT id FROM bd2_locadora WHERE cnpj = '1554009988577');

-- Passo 3: Insere o telefone usando a variável
INSERT INTO bd2_telefone_locadora (locadora, telefone) 
VALUES ($ultimo_id, '(41) 6666-9999');

-- Finaliza
COMMIT;

-- Passo 4: Verificação (prova que funcionou)
SELECT * FROM bd2_telefone_locadora WHERE locadora = (SELECT id FROM bd2_locadora WHERE cnpj = '1554009988577');

/****************************************************************************************************************************************/
/****************************************************************************************************************************************/

VIEW: criação de uma visão (VIEW) para mostrar um relatório de aluguéis ativos, unindo dados de várias tabelas.
-- O comando CREATE OR REPLACE VIEW cria a visão ou a substitui caso ela já exista.
-- Uma VIEW funciona como uma "tabela virtual" baseada em uma consulta pronta.
CREATE OR REPLACE VIEW vw_relatorio_alugueis_ativos AS
SELECT
    a.id AS codigo_aluguel,       -- Seleciona o ID do aluguel e renomeia para clareza
    c.nome AS cliente,            -- Busca o nome do cliente na tabela bd2_cliente
    v.placa,                      -- Busca a placa do veículo na tabela bd2_veiculo
    m.descricao AS modelo_carro,  -- Busca a descrição (nome) do modelo do veículo
    a.data AS data_retirada,      -- Data em que o veículo foi retirado
    a.data_prevista_entrega,      -- Data combinada para a devolução
    a.valor                       -- Valor total do contrato de aluguel
FROM bd2_aluguel a                -- A tabela principal (fato) é a de aluguéis
-- O JOIN interliga as tabelas usando as Chaves Estrangeiras (FK):
JOIN bd2_cliente c ON a.cliente = c.id      -- Relaciona o aluguel com o cliente
JOIN bd2_veiculo v ON a.veiculo = v.id      -- Relaciona o aluguel com o veículo específico
JOIN bd2_modelo m ON v.modelo = m.id        -- Relaciona o veículo com o seu modelo
-- O WHERE filtra apenas os aluguéis onde a data de entrega ainda está vazia (NULL),
-- o que significa que o carro ainda está com o cliente (aluguel ativo).
WHERE a.data_entrega IS NULL;

-- Este comando executa a View, mostrando o relatório formatado com os dados das 4 tabelas unificadas.
SELECT * FROM vw_relatorio_alugueis_ativos;

/****************************************************************************************************************************************/
/****************************************************************************************************************************************/

TABELA TEMPORÁRIA: Criação de uma tabela temporária para listar veículos que precisam de revisão urgente (com base no KM).

CREATE OR REPLACE TEMPORARY TABLE temp_revisao_urgente AS
SELECT placa, modelo, km_atual 
FROM bd2_veiculo 
WHERE km_atual > 40000;

SELECT * FROM temp_revisao_urgente;

/****************************************************************************************************************************************/
/*******************************************************************************************************************************************/

FUNÇÃO: Uma função para calcular o valor total de um aluguel com base nos dias e no valor da diária.

CREATE OR REPLACE FUNCTION fn_calcula_total_aluguel(dias INT, valor_diaria FLOAT)
RETURNS FLOAT
AS
$$
  dias * valor_diaria
$$;

-- Como testar (SELECT):
SELECT 
    nome_motorista, 
    valor as valor_pago, 
    fn_calcula_total_aluguel(10, 150.0) as simulacao_10_dias 
FROM bd2_aluguel;

/****************************************************************************************************************************************/
/****************************************************************************************************************************************/

Triggers (Streams)
Aqui está o "pulo do gato" para a sua nota: O Snowflake não possui Triggers convencionais (BEFORE/AFTER INSERT). Por quê? Porque triggers travam a tabela e diminuem a performance em bancos de grande porte.

Em vez disso, ele usa STREAMS. Um Stream funciona como um "rastreador" que captura todas as mudanças (Insert, Update, Delete) em uma tabela para que você possa agir sobre elas depois.

STREAM: Criamos um Stream chamado "stream_auditoria_veiculos" que monitora a tabela "bd2_veiculo". Sempre que um registro for inserido, atualizado ou deletado, o Stream vai capturar essa mudança.

-- Criando o Stream (O "Gatilho")
CREATE OR REPLACE STREAM stream_auditoria_veiculos ON TABLE bd2_veiculo;

-- Para testar: Faça uma alteração qualquer na tabela de veículos
UPDATE bd2_veiculo SET cor = 'Azul Royal' WHERE id = 'VEIC001';

-- Veja o "Trigger" em ação: O Stream guardou a linha que mudou!
SELECT * FROM stream_auditoria_veiculos;

/****************************************************************************************************************************************/
/****************************************************************************************************************************************/

Event Scheduler (Tasks): Uma tarefa que roda a cada 1 minuto (para teste) e atualiza o status de reservas que estão atrasadas para "Expirada". No MySQL, isso seria feito com um EVENT. No Snowflake, usamos uma TASK.
-- Uma TASK é um agendador de tarefas nativo do Snowflake.
-- O WAREHOUSE especifica qual recurso de computação será usado para rodar o comando.
CREATE OR REPLACE TASK task_cancelar_reservas_atrasadas
    WAREHOUSE = COMPUTE_WH
    SCHEDULE = '1 MINUTE' -- Define que a tarefa rodará a cada 1 minuto
AS
    -- O comando SQL que será executado automaticamente:
    UPDATE bd2_reserva 
    SET status = 'Expirada' 
    WHERE status = 'Pendente' 
    AND data_retirada_veiculo < CURRENT_DATE();

-- No Snowflake, toda TASK nova nasce no estado 'STARTED = FALSE' (suspensa).
-- É obrigatório executar o comando abaixo para que ela comece a rodar.
ALTER TASK task_cancelar_reservas_atrasadas RESUME;

-- Para verificar se a Task está rodando e ver o próximo agendamento:
SELECT * FROM TABLE(INFORMATION_SCHEMA.TASK_HISTORY()) 
WHERE NAME = 'TASK_CANCELAR_RESERVAS_ATRASADAS'
ORDER BY SCHEDULED_TIME DESC;

/****************************************************************************************************************************************/
/****************************************************************************************************************************************/


(Funcionalidade Extra)
Como o professor pediu algo que o MySQL não tem, use o Zero-Copy Cloning.

No MySQL, se você quiser duplicar seu banco de locadora para testes, você teria que exportar
tudo e importar de novo (gastando tempo e espaço). No Snowflake, você faz um Clone instantâneo que não ocupa espaço extra. 
Isso é possível porque o Snowflake separa os metadados dos dados físicos. O clone apenas aponta para os mesmos arquivos de dados até que alguém tente alterá-los

-- Clona todo o seu banco de dados em 1 segundo
CREATE DATABASE locadora_backup_instantaneo CLONE locadora_veiculos;