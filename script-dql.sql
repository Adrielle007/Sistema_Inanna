-- CONSULTAS DEMONSTRATIVAS DAS FORMAS NORMAIS E RELACIONAMENTOS (DQL)



-- DEMONSTRAÇÃO DA 1FN (Consulta de Atributos Multivalorados)
-- Exibe todos os e-mails associados à cliente Juliana Mendes.

SELECT 
    c.nome AS 'Cliente',
    e.email AS 'E-mail Cadastrado'
FROM Cliente c
INNER JOIN ClienteEmail e ON c.id_cliente = e.id_cliente
WHERE c.id_cliente = 1;



-- DEMONSTRAÇÃO DE RELACIONAMENTO MULTIPLO (Visão Geral da Agenda da Clínica)
-- Reconstrói o fluxo: junta quem é o cliente, onde ele vai, quem vai atender 
-- e qual o procedimento com preço fixo acordado, ordenado por data.

SELECT 
    a.id_agendamento AS 'Nº Agendamento',
    DATE_FORMAT(a.data_agendamento, '%d/%m/%Y') AS 'Data',
    TIME_FORMAT(a.horario, '%H:%i') AS 'Horário',
    c.nome AS 'Cliente',
    est.nome_fantasia AS 'Unidade',
    p.nome AS 'Profissional (Especialista)',
    s.nome AS 'Procedimento Estético',
    s.preco AS 'Preço do Serviço'
FROM agendamento a
INNER JOIN Cliente c ON a.id_cliente = c.id_cliente
INNER JOIN estabelecimento est ON a.id_estabelecimento = est.id_estabelecimento
INNER JOIN profissional p ON a.id_profissional = p.id_profissional
INNER JOIN servico s ON a.id_servico = s.id_servico
ORDER BY a.data_agendamento, a.horario;



-- DEMONSTRAÇÃO FINANCEIRA (Análise de Faturamento com Agregação)
-- Exibe o total faturado (valores já pagos) agrupado por Unidade da Clínica.

SELECT 
    est.nome_fantasia AS 'Unidade Inanna',
    COUNT(pag.id_pagamento) AS 'Qtd de Pagamentos Recebidos',
    SUM(pag.valor) AS 'Total Faturado (R$)'
FROM pagamento pag
INNER JOIN agendamento a ON pag.id_agendamento = a.id_agendamento
INNER JOIN estabelecimento est ON a.id_estabelecimento = est.id_estabelecimento
WHERE pag.status = 'Pago'
GROUP BY est.id_estabelecimento, est.nome_fantasia;

-- Investigação para saneamento (UPDATES)

--1 e 2. Clientes que precisam de ajustes de telefones/ativação/pontos
SELECT id_cliente, nome, telefone, pontos_fidelidade, ativo
FROM cliente
WHERE id_cliente IN (1, 2, 3);
-- Resultado encontrado:
--(1, 'Juliana Mendes Rocha', '84998887777', 0, 1)
--(2, 'Mariana Costa Souza', '84997776666', 0, 1)
--(3, 'Lucas Almeida Santos', '84996665555', 0, 1)

--3, 4, 5. A gendamentos já realizados ou que precisam atualizar o status_agendamento
SELECT id_agendamento, data_agendamento, id_cliente, status_agendamento
FROM agendamento
WHERE id_agendamento IN (1001, 1002, 1004);
--Resultado encontrado:
-- (1001, '2026-11-10', 1, 'Agendado')
-- (1002, '2026-11-10', 1, 'Agendado')
-- (1004, '2026-11-12', 4, 'Agendado')

--6 e 7. Pagamentos pendentes ou sem pontos gerados vinculados ao programa fidelidade 
SELECT id_pagamento, valor, status, pontos_gerados, id_agendamento
FROM pagamento
WHERE id_pagamento IN (9001, 9003);
--Resultado encontrado:
--(9001, 180,00 'Pago', 0, 1001)
--(9003, 1200.00, 'Pendente', 0, 1003)

--8. Serviço que teve reajuste de preço após os primeiros meses de operação
SELECT id_servico, nome, preco
FROM servico
WHERE id_servico= 501;
--Resultado encontrado:
--(501, 'Limpeza de Pele Pronfunda', 180.00)

--Investigação para expurgo (DELETES)

--Registro 1: Verificar se o cliente Lucas Almeida (id_cliente = 3) possui e-mail ou agendamento 
SELECT id_cliente, nome FROM cliente WHERE id_cliente = 3;
SELECT * FROM ClienteEmail WHERE id_cliente = 3;
SELECT * FROM agendamento WHERE id_cliente = 3;
--Resultado encontrado:
--cliente: (3, 'Lucas Almeida Santos')
--ClienteEmail: 0 linhas retornadas (sem dependência)
--agendamento: 0 linhas retornadas (sem dependência)

--Registro 2: Verificar se o e-mail secundário antigo da Juliana pode ser removido (tabela filha)
SELECT id_cliente, email, tipo, principal
from ClienteEmail
WHERE id_cliente = 1 AND principal = FALSE;
--Resultado encontrado:
--(1, 'Juliana.pessoal@email.com', 'Secundário', 0)
--Dependência: nenhuma (tabela filha direta).

--Registro 3: Verificar categoria sem serviços vinculados ('Laser e Depilação', id_categoria = 5)
SELECT c.id_categoria, c.nome, s.id_servico
FROM categoria c 
LEFT JOIN servico s ON c.id_categoria = s.id_categoria
WHERE c.id_categoria = 5;
--Resultado encontrado:
--(5, 'Laser e Depilação', NULL)
--Dependência: 0 seriços vinculados, exclusão direta segura.


