
-- vou remover o banco de dados caso ele ja exista 
-- DROP DATABASE IF EXISTS Inanna;

-- agora vou criar e selecionar meu banco de dados

 -- CREATE DATABASE Inanna;
 -- USE inanna;
 
 CREATE TABLE cliente (
 -- vou colocar  id_cliente como chave primaria, porque é o que vai identificar meu cliente.
 
 id_cliente INT UNSIGNED NOT NULL PRIMARY KEY,
 
 -- Vou colocar nome como meu atributo simples
 
 nome VARCHAR(125) NOT NULL,
 
 -- o CPF vai ser outro atributo simples ja que eu atribui o id_cliente como chave primaria. Descobri que o REGEX funciona como uma máscra ou um filtro de segurança, garante que o texto seja formado apenas por 11 números.
 
CPF CHAR(11) NOT NULL UNIQUE CHECK (CPF REGEXP '^[0-9]{11}$'),
 
 -- Fiz uma pesquisa porque fiquei em dúvida qual tipo de dado eu deveria colocar para quardar a informação da data de nascimento, fiquei entre o INT e o VARCHAR, descobri que é melhor usar o DATE  porqu ele vai me dar um validação automatica, função de data pronta e economia de espaço.
 -- Descobri que o CURRENT_DATE bloqueia datas maiores que o dia de hoje.

data_nascimento DATE NOT NULL,

telefone VARCHAR(20),
 -- Isso serve para colocar o programa fidelidade 
 pontos_fidelidade INT UNSIGNED NOT NULL DEFAULT 0
 );
 
 
 -- Faremos uma outra tabela de email por causa da primeira norma, mantendo a sua atomicidade
 
CREATE TABLE ClienteEmail(
id_cliente INT UNSIGNED NOT NULL,
email VARCHAR(100) NOT NULL,
tipo VARCHAR(20) NOT NULL DEFAULT 'Pessoal',
principal BOOLEAN NOT NULL DEFAULT TRUE,
-- Colocaremos uma chave primaria composta

PRIMARY KEY (id_cliente, email),
-- Agora vamos colocarc a nossa chave estrangeira e referenciar para que ela possa procurar na tabela certa.


CONSTRAINT FK_cliente_email
FOREIGN KEY (id_cliente)
REFERENCES cliente(id_cliente)
ON DELETE CASCADE
);

CREATE TABLE estabelecimento(
id_estabelecimento INT UNSIGNED NOT NULL PRIMARY KEY,
cnpj VARCHAR(14) NOT NULL UNIQUE,
razao_social VARCHAR(150) NOT NULL,
nome_fantasia VARCHAR (100),
telefone VARCHAR(20),
-- vou colocar agora um atributo composto que eu consigo desmembrar ele que é o endereço.
logradouro VARCHAR(150) NOT NULL,
numero VARCHAR(10) NOT NULL,
bairro VARCHAR(60) NOT NULL,
cidade VARCHAR(60) NOT NULL,
uf VARCHAR(2) NOT NULL,
cep VARCHAR(8) NOT NULL
);

CREATE TABLE EstabelecimentoEmail(
id_estabelecimento INT UNSIGNED NOT NULL,
email VARCHAR (100) NOT NULL,
setor VARCHAR(30) NOT NULL DEFAULT 'Atendimento',
ativo BOOLEAN NOT NULL DEFAULT TRUE,

PRIMARY KEY(id_estabelecimento, email),

CONSTRAINT FK_estabelecimento_email
FOREIGN KEY (id_estabelecimento)
REFERENCES estabelecimento(id_estabelecimento)
ON DELETE CASCADE
);

CREATE TABLE profissional(
id_profissional INT UNSIGNED NOT NULL PRIMARY KEY,
nome VARCHAR(150) NOT NULL,
cpf CHAR(11) NOT NULL UNIQUE CHECK (CPF REGEXP '^[0-9]{11}$'),
telefone VARCHAR(20) NOT NULL,
cargo VARCHAR(50) NOT NULL,
status VARCHAR(20) NOT NULL DEFAULT 'Ativo'
);

