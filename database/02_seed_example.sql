-- Dados de exemplo para testes locais.
-- As senhas abaixo sao geradas com pgcrypto apenas para facilitar testes.
-- No PHP, use password_hash() ao cadastrar usuarios reais.
-- Login: joao.silva | Senha: 123456
-- Login: maria.souza | Senha: 123456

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
