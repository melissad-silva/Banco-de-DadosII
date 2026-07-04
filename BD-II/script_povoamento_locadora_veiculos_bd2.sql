INSERT INTO bd2_cliente (nome, endereco) VALUES
('João Silva', 'Rua das Palmeiras, 120, Centro, Curitiba, PR'),
('Maria Oliveira', 'Avenida Brasil, 450, Batel, Curitiba, PR'),
('Carlos Souza', 'Rua Paraná, 89, Centro, Londrina, PR'),
('Ana Costa', 'Rua das Flores, 210, Jardim América, Maringá, PR'),
('Pedro Santos', 'Avenida Curitiba, 560, Centro, Cascavel, PR'),
('Juliana Lima', 'Rua Central, 78, Vila Nova, Ponta Grossa, PR'),
('Fernanda Rocha', 'Avenida Beira Mar, 900, Centro, Paranaguá, PR'),
('Lucas Mendes', 'Rua XV de Novembro, 340, Centro, Joinville, SC'),
('Patrícia Alves', 'Rua São José, 150, Jardim das Nações, Foz do Iguaçu, PR'),
('Ricardo Ferreira', 'Avenida Atlântica, 610, Centro, São José dos Pinhais, PR');

INSERT INTO bd2_locadora (cnpj, razao_social, endereco) VALUES
('12345678000101', 'Locadora Rápida LTDA', 'Rua Marechal Deodoro, 100, Centro, Curitiba, PR'),
('22345678000102', 'Auto Fácil Rent a Car', 'Avenida Sete de Setembro, 250, Batel, Curitiba, PR'),
('32345678000103', 'Prime Veículos', 'Rua Chile, 300, Água Verde, Curitiba, PR'),
('42345678000104', 'Speed Car Locadora', 'Rua Sergipe, 420, Centro, Londrina, PR'),
('52345678000105', 'Top Drive Rentals', 'Avenida Colombo, 550, Zona Sul, Maringá, PR'),
('62345678000106', 'Via Car Aluguéis', 'Rua Paraná, 610, Centro, Cascavel, PR'),
('72345678000107', 'Master Locações', 'Rua Balduíno Taques, 710, Centro, Ponta Grossa, PR'),
('82345678000108', 'Confort Car', 'Rua Faria Sobrinho, 820, Centro, Paranaguá, PR'),
('92345678000109', 'Elite Rent Car', 'Avenida JK, 910, Centro, Foz do Iguaçu, PR'),
('10345678000110', 'MovCar Locadora', 'Rua Nove de Março, 1010, Centro, Joinville, SC');

INSERT INTO bd2_marca (descricao) VALUES
('Toyota'),
('Honda'),
('Volkswagen'),
('Chevrolet'),
('Fiat'),
('Hyundai'),
('Renault'),
('Jeep'),
('Nissan'),
('Ford');

INSERT INTO bd2_tipo_veiculo (
    descricao,
    porte,
    numero_passageiros,
    numero_portas,
    capacidade_carga,
    tamanho,
    ar_condicionado,
    direcao_hidraulica,
    multimidia,
    cambio_automatico
) 
VALUES
('Hatch compacto', 'Pequeno', 5, 4, 300, 'Compacto', TRUE, TRUE, TRUE, FALSE),
('Sedan executivo', 'Médio', 5, 4, 450, 'Médio', TRUE, TRUE, TRUE, TRUE),
('SUV familiar', 'Grande', 7, 4, 600, 'Grande', TRUE, TRUE, TRUE, TRUE),
('Pickup utilitária', 'Grande', 5, 4, 1000, 'Grande', TRUE, TRUE, TRUE, TRUE),
('Van passageiro', 'Grande', 12, 4, 800, 'Grande', TRUE, TRUE, FALSE, FALSE),
('Econômico urbano', 'Pequeno', 5, 2, 250, 'Compacto', TRUE, TRUE, FALSE, FALSE),
('Luxo premium', 'Grande', 5, 4, 500, 'Grande', TRUE, TRUE, TRUE, TRUE),
('Esportivo', 'Médio', 2, 2, 200, 'Médio', TRUE, TRUE, TRUE, TRUE),
('Utilitário leve', 'Médio', 5, 4, 700, 'Médio', TRUE, TRUE, FALSE, FALSE),
('Minivan', 'Médio', 7, 4, 550, 'Médio', TRUE, TRUE, TRUE, TRUE);




