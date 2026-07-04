/*
1) Crie um banco de dados com o script exemplo disponibilizado. 
2) Utilizando as tabelas construa Stored Procedures para os seguintes relatórios. 
2.1) Retornar o nome de todas as pessoas que possuem um determinado sobrenome. 
2.2) Lista de todas as pessoas que nasceram em um determinado mês. 
2.3) Lista  de pessoas que fazem aniversário em uma determinada data. 
2.4) Quantidade de placas relacionadas a uma determinada ocorrência. 
2.5) Qual a ocorrência mais frequente. 
2.6) Em que mês houveram mais ocorrências. 
2.7) Quantos veículos possuem um determinado prefixo de placa. 
2.8) Que ocorrência(s) mais acontece(m) em um  determinado mês.
*/

-- 2.1) Retornar o nome de todas as pessoas que possuem um determinado sobrenome.   
delimiter $$
    drop procedure if exists sp_buscaSobrenome $$
    create procedure sp_buscaSobrenome (in sobrenome varchar(50))
    begin
        select nome from sp_pessoa where nome like concat('%', sobrenome, '%');
    end $$
delimiter ;

-- 2.2) Lista de todas as pessoas que nasceram em um determinado mês.
delimiter $$
    drop procedure if exists sp_buscaMesNascimento $$
    create procedure sp_buscaMesNascimento (in mes int)
    begin
        select concat (nome, ' | ', data_nascimento) as resultado from sp_pessoa where month(data_nascimento) = mes;
    end $$
delimiter ;

-- 2.3)  Lista  de pessoas que fazem aniversário em uma determinada data.
delimiter $$
    drop procedure if exists sp_buscaDataAniversario $$
    create procedure sp_buscaDataAniversario (in dia int, in mes int)
    begin
        select nome, data_nascimento from sp_pessoa where day(data_nascimento) = dia and month(data_nascimento) = mes;
    end $$ 
delimiter ;

-- 2.4) Quantidade de placas relacionadas a uma determinada ocorrência.
delimiter $$
    drop procedure if exists sp_qtdPlacasOcorrencia $$
    create procedure sp_qtdPlacasOcorrencia (in id_ocorrencia int)
    begin
        select count(*) as qtd_placas from sp_veiculo where ocorrencia = id_ocorrencia;
    end $$
delimiter ;

-- 2.5) Qual a ocorrência mais frequente.
delimiter $$
    drop procedure if exists sp_ocorrenciaMaisFrequente $$
    create procedure sp_ocorrenciaMaisFrequente ()
    begin
        select ocorrencia, count(*) as qtd from sp_veiculo group by ocorrencia order by qtd desc limit 1;
    end $$
delimiter ;

-- 2.6) Em que mês houveram mais ocorrências.
delimiter $$
    drop procedure if exists sp_mesMaisOcorrencias $$
    create procedure sp_mesMaisOcorrencias ()
    begin
        select month(data) as mes, count(*) as qtd from sp_veiculo group by mes order by qtd desc limit 1;
    end $$
delimiter ;

-- 2.7) Quantos veículos possuem um determinado prefixo de placa.
delimiter $$
    drop procedure if exists sp_qtdVeiculosPrefixoPlaca $$
    create procedure sp_qtdVeiculosPrefixoPlaca (in prefixo varchar(3))
    begin
        select count(*) as qtd_veiculos from sp_veiculo where placa like concat(prefixo, '%');
    end $$
delimiter ;

-- 2.8) Que ocorrência(s) mais acontece(m) em um  determinado mês.
delimiter $$
    drop procedure if exists sp_ocorrenciaMaisFrequenteMes $$
    create procedure sp_ocorrenciaMaisFrequenteMes (in mes int)
    begin
        select ocorrencia, count(*) as qtd from sp_veiculo where month(data) = mes group by ocorrencia order by qtd desc limit 1;
    end $$
delimiter ;

