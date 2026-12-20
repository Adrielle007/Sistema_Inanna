-- CONSULTAS DEMONSTRATIVAS DAS FORMAS NORMAIS E RELACIONAMENTOS (DQL)

-- DEMONSTRAÇÃO DA 1FN (Consulta de Atributos Multivalorados)
-- Exibe todos os e-mails associados à cliente Juliana Mendes.
SELECT 
    c.nome AS 'Cliente',
    e.email AS 'E-mail Cadastrado'
FROM cliente c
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
INNER JOIN cliente c ON a.id_cliente = c.id_cliente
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


-- =====================================================================
-- INVESTIGAÇÃO PARA SANEAMENTO (UPDATES)
-- =====================================================================

-- 1 e 2. Clientes que precisam de ajuste de telefone/ativação/pontos
SELECT id_cliente, nome, telefone, pontos_fidelidade, ativo
FROM cliente
WHERE id_cliente IN (1, 2, 3);
-- Resultado encontrado:
-- (1, 'Juliana Mendes Rocha', '84998887777', 0, 1)
-- (2, 'Mariana Costa Souza', '84997776666', 0, 1)
-- (3, 'Lucas Almeida Santos', '84996665555', 0, 1)

-- 3, 4 e 5. Agendamentos já realizados ou que precisam atualizar o status_agendamento
SELECT id_agendamento, data_agendamento, id_cliente, status_agendamento
FROM agendamento
WHERE id_agendamento IN (1001, 1002, 1004);
-- Resultado encontrado:
-- (1001, '2026-11-10', 1, 'Agendado')
-- (1002, '2026-11-10', 1, 'Agendado')
-- (1004, '2026-11-12', 4, 'Agendado')

-- 6 e 7. Pagamentos pendentes ou sem pontos gerados vinculados ao programa fidelidade
SELECT id_pagamento, valor, status, pontos_gerados, id_agendamento
FROM pagamento
WHERE id_pagamento IN (9001, 9002, 9003,);
-- Resultado encontrado:
-- (9001, 180.00, 'Pago', 0, 1001)
-- (9002, 850.00, 'Pago', 0, 1002)
-- (9003, 1200.00, 'Pendente', 0, 1003)

-- 8. Serviço que teve reajuste de preço após os primeiros meses de operação
SELECT id_servico, nome, preco
FROM servico
WHERE id_servico = 501;
-- Resultado encontrado:
-- (501, 'Limpeza de Pele Profunda', 180.00)


-- =====================================================================
-- INVESTIGAÇÃO PARA EXPURGO (DELETES)
-- =====================================================================

-- Registro 1: Verificar se o cliente Lucas Almeida (id_cliente = 3) possui e-mail ou agendamento
SELECT id_cliente, nome FROM cliente WHERE id_cliente = 3;
SELECT * FROM ClienteEmail WHERE id_cliente = 3;
SELECT * FROM agendamento WHERE id_cliente = 3;
-- Resultado encontrado:
-- cliente: (3, 'Lucas Almeida Santos')
-- ClienteEmail: 0 linhas retornadas (sem dependência)
-- agendamento: 0 linhas retornadas (sem dependência)

-- Registro 2: Verificar se o e-mail secundário antigo da Juliana pode ser removido (tabela filha)
SELECT id_cliente, email, tipo, principal
FROM ClienteEmail
WHERE id_cliente = 1 AND principal = FALSE;
-- Resultado encontrado:
-- (1, 'juliana.pessoal@email.com', 'Secundário', 0)
-- Dependência: nenhuma (tabela filha direta).

-- Registro 3: Verificar categoria sem serviços vinculados ('Laser e Depilação', id_categoria = 5)
SELECT c.id_categoria, c.nome, s.id_servico
FROM categoria c
LEFT JOIN servico s ON c.id_categoria = s.id_categoria
WHERE c.id_categoria = 5;
-- Resultado encontrado:
-- (5, 'Laser e Depilação', NULL)
-- Dependência: 0 serviços vinculados, exclusão direta segura.


-- =====================================================================
-- ETAPA 3: RELATÓRIOS GERENCIAIS E ANÁLISES CRUZADAS
-- =====================================================================

-- 3.1. Relatório de Cruzamento Completo (INNER JOIN + ORDER BY)
-- Pergunta de negócio: Quais agendamentos foram realizados, para qual cliente,
-- em qual unidade, com qual profissional, procedimento e valor cobrado?
SELECT 
    a.id_agendamento AS 'ID',
    DATE_FORMAT(a.data_agendamento, '%d/%m/%Y') AS 'Data',
    c.nome AS 'Cliente',
    est.nome_fantasia AS 'Unidade',
    p.nome AS 'Profissional',
    s.nome AS 'Serviço',
    pag.valor AS 'Valor (R$)',
    a.status_agendamento AS 'Status'
