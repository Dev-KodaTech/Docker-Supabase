# Configuração de Portas para Múltiplos Projetos

Este documento explica como configurar portas diferentes para cada projeto Supabase.

## 🎯 Estratégia de Portas

Cada projeto usa um conjunto de 6 portas consecutivas:

| Projeto | Base | API | DB | Studio | Auth | Storage | Realtime |
|---------|------|-----|-----|--------|------|---------|----------|
| Projeto 1 (padrão) | 54320 | 54321 | 54322 | 54323 | 54324 | 54325 | 54326 |
| Projeto 2 | 54330 | 54331 | 54332 | 54333 | 54334 | 54335 | 54336 |
| Projeto 3 | 54340 | 54341 | 54342 | 54343 | 54344 | 54345 | 54346 |
| Projeto 4 | 54350 | 54351 | 54352 | 54353 | 54354 | 54355 | 54356 |

## 📝 Como Configurar

### 1. Editar `supabase/config.toml`

Após criar um novo projeto com `supabase init`, edite o arquivo `supabase/config.toml`:

```toml
# API settings
[api]
enabled = true
# KPS, KPS-PSS, RSA, RSA-PSS, RSA-OAEP, RSA-OAEP-256, ECDSA, EdDSA
port = 54331  # ← MUDAR AQUI (Projeto 2)
schemas = ["public", "storage", "graphql_public"]
extra_search_path = ["public", "extensions"]
max_rows = 1000

# DB settings
[db]
port = 54332  # ← MUDAR AQUI (Projeto 2)
major_version = 15

# Studio settings
[studio]
enabled = true
port = 54333  # ← MUDAR AQUI (Projeto 2)
api_url = "http://localhost:54331"  # ← Usar a porta da API

# Auth settings
[auth]
enabled = true
site_url = "http://localhost:3000"
additional_redirect_urls = ["https://localhost:3000"]
jwt_expiry = 3600
enable_signup = true
# Port configuration
port = 54334  # ← MUDAR AQUI (Projeto 2)

# Storage settings
[storage]
enabled = true
port = 54335  # ← MUDAR AQUI (Projeto 2)

# Realtime settings
[realtime]
enabled = true
port = 54336  # ← MUDAR AQUI (Projeto 2)
```

### 2. Usar o Script Helper

O script `manage-projects.sh` cria automaticamente um arquivo `PORTS.txt` em cada projeto com as portas alocadas:

```bash
./manage-projects.sh create projeto2
cat projeto2/PORTS.txt
```

### 3. Verificar Portas em Uso

```bash
# macOS/Linux
lsof -i :54321-54326

# Ver todas as portas do Supabase
lsof -i | grep 543
```

## 🔍 Verificar Configuração

Após iniciar o projeto, verifique as portas com:

```bash
supabase status
```

Saída esperada:

```
         API URL: http://localhost:54331
          DB URL: postgresql://postgres:postgres@localhost:54332/postgres
      Studio URL: http://localhost:54333
    Inbucket URL: http://localhost:54334
      JWT secret: super-secret-jwt-token-with-at-least-32-characters-long
        anon key: eyJhbGc...
service_role key: eyJhbGc...
```

## 🌐 URLs de Acesso

### Projeto 1 (Padrão)
```
Studio:   http://localhost:54323
API:      http://localhost:54321
Database: postgresql://postgres:postgres@localhost:54322/postgres
```

### Projeto 2
```
Studio:   http://localhost:54333
API:      http://localhost:54331
Database: postgresql://postgres:postgres@localhost:54332/postgres
```

### Projeto 3
```
Studio:   http://localhost:54343
API:      http://localhost:54341
Database: postgresql://postgres:postgres@localhost:54342/postgres
```

## 💡 Dicas

1. **Mantenha um padrão**: Use incrementos de 10 para facilitar (54321, 54331, 54341...)
2. **Documente**: Crie um arquivo `PORTS.txt` em cada projeto
3. **Evite conflitos**: Verifique portas em uso antes de criar novo projeto
4. **Use o script**: O `manage-projects.sh` gerencia portas automaticamente

## 🐛 Troubleshooting

### Erro: "Port already allocated"

```bash
# Ver o que está usando a porta
lsof -i :54322

# Parar todos os containers do Supabase
docker stop $(docker ps -q --filter "name=supabase")

# Ou matar o processo específico
kill -9 <PID>
```

### Erro: "Cannot connect to database"

Verifique se:
1. As portas no `config.toml` estão corretas
2. O Supabase foi iniciado: `supabase status`
3. Não há conflito de portas: `lsof -i :54322`

