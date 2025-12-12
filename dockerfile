# Use a imagem oficial do Node.js como base
FROM node:24-alpine

# Instalar dependências necessárias
RUN apk add --no-cache \
    git \
    curl \
    bash \
    postgresql-client \
    wget \
    tar

# Instalar Supabase CLI via binário oficial
RUN wget -qO supabase.tar.gz https://github.com/supabase/cli/releases/latest/download/supabase_linux_amd64.tar.gz && \
    tar -xzf supabase.tar.gz -C /usr/local/bin && \
    rm supabase.tar.gz && \
    chmod +x /usr/local/bin/supabase

# Verificar instalação
RUN supabase --version

# Criar diretório de trabalho
WORKDIR /app

# Expor portas padrão do Supabase
# 54321 - Kong API Gateway
# 54322 - PostgreSQL
# 54323 - Auth
# 54324 - Storage
# 54325 - Realtime
# 54326 - Studio
EXPOSE 54321 54322 54323 54324 54325 54326

# Manter o container em execução
CMD ["tail", "-f", "/dev/null"]