FROM agendamento a
INNER JOIN cliente c ON a.id_cliente = c.id_cliente
INNER JOIN estabelecimento est ON a.id_estabelecimento = est.id_estabelecimento
INNER JOIN profissional p ON a.id_profissional = p.id_profissional
INNER JOIN servico s ON a.id_servico = s.id_servico
INNER JOIN pagamento pag ON a.id_agendamento = pag.id_agendamento
ORDER BY a.data_agendamento DESC, pag.valor DESC;
-- Resultado tabular:
-- | ID   | Data       | Cliente              | Unidade                     | Profissional          | Serviço                          | Valor (R$) | Status    |
-- | 1005 | 12/11/2026 | Pedro Henrique Alves | Inanna - Unidade Lagoa Nova | Dr. Rafael Costa      | Intradermoterapia Capilar        | 450.00     | Agendado  |
-- | 1004 | 12/11/2026 | Camila Ferreira Dias | Inanna - Unidade Petrópolis | Fernanda Lima         | Drenagem Linfática Método Renata | 220.00     | Concluído |
-- | 1003 | 11/11/2026 | Mariana Costa Souza  | Inanna - Unidade Tirol      | Dr. Thiago Medeiros   | Preenchimento Labial             | 1200.00    | Agendado  |
-- | 1002 | 10/11/2026 | Juliana Mendes Rocha | Inanna - Unidade Ponta Negra| Dra. Beatriz Pinheiro | Aplicação de Toxina Botulínica   | 850.00     | Concluído |
-- | 1001 | 10/11/2026 | Juliana Mendes Rocha | Inanna - Unidade Ponta Negra| Carla Vieira          | Limpeza de Pele Profunda         | 180.00     | Concluído |


-- 3.2. Relatório de Ociosidade ou Pendências (LEFT JOIN + WHERE ... IS NULL)
-- Pergunta de negócio: Quais unidades cadastradas ou serviços/clientes não possuem
-- nenhuma movimentação de agendamento ou pagamento registrada?
SELECT 
    est.id_estabelecimento AS 'ID Unidade',
    est.nome_fantasia AS 'Unidade',
    a.id_agendamento AS 'Agendamento',
    pag.id_pagamento AS 'Pagamento'
FROM estabelecimento est
LEFT JOIN agendamento a ON est.id_estabelecimento = a.id_estabelecimento
LEFT JOIN pagamento pag ON a.id_agendamento = pag.id_agendamento
WHERE a.id_agendamento IS NULL
ORDER BY est.nome_fantasia ASC;
-- Resultado tabular:
-- | ID Unidade | Unidade                      | Agendamento | Pagamento |
-- | 50         | Inanna - Unidade Capim Macio | NULL        | NULL      |


-- 3.3. Relatório de Indicadores e Agrupamento (INNER JOIN + GROUP BY + Agregação)
-- Pergunta de negócio: Qual o volume de atendimentos, faturamento total e ticket médio
-- já pago em cada unidade da rede Inanna, ordenado da maior receita para a menor?
SELECT 
    est.nome_fantasia AS 'Unidade Inanna',
    COUNT(pag.id_pagamento) AS 'Qtd Pagamentos',
    SUM(pag.valor) AS 'Faturamento Total (R$)',
    ROUND(AVG(pag.valor), 2) AS 'Ticket Médio (R$)'
FROM pagamento pag
INNER JOIN agendamento a ON pag.id_agendamento = a.id_agendamento
INNER JOIN estabelecimento est ON a.id_estabelecimento = est.id_estabelecimento
WHERE pag.status = 'Pago'
GROUP BY est.id_estabelecimento, est.nome_fantasia
ORDER BY SUM(pag.valor) DESC;
-- Resultado tabular:
-- | Unidade Inanna               | Qtd Pagamentos | Faturamento Total (R$) | Ticket Médio (R$) |
-- | Inanna - Unidade Tirol       | 1              | 1200.00                | 1200.00           |
-- | Inanna - Unidade Ponta Negra | 2              | 1030.00                | 515.00            |
-- | Inanna - Unidade Lagoa Nova  | 1              | 450.00                 | 450.00            |
-- | Inanna - Unidade Petrópolis  | 1              | 220.00                 | 220.00            |

-- Aqui eu vou estar usando o INNER JOIN para cruzar pagamento, agendamento e estabelecimentos; filtro só os pagamentos confirmados com o WHERE; agrupo por unidade com o GROUP BY
-- E aplico três funções de agregação: COUNT para a quantidade de atendimento, SUM para o faturamento total e AVG para o ticket médio, ordenando do maior faturamento para o menor.
-- COUNT é quantos pagamentos aquela unidade recebeu.
-- SUM soma os valores 
-- AVG calcula a média, o ticket médio,quanto em média cada pagamento rendeu.
-- SUM DESC coloca de forma decrescente da que mais faturou para a que menos faturou.