CREATE TABLE ProfissionalEmail(
id_profissional INT UNSIGNED NOT NULL,
email VARCHAR(100) NOT NULL,
tipo VARCHAR(20) NOT NULL DEFAULT 'Corporativo',
ativo BOOLEAN NOT NULL DEFAULT TRUE,

PRIMARY KEY(id_profissional, email),

CONSTRAINT FK_profissional_email
FOREIGN KEY (id_profissional)
REFERENCES profissional (id_profissional)
ON DELETE CASCADE
);

CREATE TABLE categoria(
id_categoria INT UNSIGNED NOT NULL PRIMARY KEY,
nome VARCHAR(150) NOT NULL UNIQUE,
descricao VARCHAR(150) NOT NULL,
ativa BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE servico(
id_servico INT UNSIGNED NOT NULL PRIMARY KEY,
id_profissional INT UNSIGNED NOT NULL,
id_categoria INT UNSIGNED NOT NULL,
nome VARCHAR(100) NOT NULL,
descricao VARCHAR(150) NOT NULL,
-- eu procurei porque eu nao sabia como colocar so o preço qual tipo seria o melhor e coloquei DECIMAL 
preco DECIMAL(10, 2) NOT NULL CHECK (preco > 0),
-- vou colocar uma referencia ao profissional, até porque não existiria serviço sem profisional.
CONSTRAINT FK_servico_profissional
FOREIGN KEY (id_profissional)
REFERENCES profissional(id_profissional)
ON DELETE CASCADE,

CONSTRAINT FK_servico_categoria
FOREIGN KEY (id_categoria)
REFERENCES categoria(id_categoria)
);

CREATE TABLE agendamento(
id_agendamento INT UNSIGNED NOT NULL PRIMARY KEY,
-- vou colocar datas e horarios separados para facilitar as buscas na agenda
data_agendamento DATE NOT NULL,
horario TIME NOT NULL,
-- Descobri que se usa TEXT caso o cliente queria escrever um texo longo
observacao TEXT NULL,
-- Agora tenho que colocar as minhas chaves estrangeiras

id_cliente INT UNSIGNED NOT NULL,
id_estabelecimento INT UNSIGNED NOT NULL,
id_profissional INT UNSIGNED NOT NULL,
id_servico INT UNSIGNED NOT NULL,
-- agora preciso criar as restrições 
CONSTRAINT FK_agendamento_cliente
         FOREIGN KEY(id_cliente) REFERENCES cliente(id_cliente),
    
CONSTRAINT FK_agendamento_estabelecimento
		  FOREIGN KEY (id_estabelecimento) REFERENCES estabelecimento(id_estabelecimento),
        
CONSTRAINT FK_agendamento_profissional
			FOREIGN KEY (id_profissional) REFERENCES profissional(id_profissional),
            
	CONSTRAINT FK_agendamento_servico
            FOREIGN KEY (id_servico) REFERENCES servico (id_servico)
            );
            
CREATE TABLE pagamento(
id_pagamento INT UNSIGNED NOT NULL PRIMARY KEY,
-- aqui preciso colocar um valor com precisão de centavos 
valor DECIMAL (10,2) NOT NULL CHECK (valor > 0),
data_pagamento DATE NOT NULL,
forma_pagamento VARCHAR(30) NOT NULL,
CONSTRAINT chk_forma_pagamento CHECK (forma_pagamento IN ('Cartão de Crédito', 'Cartão de Débito', 'Pix', 'Dinheiro')),
status VARCHAR(20) NOT NULL DEFAULT 'Pendente',
CONSTRAINT chk_status_pagamento CHECK (status IN ('Pendente', 'Pago', 'Reembolsado', 'Cancelado')),
-- vai ficar vinculado com a fidelidade
pontos_gerados INT UNSIGNED NOT NULL DEFAULT 0,

-- agora eu vou colocar o relacionamento com o a gendamento, porque cada pagamento pertence a um agendamento
id_agendamento INT UNSIGNED NOT NULL,

CONSTRAINT FK_pagamento_agendamento
FOREIGN KEY (id_agendamento) REFERENCES agendamento (id_agendamento)
ON DELETE CASCADE
);

-- Etapa 1: Evolução da estrutura do banco (ALTER TABLE)

-- Alteração 1: Tabela agendamento
-- Regra de negócio: A gestão precisou acompanhar o ciclo de vida do atendimento
-- (se foi apenas agendado, concluído ou cancelado) e também corrigir o nome/tamanho
-- da coluna de observação para comportar anotações mais detalhadas de triagem.
ALTER TABLE agendamento
    ADD COLUMN status_agendamento VARCHAR(20) NOT NULL DEFAULT 'Agendado'
    CHECK (status_agendamento IN ('Agendado', 'Concluído', 'Cancelado', 'Não Compareceu'));

ALTER TABLE agendamento
    MODIFY COLUMN horario TIME NOT NULL;

-- Alteração 2: Tabela cliente
-- Regra de negócio: Para campanhas de reativação e auditoria cadastral,
-- a clínica passou a registrar se o cliente está ativo e a data da última atualização.
ALTER TABLE cliente
    ADD COLUMN ativo BOOLEAN NOT NULL DEFAULT TRUE,
    ADD COLUMN data_ultima_atualizacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP;

-- Regra de negócio: Alguns clientes informam nomes compostos longos ou nome social,
-- exigindo ampliar o limite da coluna nome de VARCHAR(125) para VARCHAR(180).
ALTER TABLE cliente
    MODIFY COLUMN nome VARCHAR(180) NOT NULL;

-- Aqui eu estou verificando se o cliente realmente compareceu ao atendimento, se o cadastro ainda está ativo e quando foi atualizado pela ultima ve. Também aumentei o campo de nome para aceitar nomes 
-- Compostoslongos ou nome social, tudo usando ALTER TABLE sem precisar apagar o banco nem perder os dados antigos.


-- 5. INSERÇÃO DE DADOS (DML) - POVOAMENTO DO BANCO DE DADOS (CLÍNICA INANNA)


-- Cenário 1 — Configuração Inicial das Unidades e Contatos (Dados Base):
-- Antes de abrir as portas, a rede Inanna cadastrou suas 5 unidades físicas em Natal/RN e seus respectivos e-mails de atendimento.

-- Inserindo Estabelecimentos (Clínicas/Unidades)
INSERT INTO estabelecimento (id_estabelecimento, cnpj, razao_social, nome_fantasia, telefone, logradouro, numero, bairro, cidade, uf, cep) VALUES
(10, '12345678000199', 'Inanna Estetica Corporea Ltda', 'Inanna - Unidade Ponta Negra', '8432194001', 'Avenida Engenheiro Roberto Freire', '2920', 'Ponta Negra', 'Natal', 'RN', '59090000'),
(20, '98765432000188', 'Inanna Estetica Facial Ltda', 'Inanna - Unidade Tirol', '8432194002', 'Avenida Hermes da Fonseca', '1150', 'Tirol', 'Natal', 'RN', '59020000'),
(30, '11222333000144', 'Inanna Estetica Petropolis Ltda', 'Inanna - Unidade Petrópolis', '8432194003', 'Avenida Afonso Pena', '640', 'Petrópolis', 'Natal', 'RN', '59020100'),
(40, '22333444000155', 'Inanna Estetica Lagoa Nova Ltda', 'Inanna - Unidade Lagoa Nova', '8432194004', 'Avenida Senador Salgado Filho', '1800', 'Lagoa Nova', 'Natal', 'RN', '59056000'),
(50, '33444555000166', 'Inanna Estetica Capim Macio Ltda', 'Inanna - Unidade Capim Macio', '8432194005', 'Avenida Ayrton Senna', '950', 'Capim Macio', 'Natal', 'RN', '59080100');

-- Inserindo E-mails dos Estabelecimentos
INSERT INTO EstabelecimentoEmail (id_estabelecimento, email, setor, ativo) VALUES
(10, 'pontanegra@inannaestetica.com', 'Recepção', TRUE),
(20, 'tirol@inannaestetica.com', 'Recepção', TRUE),
(30, 'petropolis@inannaestetica.com', 'Agendamentos', TRUE),
(40, 'lagoanova@inannaestetica.com', 'Recepção', TRUE),
(50, 'capimmacio@inannaestetica.com', 'Financeiro', TRUE);


-- Cenário 2 — Contratação da Equipe de Especialistas:
-- Para iniciar os atendimentos, a clínica contratou 5 profissionais especializados e criou seus e-mails corporativos.

-- Inserindo Profissionais (Especialistas da Clínica)
INSERT INTO profissional (id_profissional, nome, cpf, telefone, cargo, status) VALUES
(100, 'Dra. Beatriz Pinheiro', '44455566677', '84995554444', 'Biomédica Esteta', 'Ativo'),
(200, 'Dr. Thiago Medeiros', '55566677788', '84994443333', 'Dermatologista', 'Ativo'),
(300, 'Carla Vieira', '66677788899', '84993332222', 'Esteticista', 'Ativo'),
(400, 'Fernanda Lima', '77788899900', '84992221111', 'Fisioterapeuta Dermatofuncional', 'Ativo'),
(500, 'Dr. Rafael Costa', '88899900011', '84991110000', 'Tricologista', 'Ativo');

-- Inserindo E-mails dos Profissionais
INSERT INTO ProfissionalEmail (id_profissional, email, tipo, ativo) VALUES
(100, 'dra.beatriz@inanna.com', 'Corporativo', TRUE),
(200, 'dr.thiago@inanna.com', 'Corporativo', TRUE),
(300, 'carla.estetica@inanna.com', 'Corporativo', TRUE),
(400, 'fernanda.fisio@inanna.com', 'Corporativo', TRUE),
(500, 'dr.rafael@inanna.com', 'Corporativo', TRUE);


-- Cenário 3 — Montagem do Catálogo de Categorias e Serviços:
-- A diretoria definiu as 5 grandes categorias de tratamento da clínica e cadastrou os 5 procedimentos iniciais com seus valores e responsáveis técnicos.

-- Inserindo Categorias de Serviços
INSERT INTO categoria (id_categoria, nome, descricao, ativa) VALUES
(1, 'Facial', 'Procedimentos voltados para o cuidado e rejuvenescimento do rosto', TRUE),
(2, 'Corporal', 'Procedimentos voltados para redução de medidas e contorno corporal', TRUE),
(3, 'Injetáveis', 'Aplicação de toxinas e preenchedores estéticos', TRUE),
(4, 'Capilar', 'Tratamentos para fortalecimento e saúde do couro cabeludo', TRUE),
(5, 'Laser e Depilação', 'Procedimentos com tecnologia a laser de alta precisão', TRUE);

-- Inserindo Serviços (Associados aos seus respectivos Profissionais executores)
INSERT INTO servico (id_servico, id_profissional, id_categoria, nome, descricao, preco) VALUES
(501, 300, 1, 'Limpeza de Pele Profunda', 'Extração de impurezas, hidratação e peeling de diamante', 180.00),
(502, 100, 3, 'Aplicação de Toxina Botulínica', 'Aplicação de botox na região da testa e olhos (por região)', 850.00),
(503, 200, 3, 'Preenchimento Labial', 'Escultura e volume labial com ácido hialurônico (1ml)', 1200.00),
(504, 400, 2, 'Drenagem Linfática Método Renata', 'Massagem corporal para redução de retenção de líquidos', 220.00),
(505, 500, 4, 'Intradermoterapia Capilar', 'Aplicação de vitaminas diretamente no couro cabeludo', 450.00);


-- Cenário 4 — Inauguração e Cadastro dos Primeiros Clientes:
-- Na primeira semana de funcionamento, cinco clientes realizaram o cadastro no sistema e informaram seus endereços de e-mail para receber confirmações.

-- Inserindo Clientes (1FN: Endereço Atômico)
INSERT INTO cliente (id_cliente, nome, CPF, data_nascimento, telefone) VALUES
(1, 'Juliana Mendes Rocha', '11122233344', '1995-05-12', '84998887777'),
(2, 'Mariana Costa Souza', '22233344455', '1988-10-22', '84997776666'),
(3, 'Lucas Almeida Santos', '33344455566', '2000-02-15', '84996665555'),
(4, 'Camila Ferreira Dias', '44411122233', '1992-08-30', '84995551234'),
(5, 'Pedro Henrique Alves', '55522233344', '1985-12-05', '84994445678');

-- Inserindo E-mails dos Clientes (1FN: Atributo Multivalorado resolvido)
INSERT INTO ClienteEmail (id_cliente, email, tipo, principal) VALUES
(1, 'juliana.mendes@email.com', 'Pessoal', TRUE),
(1, 'juliana.pessoal@email.com', 'Secundário', FALSE), -- Juliana com 2 e-mails cadastrados
(2, 'mariana.costa@email.com', 'Pessoal', TRUE),
(4, 'camila.dias@email.com', 'Trabalho', TRUE),
(5, 'pedro.alves@email.com', 'Pessoal', TRUE);
-- Lucas Almeida (id_cliente 3) escolheu não cadastrar e-mail.


-- Cenário 5 — Primeiros Agendamentos e Movimentação Financeira:
-- Com o sistema em operação, os clientes agendaram seus procedimentos nas unidades de Natal e efetuaram os pagamentos via Pix e Cartão.

-- Inserindo Agendamentos (Conectando Cliente, Unidade, Profissional e Serviço)
INSERT INTO agendamento (id_agendamento, data_agendamento, horario, observacao, id_cliente, id_estabelecimento, id_profissional, id_servico) VALUES
(1001, '2026-11-10', '14:00:00', 'Cliente informou ter pele muito sensível.', 1, 10, 300, 501),
(1002, '2026-11-10', '15:30:00', NULL, 1, 10, 100, 502), -- Juliana fará dois procedimentos no mesmo dia!
(1003, '2026-11-11', '10:00:00', 'Retorno de procedimento anterior.', 2, 20, 200, 503),
(1004, '2026-11-12', '09:00:00', 'Primeira sessão do pacote corporal.', 4, 30, 400, 504),
(1005, '2026-11-12', '16:00:00', 'Avaliação de queda capilar.', 5, 40, 500, 505);

-- Inserindo Pagamentos (Financeiro atrelado rigorosamente aos centavos do DECIMAL)
INSERT INTO pagamento (id_pagamento, valor, data_pagamento, forma_pagamento, status, id_agendamento) VALUES
(9001, 180.00, '2026-11-10', 'Pix', 'Pago', 1001),
(9002, 850.00, '2026-11-10', 'Cartão de Crédito', 'Pago', 1002),
(9003, 1200.00, '2026-11-11', 'Pix', 'Pendente', 1003),
(9004, 220.00, '2026-11-12', 'Cartão de Débito', 'Pago', 1004),
(9005, 450.00, '2026-11-12', 'Dinheiro', 'Pago', 1005);


-- Cenário 6 — Auditoria e Atualização Cadastral/Operacional
-- 1. Atualiza pontos de fidelidade da Juliana após pagamentos confirmados
UPDATE cliente
SET pontos_fidelidade = 103
WHERE id_cliente = 1;

-- 2. Atualiza telefone de contato da Mariana
UPDATE cliente
SET telefone = '84999990001'
WHERE id_cliente = 2;

-- 3. Atualiza status cadastral de Lucas para inativo antes da análise de expurgo
UPDATE cliente
SET ativo = FALSE
WHERE id_cliente = 3;

-- 4. Marca agendamento 1001 como Concluído
UPDATE agendamento
SET status_agendamento = 'Concluído'
WHERE id_agendamento = 1001;

-- 5. Marca agendamento 1002 como Concluído
UPDATE agendamento
SET status_agendamento = 'Concluído'
WHERE id_agendamento = 1002;

-- 6. Marca agendamento 1004 como Concluído
UPDATE agendamento
SET status_agendamento = 'Concluído'
WHERE id_agendamento = 1004;

-- 7. Atualiza pontos gerados do pagamento 9001 e baixa o pagamento 9003 (Pago)
UPDATE pagamento
SET pontos_gerados = 18
WHERE id_pagamento = 9001;

UPDATE pagamento
SET status = 'Pago', pontos_gerados = 120
WHERE id_pagamento = 9003;

-- 8. Reajusta preço da Limpeza de Pele Profunda
UPDATE servico
SET preco = 210.00
WHERE id_servico = 501;


-- =====================================================================
-- Cenário 7 — Expurgo de Registros Inválidos (3 DELETES)
-- =====================================================================

-- 1. Remove cliente sem movimentação nem e-mail cadastrado (Lucas Almeida)
DELETE FROM cliente
WHERE id_cliente = 3;

-- 2. Remove e-mail secundário obsoleto da cliente Juliana
DELETE FROM ClienteEmail
WHERE id_cliente = 1 AND email = 'juliana.pessoal@email.com';

-- 3. Remove categoria sem nenhum serviço vinculado
DELETE FROM categoria
WHERE id_categoria = 5;


-- CONSULTAS DEMONSTRATIVAS DAS FORMAS NORMAIS E RELACIONAMENTOS (DQL)



-- DEMONSTRAÇÃO DA 1FN (Consulta de Atributos Multivalorados)
-- Exibe todos os e-mails associados à cliente Juliana Mendes.

SELECT 
    c.nome AS 'cliente',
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


-- INVESTIGAÇÃO PARA SANEAMENTO (UPDATES)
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
WHERE id_pagamento IN (9001, 9003);
-- Resultado encontrado:
-- (9001, 180.00, 'Pago', 0, 1001)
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
LEFT JOIN servico  ON c.id_categoria = s.id_categoria
WHERE c.id_categoria = 5;
-- Resultado encontrado:
-- (5, 'Laser e Depilação', NULL)
-- Dependência: 0 serviços vinculados, exclusão direta segura.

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
-- | ID   | Data       | Cliente              | Unidade                   | Profissional          | Serviço                        | Valor (R$) | Status    |
-- | 1005 | 12/11/2026 | Pedro Henrique Alves | Inanna - Unidade Lagoa Nova | Dr. Rafael Costa    | Intradermoterapia Capilar      | 450.00     | Agendado  |
-- | 1004 | 12/11/2026 | Camila Ferreira Dias | Inanna - Unidade Petrópolis | Fernanda Lima       | Drenagem Linfática Método Renata | 220.00   | Concluído |
-- | 1003 | 11/11/2026 | Mariana Costa Souza  | Inanna - Unidade Tirol    | Dr. Thiago Medeiros   | Preenchimento Labial           | 1200.00    | Agendado  |
-- | 1002 | 10/11/2026 | Juliana Mendes Rocha | Inanna - Unidade Ponta Negra | Dra. Beatriz Pinheiro | Aplicação de Toxina Botulínica | 850.00   | Concluído |
-- | 1001 | 10/11/2026 | Juliana Mendes Rocha | Inanna - Unidade Ponta Negra | Carla Vieira        | Limpeza de Pele Profunda       | 180.00     | Concluído |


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
--  Aqui eu vou estar usando o INNER JOIN para cruzar pagamento, agendamento e estabelecimentos; filtro só os pagamentos confirmados com o WHERE; agrupo por unidade com o GROUP BY
-- E aplico três funções de agregação: COUNT para a quantidade de atendimento, SUM para o faturamento total e AVG para o ticket médio, ordenando do maior faturamento para o menor.
-- COUNT é quantos pagamentos aquela unidade recebeu.
-- SUM soma os valores 
-- AVG calcula a média, o ticket médio,quanto em média cada pagamento rendeu.
-- SUM DESC coloca de forma decrescente da que mais faturou para a que menos faturou.