INSERT INTO bd2_modelo (marca, descricao) 
VALUES
(1, 'Corolla'),
(2, 'Civic'),
(3, 'Golf'),
(4, 'Cruze'),
(5, 'Argo'),
(6, 'HB20'),
(7, 'Sandero'),
(8, 'Compass'),
(9, 'Kicks'),
(10, 'Ranger');



INSERT INTO bd2_pessoa_fisica (cliente, cpf, data_nascimento, sexo) 
VALUES
(1, 12345678901, '1995-03-15', 'Masculino'),
(2, 23456789012, '1992-07-21', 'Feminino'),
(3, 34567890123, '1988-11-09', 'Masculino'),
(4, 45678901234, '1997-01-30', 'Feminino'),
(5, 56789012345, '1990-06-18', 'Masculino'),
(6, 67890123456, '1994-09-12', 'Feminino'),
(7, 78901234567, '1989-04-27', 'Feminino'),
(8, 89012345678, '1996-12-05', 'Masculino'),
(9, 90123456789, '1993-08-14', 'Feminino'),
(10, 11223344556, '1991-02-25', 'Masculino');



INSERT INTO bd2_pessoa_juridica (cliente, cnpj, inscricao_estadual) 
VALUES
(1, 11222333000101, 'IE123456'),
(2, 22333444000102, 'IE234567'),
(3, 33444555000103, 'IE345678'),
(4, 44555666000104, 'IE456789'),
(5, 55666777000105, 'IE567890'),
(6, 66777888000106, 'IE678901'),
(7, 77888999000107, 'IE789012'),
(8, 88999000000108, 'IE890123'),
(9, 99000111000109, 'IE901234'),
(10, 10111222000110, 'IE012345');




INSERT INTO bd2_telefone_cliente (cliente, telefone) 
VALUES
(1, '(41) 99911-1111'),
(2, '(41) 99922-2222'),
(3, '(43) 99933-3333'),
(4, '(44) 99944-4444'),
(5, '(45) 99955-5555'),
(6, '(42) 99966-6666'),
(7, '(41) 99977-7777'),
(8, '(47) 99988-8888'),
(9, '(45) 99999-9999'),
(10, '(41) 98800-0000');


INSERT INTO bd2_telefone_locadora (locadora, telefone) 
VALUES
(1, '(41) 3333-1001'),
(2, '(41) 3333-1002'),
(3, '(41) 3333-1003'),
(4, '(43) 3333-1004'),
(5, '(44) 3333-1005'),
(6, '(45) 3333-1006'),
(7, '(42) 3333-1007'),
(8, '(41) 3333-1008'),
(9, '(45) 3333-1009'),
(10, '(47) 3333-1010');





INSERT INTO bd2_reserva (
    cliente,
    tipo_veiculo,
    data_reserva,
    data_retirada_veiculo,
    status
) 
VALUES
(1, 1, '2026-04-01', '2026-04-05', 'Confirmada'),
(2, 2, '2026-04-02', '2026-04-06', 'Pendente'),
(3, 3, '2026-04-03', '2026-04-07', 'Confirmada'),
(4, 4, '2026-04-04', '2026-04-08', 'Cancelada'),
(5, 5, '2026-04-05', '2026-04-09', 'Confirmada'),
(6, 6, '2026-04-06', '2026-04-10', 'Pendente'),
(7, 7, '2026-04-07', '2026-04-11', 'Confirmada'),
(8, 8, '2026-04-08', '2026-04-12', 'Finalizada'),
(9, 9, '2026-04-09', '2026-04-13', 'Confirmada'),
(10, 10, '2026-04-10', '2026-04-14', 'Pendente');





