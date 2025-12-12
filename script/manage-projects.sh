#!/bin/bash

# Script para gerenciar múltiplos projetos Supabase
# Uso: ./manage-projects.sh [comando] [projeto]

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Função para imprimir mensagens coloridas
print_info() {
    echo -e "${BLUE}ℹ${NC} $1"
}

print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

# Função para mostrar uso
show_usage() {
    cat << EOF
${GREEN}Gerenciador de Projetos Supabase${NC}

${YELLOW}Uso:${NC}
  ./manage-projects.sh [comando] [projeto]

${YELLOW}Comandos:${NC}
  list                  Lista todos os projetos
  create <nome>         Cria um novo projeto
  start <nome>          Inicia um projeto
  stop <nome>           Para um projeto
  status <nome>         Mostra status de um projeto
  logs <nome>           Mostra logs de um projeto
  shell <nome>          Abre shell no projeto
  ports <nome>          Mostra portas do projeto
  delete <nome>         Remove um projeto
  help                  Mostra esta ajuda

${YELLOW}Exemplos:${NC}
  ./manage-projects.sh create meu-app
  ./manage-projects.sh start meu-app
  ./manage-projects.sh shell meu-app
  ./manage-projects.sh ports meu-app

EOF
}

# Função para listar projetos
list_projects() {
    print_info "Projetos disponíveis:"
    echo ""
    
    if [ -d "supabase" ]; then
        echo "  📁 default (./supabase)"
    fi
    
    for dir in projeto*/ ; do
        if [ -d "$dir" ]; then
            project_name=$(basename "$dir")
            echo "  📁 $project_name (./$project_name)"
        fi
    done
    
    echo ""
    print_info "Containers rodando:"
    docker ps --filter "name=supabase" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
}

# Função para criar novo projeto
create_project() {
    local project_name=$1
    
    if [ -z "$project_name" ]; then
        print_error "Nome do projeto não fornecido"
        echo "Uso: ./manage-projects.sh create <nome>"
        exit 1
    fi
    
    if [ -d "$project_name" ]; then
        print_error "Projeto '$project_name' já existe"
        exit 1
    fi
    
    print_info "Criando projeto '$project_name'..."
    
    # Criar diretório
    mkdir -p "$project_name"
    
    # Calcular portas (cada projeto usa +10 portas)
    local project_num=$(find . -maxdepth 1 -type d -name "projeto*" | wc -l | tr -d ' ')
    local base_port=$((54321 + (project_num * 10)))
    
    print_info "Portas alocadas: $base_port - $((base_port + 5))"
    
    # Criar arquivo de configuração de portas
    cat > "$project_name/PORTS.txt" << EOF
Projeto: $project_name
Portas alocadas:

- API Gateway: $base_port
- PostgreSQL: $((base_port + 1))
- Studio: $((base_port + 2))
- Auth: $((base_port + 3))
- Storage: $((base_port + 4))
- Realtime: $((base_port + 5))

Acesso:
- Studio: http://localhost:$((base_port + 2))
- API: http://localhost:$base_port
- DB: postgresql://postgres:postgres@localhost:$((base_port + 1))/postgres
EOF
    
    print_success "Projeto '$project_name' criado!"
    print_info "Próximos passos:"
    echo "  1. docker compose exec supabase-cli bash"
    echo "  2. cd /app/$project_name"
    echo "  3. supabase init"
    echo "  4. Edite supabase/config.toml para usar as portas em $project_name/PORTS.txt"
    echo "  5. supabase start"
}

# Função para iniciar projeto
start_project() {
    local project_name=$1
    
    if [ -z "$project_name" ]; then
        print_error "Nome do projeto não fornecido"
        exit 1
    fi
    
    print_info "Iniciando projeto '$project_name'..."
    docker compose exec supabase-cli bash -c "cd /app/$project_name && supabase start"
}

# Função para parar projeto
stop_project() {
    local project_name=$1
    
    if [ -z "$project_name" ]; then
        print_error "Nome do projeto não fornecido"
        exit 1
    fi
    
    print_info "Parando projeto '$project_name'..."
    docker compose exec supabase-cli bash -c "cd /app/$project_name && supabase stop"
}

# Função para ver status
status_project() {
    local project_name=$1
    
    if [ -z "$project_name" ]; then
        print_error "Nome do projeto não fornecido"
        exit 1
    fi
    
    print_info "Status do projeto '$project_name':"
    docker compose exec supabase-cli bash -c "cd /app/$project_name && supabase status"
}

# Função para ver logs
logs_project() {
    local project_name=$1
    
    if [ -z "$project_name" ]; then
        print_error "Nome do projeto não fornecido"
        exit 1
    fi
    
    print_info "Logs do projeto '$project_name':"
    docker compose exec supabase-cli bash -c "cd /app/$project_name && supabase logs"
}

# Função para abrir shell
shell_project() {
    local project_name=$1
    
    if [ -z "$project_name" ]; then
        print_info "Abrindo shell no container..."
        docker compose exec supabase-cli bash
    else
        print_info "Abrindo shell no projeto '$project_name'..."
        docker compose exec supabase-cli bash -c "cd /app/$project_name && bash"
    fi
}

# Função para mostrar portas
ports_project() {
    local project_name=$1
    
    if [ -z "$project_name" ]; then
        print_error "Nome do projeto não fornecido"
        exit 1
    fi
    
    if [ -f "$project_name/PORTS.txt" ]; then
        cat "$project_name/PORTS.txt"
    else
        print_warning "Arquivo de portas não encontrado para '$project_name'"
    fi
}

# Função para deletar projeto
delete_project() {
    local project_name=$1
    
    if [ -z "$project_name" ]; then
        print_error "Nome do projeto não fornecido"
        exit 1
    fi
    
    print_warning "Você está prestes a deletar o projeto '$project_name'"
    read -p "Tem certeza? (s/N): " confirm
    
    if [ "$confirm" = "s" ] || [ "$confirm" = "S" ]; then
        print_info "Parando serviços..."
        docker compose exec supabase-cli bash -c "cd /app/$project_name && supabase stop" 2>/dev/null || true
        
        print_info "Removendo diretório..."
        rm -rf "$project_name"
        
        print_success "Projeto '$project_name' removido!"
    else
        print_info "Operação cancelada"
    fi
}

# Main
case "${1:-help}" in
    list)
        list_projects
        ;;
    create)
        create_project "$2"
        ;;
    start)
        start_project "$2"
        ;;
    stop)
        stop_project "$2"
        ;;
    status)
        status_project "$2"
        ;;
    logs)
        logs_project "$2"
        ;;
    shell)
        shell_project "$2"
        ;;
    ports)
        ports_project "$2"
        ;;
    delete)
        delete_project "$2"
        ;;
    help|--help|-h)
        show_usage
        ;;
    *)
        print_error "Comando desconhecido: $1"
        echo ""
        show_usage
        exit 1
        ;;
esac

