/*1) Construa uma função em sql que dado o nome de uma pessoa, retorne seu primeiro e último 
nome em maiúsculo. 
Exemplo: 
Entrada da Função: Wagner Rodrigo Weinert 
Saída: WAGNER WEINERT 
dicas: https://dev.mysql.com/doc/refman/8.4/en/string-functions.html */

delimiter $$
drop function if exists nome_reformulado$$
create function nome_reformulado(nome_completo varchar(255))
returns varchar(255)
begin
    declare nome_reformulado varchar(255);
    set nome_reformulado = concat(upper(substring_index(nome_completo, ' ', 1)), ' ', upper(substring_index(nome_completo, ' ', -1)));
    return nome_reformulado;
end$$
delimiter ;

select nome_reformulado('Wagner Rodrigo Weinert');


/*2) Construa uma função em sql que dado a data de nascimento de uma pessoa, no formato ano
mm-dia, retorne a idade em anos. 
Exemplo: 
Entrada da Função: 1980-01-31 
Saída: 46 */

delimiter $$
drop function if exists calcular_idade$$
create function calcular_idade(data_nascimento date)
returns int
begin
    declare idade int;
    set idade = year(curdate()) - year(data_nascimento);
    if (month(curdate()) < month(data_nascimento)) or (month(curdate()) = month(data_nascimento) and day(curdate()) < day(data_nascimento)) then
        set idade = idade - 1;
    end if;
    return idade;
end$$
delimiter ;

select calcular_idade('1980-01-31');

/*3) Construa uma função em sql que dado: o valor de compra de um veículo, o ano da compra e 
o percentual de depreciação anual retorne o valor atualizado do veículo. 
Exemplo: 
Entrada da Função: 
valor do compra: R$ 10.000; 
ano da compra: 2010; 
percentual de depreciação: 10% (na inserção desconsidere o símbolo do %) 
Saída: R$ 1.853,02 */

delimiter $$
drop function if exists valor_atualizado$$  
create function valor_atualizado(valor_compra decimal(10,2), ano_compra int, percentual_depreciacao decimal(5,2))
returns decimal(10,2)   
begin
    declare valor_atual decimal(10,2);
    declare anos_depreciacao int;
    set anos_depreciacao = year(curdate()) - ano_compra;
    set valor_atual = valor_compra * power((1 - percentual_depreciacao / 100), anos_depreciacao);
    return round(valor_atual, 2);
end$$
delimiter ;

select valor_atualizado(10000, 2010, 10);

/*4) Um endereço de e-mail deve ter o seguinte formato: 
nomedeuauario@nomedoservidor.dominiodenivelsupeior . Construa uma função que valide 
esta estrutura. Lembre-se que o domínio de nível superior pode ser simples como: .com, ou 
composto como: .com.br. 
Exemplos: 
Entrada da Função:  wagner.weinert@ifpr.edu.br 
Saída: Estrutura Válida 
Entrada da Função:  wagner.weinert@ifpr 
Saída: Estrutura Inválida 
mas cuidado o exemplo abaixo também deverá ser considerada como uma estrutura 
válida, apesar deste e-mail não existir. 
Entrada da Função:  wagner.weinert@ifpr.edu 
Saída: Estrutura Válida*/

delimiter $$
drop function if exists validar_email$$
create function validar_email(email varchar(255))
returns varchar(20)
begin
    declare resultado varchar(20);
    if email like '%_@__%.__%' then
        set resultado = 'Estrutura Válida';
    else
        set resultado = 'Estrutura Inválida';
    end if;
    return resultado;
end$$
delimiter ;

select validar_email('wagner.weinert@ifpr.edu.br');
select validar_email('wagner.weinert@ifpr');
select validar_email('wagner.weinert@ifpr.edu');