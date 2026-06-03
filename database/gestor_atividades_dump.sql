-- Dump completo PostgreSQL - Gestor de Atividades
-- Contem estrutura e dados de exemplo.

CREATE EXTENSION IF NOT EXISTS pgcrypto;

DROP TABLE IF EXISTS revoked_tokens;
DROP TABLE IF EXISTS activities;
DROP TABLE IF EXISTS users;
DROP TYPE IF EXISTS activity_status;

CREATE TYPE activity_status AS ENUM ('aberto', 'concluida');

CREATE TABLE users (
    id BIGSERIAL PRIMARY KEY,
    first_name VARCHAR(80) NOT NULL,
    last_name VARCHAR(120) NOT NULL,
    birth_date DATE NOT NULL,
    login VARCHAR(80) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT users_login_min_length CHECK (char_length(login) >= 3),
    CONSTRAINT users_password_hash_not_empty CHECK (char_length(password_hash) >= 20)
);

CREATE TABLE activities (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title VARCHAR(120) NOT NULL,
    description TEXT,
    created_at TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    due_date DATE NOT NULL,
    completed_at TIMESTAMP WITHOUT TIME ZONE,
    status activity_status NOT NULL DEFAULT 'aberto',
    updated_at TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT activities_title_min_length CHECK (char_length(title) >= 3),
    CONSTRAINT activities_completed_at_required CHECK (
        (status = 'concluida' AND completed_at IS NOT NULL)
        OR (status = 'aberto' AND completed_at IS NULL)
    )
);

CREATE TABLE revoked_tokens (
    id BIGSERIAL PRIMARY KEY,
    token_hash CHAR(64) NOT NULL UNIQUE,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    revoked_at TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    expires_at TIMESTAMP WITHOUT TIME ZONE NOT NULL
);

CREATE INDEX idx_activities_user_id ON activities(user_id);
CREATE INDEX idx_activities_user_status ON activities(user_id, status);
CREATE INDEX idx_activities_open_due_date ON activities(user_id, due_date)
    WHERE status = 'aberto';
CREATE INDEX idx_revoked_tokens_expires_at ON revoked_tokens(expires_at);

CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_users_updated_at
BEFORE UPDATE ON users
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_activities_updated_at
BEFORE UPDATE ON activities
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

COMMENT ON TABLE users IS 'Usuarios cadastrados na aplicacao.';
COMMENT ON COLUMN users.password_hash IS 'Hash da senha gerado pelo PHP com password_hash(). Nunca salvar senha pura.';
COMMENT ON TABLE activities IS 'Atividades pessoais de cada usuario.';
COMMENT ON COLUMN activities.due_date IS 'Data prevista de conclusao da atividade.';
COMMENT ON COLUMN activities.completed_at IS 'Preenchida somente quando a atividade esta concluida.';
COMMENT ON TABLE revoked_tokens IS 'Tokens JWT invalidados no logout antes do vencimento.';

INSERT INTO users (first_name, last_name, birth_date, login, password_hash)
VALUES
    (
        'Joao',
        'Silva',
        '2001-04-15',
        'joao.silva',
        crypt('123456', gen_salt('bf'))
    ),
    (
        'Maria',
        'Souza',
        '2002-08-22',
        'maria.souza',
        crypt('123456', gen_salt('bf'))
    );

INSERT INTO activities (user_id, title, description, due_date, status)
VALUES
    (
        1,
        'Preparar tela principal',
        'Listar atividades do usuario autenticado e atualizar status apos acoes.',
        CURRENT_DATE + INTERVAL '5 days',
        'aberto'
    ),
    (
        1,
        'Revisar atividades atrasadas',
        'Exemplo de atividade vencida para o frontend sinalizar apos login.',
        CURRENT_DATE - INTERVAL '2 days',
        'aberto'
    ),
    (
        2,
        'Montar apresentacao',
        'Explicar arquitetura, banco de dados e dificuldades encontradas.',
        CURRENT_DATE + INTERVAL '8 days',
        'aberto'
    );

INSERT INTO activities (user_id, title, description, due_date, completed_at, status)
VALUES
    (
        1,
        'Criar modelagem do banco',
        'Definir usuarios, atividades e regras principais.',
        CURRENT_DATE,
        CURRENT_TIMESTAMP,
        'concluida'
    );
