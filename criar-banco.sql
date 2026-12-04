-- Cria as tabelas da API Minhas Finanças no PostgreSQL.
-- Rode conectado ao banco "minhasfinancas" (veja o README).
-- As colunas seguem as entidades Usuario e Lancamento (schema "financas").

CREATE SCHEMA IF NOT EXISTS financas;

CREATE TABLE IF NOT EXISTS financas.usuario (
    id    BIGSERIAL    PRIMARY KEY,
    nome  VARCHAR(150),
    email VARCHAR(100) NOT NULL UNIQUE,
    senha VARCHAR(100) NOT NULL              -- hash BCrypt (60 caracteres)
);

CREATE TABLE IF NOT EXISTS financas.lancamento (
    id            BIGSERIAL     PRIMARY KEY,
    descricao     VARCHAR(100)  NOT NULL,
    mes           INTEGER       NOT NULL CHECK (mes BETWEEN 1 AND 12),
    ano           INTEGER       NOT NULL,
    valor         NUMERIC(16,2) NOT NULL,
    tipo          VARCHAR(20)   NOT NULL CHECK (tipo IN ('RECEITA', 'DESPESA')),
    status        VARCHAR(20)   NOT NULL CHECK (status IN ('PENDENTE', 'CANCELADO', 'EFETIVADO')),
    id_usuario    BIGINT        NOT NULL REFERENCES financas.usuario (id),
    data_cadastro DATE          DEFAULT CURRENT_DATE
);
