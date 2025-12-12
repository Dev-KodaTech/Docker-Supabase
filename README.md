# Supabase CLI Docker Container

Este projeto fornece um container Docker com Supabase CLI pré-instalado, permitindo desenvolvimento local completo do Supabase.

## 📋 Índice

- [Início Rápido](#-início-rápido)
- [Comandos Úteis](#-comandos-úteis-do-supabase-cli)
- [Múltiplos Projetos](#-trabalhando-com-múltiplos-projetos)
- [Portas e Acesso](#-portas-e-acesso)
- [Configuração Avançada](#-configuração-avançada)
- [Troubleshooting](#-troubleshooting)

## 📚 Documentos Adicionais

- **[QUICK_START.md](./doc/QUICK_START.md)** - Guia rápido de referência com comandos essenciais
- **[EXAMPLES.md](./doc/EXAMPLES.md)** - Exemplos práticos (blog, e-commerce, chat, etc.)
- **[PORTS_CONFIG.md](./doc/PORTS_CONFIG.md)** - Guia completo de configuração de portas
- **[CHANGELOG.md](./doc/CHANGELOG.md)** - Histórico de mudanças e funcionalidades
- **[docker-compose.multi.yaml](./doc/docker-compose.multi.yaml)** - Configuração para múltiplos projetos
- **[manage-projects.sh](./script/manage-projects.sh)** - Script helper para gerenciar projetos

## 🚀 Início Rápido

### 1. Build e iniciar o container

```bash
docker compose up -d --build
```

### 2. Acessar o container

```bash
docker compose exec supabase-cli bash
```

### 3. Iniciar seu primeiro projeto

```bash
# Dentro do container
supabase init
supabase start
```

### 4. Acessar o Supabase Studio

Abra no navegador: **http://localhost:54323**

## 📚 Comandos Úteis do Supabase CLI

### Gerenciamento de Projetos

```bash
# Ver status dos serviços
supabase status

# Parar todos os serviços
supabase stop

# Reiniciar serviços
supabase stop && supabase start

# Ver logs
supabase logs
```

### Banco de Dados

```bash
# Criar uma nova migration
supabase migration new nome_da_migration

# Aplicar migrations localmente
supabase db reset

# Aplicar migrations no projeto remoto
supabase db push

# Baixar schema do projeto remoto
supabase db pull

# Acessar o PostgreSQL via CLI
supabase db shell
```

### Desenvolvimento

```bash
# Gerar tipos TypeScript
supabase gen types typescript --local > types/supabase.ts

# Executar testes
supabase test db

# Ver diferenças de schema
supabase db diff
```

## 🗂️ Trabalhando com Múltiplos Projetos

Você pode gerenciar múltiplos projetos Supabase de diferentes formas:

### 🛠️ Script Helper (Recomendado)

Use o script `manage-projects.sh` para facilitar o gerenciamento:

```bash
# Listar projetos
./manage-projects.sh list

# Criar novo projeto
./manage-projects.sh create meu-app

# Ver portas alocadas
./manage-projects.sh ports meu-app

# Iniciar projeto
./manage-projects.sh start meu-app

# Ver status
./manage-projects.sh status meu-app

# Abrir shell no projeto
./manage-projects.sh shell meu-app

# Ver ajuda completa
./manage-projects.sh help
```

### Opção 1: Múltiplos Diretórios (Recomendado para poucos projetos)

```bash
# Dentro do container
cd /app

# Projeto 1
mkdir projeto1 && cd projeto1
supabase init
# Edite supabase/config.toml para usar portas padrão (54321-54326)
supabase start

# Projeto 2 (em outra sessão do terminal)
mkdir projeto2 && cd projeto2
supabase init
# Edite supabase/config.toml para usar portas diferentes (54331-54336)
supabase start
```

**Configuração de portas para Projeto 2** (`projeto2/supabase/config.toml`):

```toml
[api]
enabled = true
port = 54331

[db]
port = 54332

[studio]
enabled = true
port = 54333

[auth]
enabled = true
port = 54334

[storage]
enabled = true
port = 54335

[realtime]
enabled = true
port = 54336
```

### Opção 2: Múltiplos Containers (Recomendado para muitos projetos)

Use o arquivo `docker-compose.multi.yaml` já incluído no projeto:

```yaml
services:
  supabase-projeto1:
    build:
      context: .
      dockerfile: dockerfile
    container_name: supabase-projeto1
    volumes:
      - ./projeto1:/app/supabase
      - supabase-cache-1:/root/.cache
      - /var/run/docker.sock:/var/run/docker.sock
    network_mode: "host"
    environment:
      - PROJECT_NAME=projeto1
    stdin_open: true
    tty: true
    restart: unless-stopped

  supabase-projeto2:
    build:
      context: .
      dockerfile: dockerfile
    container_name: supabase-projeto2
    volumes:
      - ./projeto2:/app/supabase
      - supabase-cache-2:/root/.cache
      - /var/run/docker.sock:/var/run/docker.sock
    network_mode: "host"
    environment:
      - PROJECT_NAME=projeto2
    stdin_open: true
    tty: true
    restart: unless-stopped

volumes:
  supabase-cache-1:
    driver: local
  supabase-cache-2:
    driver: local
```

**Uso:**

```bash
# Subir todos os projetos
docker compose -f docker-compose.multi.yaml up -d

# Acessar projeto específico
docker compose -f docker-compose.multi.yaml exec supabase-projeto1 bash
docker compose -f docker-compose.multi.yaml exec supabase-projeto2 bash
```

### Opção 3: Projetos Remotos (Supabase Cloud)

```bash
# Fazer login
supabase login

# Listar projetos disponíveis
supabase projects list

# Linkar com projeto remoto
supabase link --project-ref seu-project-ref

# Trabalhar com o projeto remoto
supabase db pull    # Baixar schema
supabase db push    # Enviar migrations
```

## 🌐 Portas e Acesso

### Portas Padrão (Projeto 1)

| Serviço | Porta | URL |
|---------|-------|-----|
| **Studio** | 54323 | http://localhost:54323 |
| **API Gateway** | 54321 | http://localhost:54321 |
| **PostgreSQL** | 54322 | postgresql://postgres:postgres@localhost:54322/postgres |
| **Auth** | 54324 | http://localhost:54324 |
| **Storage** | 54325 | http://localhost:54325 |
| **Realtime** | 54326 | ws://localhost:54326 |

### Credenciais Padrão

```bash
# PostgreSQL
Usuario: postgres
Senha: postgres
Database: postgres

# Supabase Studio
Email: (não requer login local)

# API Keys (ver com: supabase status)
anon key: eyJhbGc...
service_role key: eyJhbGc...
```

## 📁 Estrutura de Arquivos

### Projeto Único

```
Docker-Supabase/
├── dockerfile                  # Imagem Docker com Supabase CLI
├── docker-compose.yaml         # Configuração do container
├── docker-compose.multi.yaml   # Configuração para múltiplos projetos
├── manage-projects.sh          # Script helper (executável)
├── .gitignore                  # Arquivos ignorados pelo Git
├── README.md                   # Esta documentação
├── QUICK_START.md              # Guia rápido
├── PORTS_CONFIG.md             # Guia de configuração de portas
│
└── supabase/                   # Projeto Supabase padrão
    ├── config.toml             # Configurações do projeto
    ├── migrations/             # Migrations SQL
    │   └── 20231201000000_initial.sql
    ├── functions/              # Edge Functions
    │   └── hello/
    │       └── index.ts
    ├── seed.sql                # Dados iniciais
    └── .gitignore
```

### Múltiplos Projetos

```
Docker-Supabase/
├── dockerfile
├── docker-compose.yaml
├── docker-compose.multi.yaml
├── manage-projects.sh
│
├── supabase/                   # Projeto 1 (padrão)
│   ├── config.toml             # Portas: 54321-54326
│   └── migrations/
│
├── projeto1/                   # Projeto 2
│   ├── PORTS.txt               # Documentação de portas
│   └── supabase/
│       ├── config.toml         # Portas: 54331-54336
│       └── migrations/
│
├── projeto2/                   # Projeto 3
│   ├── PORTS.txt
│   └── supabase/
│       ├── config.toml         # Portas: 54341-54346
│       └── migrations/
│
└── projeto3/                   # Projeto 4
    ├── PORTS.txt
    └── supabase/
        ├── config.toml         # Portas: 54351-54356
        └── migrations/
```

## 🔧 Configuração Avançada

### Variáveis de Ambiente

Crie um arquivo `.env` na raiz do projeto:

```bash
# Token de acesso Supabase (para projetos remotos)
SUPABASE_ACCESS_TOKEN=seu_token_aqui

# Configurações customizadas
POSTGRES_PASSWORD=sua_senha_segura
JWT_SECRET=seu_jwt_secret
```

### Customizar Configurações

Edite `supabase/config.toml` para ajustar:

```toml
# Alterar versões dos serviços
[db]
major_version = 15

# Habilitar/desabilitar serviços
[auth]
enabled = true
[storage]
enabled = true
[realtime]
enabled = true

# Configurar SMTP para emails
[auth.email]
enable_signup = true
double_confirm_changes = true
```

### Conectar a Projeto Remoto

```bash
# 1. Obter token em: https://app.supabase.com/account/tokens
# 2. Fazer login
supabase login

# 3. Linkar com projeto
supabase link --project-ref seu-project-ref

# 4. Sincronizar
supabase db pull    # Baixar schema remoto
supabase db push    # Enviar migrations locais
```

### Backup e Restore

```bash
# Backup do banco de dados
supabase db dump -f backup.sql

# Restore
supabase db reset
psql -h localhost -p 54322 -U postgres -d postgres -f backup.sql
```

## 🐛 Troubleshooting

### Erro: "Port already allocated"

**Problema:** Porta já está em uso.

**Solução:**
```bash
# Ver o que está usando a porta
lsof -i :54322

# Parar containers do Supabase
docker stop $(docker ps -q --filter "name=supabase")

# Ou mudar a porta no config.toml
```

### Erro: "Cannot connect to Docker daemon"

**Problema:** Container não consegue acessar o Docker.

**Solução:**
```bash
# Verificar se o socket está montado corretamente
docker compose exec supabase-cli ls -la /var/run/docker.sock

# Deve aparecer: srw-rw---- 1 root docker
```

### Limpar Cache e Recomeçar

```bash
# Parar tudo
docker compose down -v

# Limpar containers do Supabase
docker stop $(docker ps -q --filter "name=supabase")
docker rm $(docker ps -aq --filter "name=supabase")

# Limpar volumes
docker volume prune -f

# Rebuild
docker compose up -d --build
```

### Verificar Logs

```bash
# Logs do container CLI
docker compose logs -f supabase-cli

# Logs dos serviços Supabase
docker compose exec supabase-cli bash
supabase logs
```

## 🛑 Gerenciamento de Containers

### Parar o container

```bash
docker compose down
```

### Parar e remover volumes

```bash
docker compose down -v
```

### Reiniciar container

```bash
docker compose restart
```

### Ver status

```bash
docker compose ps
```

## 📖 Recursos Úteis

### Documentação Oficial

- [Supabase CLI Docs](https://supabase.com/docs/guides/cli)
- [Supabase Local Development](https://supabase.com/docs/guides/cli/local-development)
- [Self-Hosting Guide](https://supabase.com/docs/guides/self-hosting)

### Exemplos de Código

```typescript
// Conectar ao Supabase local
import { createClient } from '@supabase/supabase-js'

const supabaseUrl = 'http://localhost:54321'
const supabaseKey = 'eyJhbGc...' // Ver com: supabase status

const supabase = createClient(supabaseUrl, supabaseKey)
```

### Comandos Rápidos

```bash
# Ver todas as informações do projeto
supabase status

# Resetar banco de dados (aplica todas as migrations)
supabase db reset

# Criar seed data
echo "INSERT INTO users (name) VALUES ('Test User');" > supabase/seed.sql

# Aplicar seed
supabase db reset

# Gerar migration a partir de mudanças no Studio
supabase db diff -f nome_da_migration
```

## 🤝 Contribuindo

Encontrou um problema ou tem uma sugestão? Abra uma issue ou pull request!

## 📝 Licença

Este projeto é open source e está disponível sob a licença MIT.

---

**Feito com ❤️ usando Supabase CLI e Docker**

