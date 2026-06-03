-- Consultas SQL sugeridas para o backend PHP.
-- Troque os nomes :parametro pelos parametros preparados do PDO.

-- Cadastro de usuario
INSERT INTO users (first_name, last_name, birth_date, login, password_hash)
VALUES (:first_name, :last_name, :birth_date, :login, :password_hash)
RETURNING id, first_name, last_name, birth_date, login, created_at;

-- Login: buscar usuario por login e validar senha no PHP com password_verify()
SELECT id, first_name, last_name, birth_date, login, password_hash
FROM users
WHERE login = :login;

-- Listar atividades do usuario autenticado
SELECT
    id,
    title,
    description,
    created_at,
    due_date,
    completed_at,
    status,
    CASE
        WHEN status = 'aberto' AND due_date < CURRENT_DATE THEN TRUE
        ELSE FALSE
    END AS is_overdue
FROM activities
WHERE user_id = :user_id
ORDER BY
    status ASC,
    due_date ASC,
    created_at DESC;

-- Listar somente atividades abertas e atrasadas apos login
SELECT id, title, description, created_at, due_date, status
FROM activities
WHERE user_id = :user_id
  AND status = 'aberto'
  AND due_date < CURRENT_DATE
ORDER BY due_date ASC;

-- Criar atividade
INSERT INTO activities (user_id, title, description, due_date)
VALUES (:user_id, :title, :description, :due_date)
RETURNING id, title, description, created_at, due_date, completed_at, status;

-- Editar atividade do usuario autenticado
UPDATE activities
SET
    title = :title,
    description = :description,
    due_date = :due_date
WHERE id = :activity_id
  AND user_id = :user_id
  AND status = 'aberto'
RETURNING id, title, description, created_at, due_date, completed_at, status;

-- Marcar como concluida
UPDATE activities
SET
    status = 'concluida',
    completed_at = CURRENT_TIMESTAMP
WHERE id = :activity_id
  AND user_id = :user_id
  AND status = 'aberto'
RETURNING id, title, description, created_at, due_date, completed_at, status;

-- Reabrir atividade, caso o grupo queira permitir essa acao
UPDATE activities
SET
    status = 'aberto',
    completed_at = NULL
WHERE id = :activity_id
  AND user_id = :user_id
  AND status = 'concluida'
RETURNING id, title, description, created_at, due_date, completed_at, status;

-- Deletar atividade do usuario autenticado
DELETE FROM activities
WHERE id = :activity_id
  AND user_id = :user_id;

-- Logout com JWT: salvar hash SHA-256 do token ate ele expirar
INSERT INTO revoked_tokens (token_hash, user_id, expires_at)
VALUES (:token_hash, :user_id, :expires_at);

-- Validar se token JWT foi revogado
SELECT EXISTS (
    SELECT 1
    FROM revoked_tokens
    WHERE token_hash = :token_hash
      AND expires_at > CURRENT_TIMESTAMP
) AS is_revoked;

-- Limpeza periodica de tokens expirados
DELETE FROM revoked_tokens
WHERE expires_at <= CURRENT_TIMESTAMP;
