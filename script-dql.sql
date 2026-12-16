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
