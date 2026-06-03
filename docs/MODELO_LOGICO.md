# Modelo logico

```mermaid
erDiagram
    USERS ||--o{ ACTIVITIES : possui
    USERS ||--o{ REVOKED_TOKENS : revoga

    USERS {
        bigint id PK
        varchar first_name
        varchar last_name
        date birth_date
        varchar login UK
        varchar password_hash
        timestamp created_at
        timestamp updated_at
    }

    ACTIVITIES {
        bigint id PK
        bigint user_id FK
        varchar title
        text description
        timestamp created_at
        date due_date
        timestamp completed_at
        activity_status status
        timestamp updated_at
    }

    REVOKED_TOKENS {
        bigint id PK
        char token_hash UK
        bigint user_id FK
        timestamp revoked_at
        timestamp expires_at
    }
```

## Relacionamentos

- Um usuario possui varias atividades.
- Uma atividade pertence a apenas um usuario.
- Um usuario pode ter varios tokens revogados depois de logout.

## Regras principais

- `users.login` deve ser unico.
- `activities.status` aceita apenas `aberto` ou `concluida`.
- Atividade concluida precisa ter `completed_at`.
- Atividade aberta nao pode ter `completed_at`.
- Atividades de um usuario sao removidas automaticamente se o usuario for removido.
- Atividade atrasada e calculada quando `status = 'aberto'` e `due_date < CURRENT_DATE`.