INSERT INTO bd2_veiculo (
    id,
    locadora,
    tipo_veiculo,
    modelo,
    placa,
    status,
    chassi,
    numero_motor,
    km_atual,
    cor
) 
VALUES
('VEIC001', 1, 1, 1, 'ABC1A11', 'Disponível', 12345678901, 98765432101, 25000, 'Prata'),
('VEIC002', 2, 2, 2, 'DEF2B22', 'Alugado', 12345678902, 98765432102, 32000, 'Preto'),
('VEIC003', 3, 3, 3, 'GHI3C33', 'Disponível', 12345678903, 98765432103, 18000, 'Branco'),
('VEIC004', 4, 4, 4, 'JKL4D44', 'Manutenção', 12345678904, 98765432104, 41000, 'Cinza'),
('VEIC005', 5, 5, 5, 'MNO5E55', 'Disponível', 12345678905, 98765432105, 29000, 'Vermelho'),
('VEIC006', 6, 6, 6, 'PQR6F66', 'Alugado', 12345678906, 98765432106, 15000, 'Azul'),
('VEIC007', 7, 7, 7, 'STU7G77', 'Disponível', 12345678907, 98765432107, 50000, 'Branco'),
('VEIC008', 8, 8, 8, 'VWX8H88', 'Disponível', 12345678908, 98765432108, 12000, 'Amarelo'),
('VEIC009', 9, 9, 9, 'YZA9I99', 'Alugado', 12345678909, 98765432109, 36000, 'Preto'),
('VEIC010', 10, 10, 10, 'BCD0J10', 'Disponível', 12345678910, 98765432110, 22000, 'Prata');

INSERT INTO bd2_aluguel (
    cliente,
    veiculo,
    locadora_origem,
    locadora_destino,
    nome_motorista,
    cnh_motorista,
    validade_cnh,
    valor,
    km_rodado,
    data,
    data_prevista_entrega,
    data_entrega
) 
VALUES
(1, 'VEIC001', 1, 2, 'João Silva', 12345678901, '2028-05-10', 850.00, 320, '2026-04-05', '2026-04-10', '2026-04-10'),
(2, 'VEIC002', 2, 3, 'Maria Oliveira', 23456789012, '2027-08-15', 1200.00, 540, '2026-04-06', '2026-04-12', NULL),
(3, 'VEIC003', 3, 4, 'Carlos Souza', 34567890123, '2029-01-20', 1500.00, 610, '2026-04-07', '2026-04-14', NULL),
(4, 'VEIC004', 4, 5, 'Ana Costa', 45678901234, '2027-11-18', 980.00, 280, '2026-04-08', '2026-04-13', '2026-04-13'),
(5, 'VEIC005', 5, 6, 'Pedro Santos', 56789012345, '2028-03-25', 2100.00, 890, '2026-04-09', '2026-04-18', NULL),
(6, 'VEIC006', 6, 7, 'Juliana Lima', 67890123456, '2027-09-30', 760.00, 250, '2026-04-10', '2026-04-14', '2026-04-14'),
(7, 'VEIC007', 7, 8, 'Fernanda Rocha', 78901234567, '2028-06-12', 1750.00, 700, '2026-04-11', '2026-04-19', NULL),
(8, 'VEIC008', 8, 9, 'Lucas Mendes', 89012345678, '2029-02-14', 2300.00, 950, '2026-04-12', '2026-04-22', NULL),
(9, 'VEIC009', 9, 10, 'Patrícia Alves', 90123456789, '2027-12-08', 1100.00, 430, '2026-04-13', '2026-04-18', '2026-04-18'),
(10, 'VEIC010', 10, 1, 'Ricardo Ferreira', 11223344556, '2028-07-19', 940.00, 310, '2026-04-14', '2026-04-19', NULL);


