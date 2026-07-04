/*Construir um conjunto de rotinas que permitam recuperar o nome do funcionário que possui o maior 
salário dentro da empresa e demonstre por meio de um gráfico a evolução salarial deste funcioário desde sua entrada na empresa*/

delimiter $$
drop procedure if exists sp_maior_salario_evolucao $$
create procedure sp_maior_salario_evolucao()
begin
	select
    	e.emp_no,
    	CONCAT(e.first_name, ' ', e.last_name) AS nome_completo,
    	s.salary
	from employees e
	join salaries s on e.emp_no = s.emp_no
	where s.to_date = '9999-01-01'
	ORDER BY s.salary desc
	limit 1;
end $$
delimiter ;

delimiter $$
drop procedure if exists sp_historico_salarial $$
create procedure sp_historico_salarial(in p_emp_no int)
begin
    select
        from_date as data_alteracao,
        salary as valor_salario
    from salaries
    where emp_no = p_emp_no
    order by from_date asc;
end $$
delimiter ;


call sp_historico_salarial(43624);
