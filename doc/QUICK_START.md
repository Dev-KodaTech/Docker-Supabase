# 🚀 Guia Rápido - Supabase CLI Docker

## Início Rápido (1 Projeto)

```bash
# 1. Iniciar container
docker compose up -d --build

# 2. Acessar container
docker compose exec supabase-cli bash

# 3. Iniciar Supabase
supabase init
supabase start

# 4. Ver credenciais
supabase status

# 5. Acessar Studio
# Abrir: http://localhost:54323
```

## Múltiplos Projetos (Mesma Máquina)

### Método 1: Diretórios Diferentes + Portas Diferentes

```bash
# Dentro do container
cd /app

# Projeto 1 (portas padrão: 54321-54326)
mkdir projeto1 && cd projeto1
supabase init
supabase start

# Projeto 2 (portas customizadas: 54331-54336)
cd /app
mkdir projeto2 && cd projeto2
supabase init

# Editar config.toml para mudar portas
nano supabase/config.toml
# Mudar: api.port=54331, db.port=54332, studio.port=54333, etc.

supabase start
```

### Método 2: Containers Separados

```bash
# 1. Usar docker-compose.multi.yaml
docker compose -f docker-compose.multi.yaml up -d

# 2. Acessar cada projeto
docker compose -f docker-compose.multi.yaml exec supabase-projeto1 bash
docker compose -f docker-compose.multi.yaml exec supabase-projeto2 bash

# 3. Em cada container, iniciar o Supabase
supabase init
supabase start
```

## Comandos Essenciais

```bash
# Ver status
supabase status

# Parar serviços
supabase stop

# Ver logs
supabase logs

# Resetar banco (aplica migrations)
supabase db reset

# Criar migration
supabase migration new nome

# Gerar tipos TypeScript
supabase gen types typescript --local > types/supabase.ts

# Acessar PostgreSQL
supabase db shell
```

## Portas por Projeto

### Projeto 1 (Padrão)
- Studio: http://localhost:54323
- API: http://localhost:54321
- DB: localhost:54322

### Projeto 2 (Customizado)
- Studio: http://localhost:54333
- API: http://localhost:54331
- DB: localhost:54332

## Troubleshooting Rápido

```bash
# Porta em uso?
docker stop $(docker ps -q --filter "name=supabase")

# Limpar tudo
docker compose down -v
docker stop $(docker ps -q --filter "name=supabase")
docker rm $(docker ps -aq --filter "name=supabase")

# Recomeçar
docker compose up -d --build
```

## Conectar ao Projeto Local (Código)

```typescript
import { createClient } from '@supabase/supabase-js'

// Projeto 1
const supabase1 = createClient(
  'http://localhost:54321',
  'eyJhbGc...' // Ver com: supabase status
)

// Projeto 2
const supabase2 = createClient(
  'http://localhost:54331',
  'eyJhbGc...' // Ver com: supabase status no projeto2
)
```

## Credenciais Padrão

```
PostgreSQL:
  Host: localhost
  Port: 54322 (projeto1) ou 54332 (projeto2)
  User: postgres
  Password: postgres
  Database: postgres

API Keys: Ver com 'supabase status'
```

## Links Úteis

- 📖 [README Completo](./README.md)
- 🌐 [Supabase Docs](https://supabase.com/docs)
- 🐙 [Supabase CLI GitHub](https://github.com/supabase/cli)

