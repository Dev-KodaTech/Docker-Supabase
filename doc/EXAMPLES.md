# 📚 Exemplos Práticos - Supabase CLI Docker

Este documento contém exemplos práticos de uso do Supabase CLI no Docker.

## 🚀 Exemplo 1: Criar um Blog Simples

```bash
# 1. Acessar o container
docker compose exec supabase-cli bash

# 2. Iniciar projeto
cd /app
supabase init
supabase start

# 3. Criar migration para tabela de posts
supabase migration new create_posts_table

# 4. Editar a migration (use nano ou vi)
cat > supabase/migrations/*_create_posts_table.sql << 'EOF'
-- Criar tabela de posts
CREATE TABLE posts (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  title TEXT NOT NULL,
  content TEXT,
  author_id UUID REFERENCES auth.users(id),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Habilitar RLS (Row Level Security)
ALTER TABLE posts ENABLE ROW LEVEL SECURITY;

-- Política: Qualquer um pode ler posts
CREATE POLICY "Posts são públicos para leitura"
  ON posts FOR SELECT
  TO public
  USING (true);

-- Política: Apenas autores podem criar seus posts
CREATE POLICY "Usuários podem criar seus próprios posts"
  ON posts FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = author_id);

-- Política: Apenas autores podem atualizar seus posts
CREATE POLICY "Usuários podem atualizar seus próprios posts"
  ON posts FOR UPDATE
  TO authenticated
  USING (auth.uid() = author_id);

-- Índices para performance
CREATE INDEX posts_author_id_idx ON posts(author_id);
CREATE INDEX posts_created_at_idx ON posts(created_at DESC);
EOF

# 5. Aplicar migration
supabase db reset

# 6. Ver status
supabase status
```

### Código do Cliente (TypeScript)

```typescript
import { createClient } from '@supabase/supabase-js'

const supabase = createClient(
  'http://localhost:54321',
  'eyJhbGc...' // Obter com: supabase status
)

// Criar post
const { data, error } = await supabase
  .from('posts')
  .insert({
    title: 'Meu Primeiro Post',
    content: 'Conteúdo do post...',
    author_id: user.id
  })

// Listar posts
const { data: posts } = await supabase
  .from('posts')
  .select('*')
  .order('created_at', { ascending: false })
```

## 🛍️ Exemplo 2: E-commerce com Storage

```bash
# 1. Criar migration para produtos
supabase migration new create_products_table

cat > supabase/migrations/*_create_products_table.sql << 'EOF'
-- Tabela de produtos
CREATE TABLE products (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  name TEXT NOT NULL,
  description TEXT,
  price DECIMAL(10, 2) NOT NULL,
  image_url TEXT,
  stock INTEGER DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Tabela de pedidos
CREATE TABLE orders (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id),
  total DECIMAL(10, 2) NOT NULL,
  status TEXT DEFAULT 'pending',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Tabela de itens do pedido
CREATE TABLE order_items (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  order_id UUID REFERENCES orders(id) ON DELETE CASCADE,
  product_id UUID REFERENCES products(id),
  quantity INTEGER NOT NULL,
  price DECIMAL(10, 2) NOT NULL
);

-- RLS
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE order_items ENABLE ROW LEVEL SECURITY;

-- Políticas
CREATE POLICY "Produtos são públicos" ON products FOR SELECT TO public USING (true);
CREATE POLICY "Usuários veem seus pedidos" ON orders FOR SELECT TO authenticated USING (auth.uid() = user_id);
CREATE POLICY "Usuários veem itens de seus pedidos" ON order_items FOR SELECT TO authenticated 
  USING (EXISTS (SELECT 1 FROM orders WHERE orders.id = order_items.order_id AND orders.user_id = auth.uid()));
EOF

# 2. Configurar Storage para imagens de produtos
supabase storage create products

# 3. Aplicar
supabase db reset
```

### Upload de Imagens

```typescript
// Upload de imagem do produto
const file = event.target.files[0]
const { data, error } = await supabase.storage
  .from('products')
  .upload(`${productId}/${file.name}`, file)

// Obter URL pública
const { data: { publicUrl } } = supabase.storage
  .from('products')
  .getPublicUrl(`${productId}/${file.name}`)

// Salvar URL no produto
await supabase
  .from('products')
  .update({ image_url: publicUrl })
  .eq('id', productId)
```

## 👥 Exemplo 3: Sistema de Autenticação Customizado

```bash
# 1. Criar tabela de perfis
supabase migration new create_profiles_table

cat > supabase/migrations/*_create_profiles_table.sql << 'EOF'
-- Tabela de perfis
CREATE TABLE profiles (
  id UUID REFERENCES auth.users(id) PRIMARY KEY,
  username TEXT UNIQUE,
  full_name TEXT,
  avatar_url TEXT,
  bio TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- RLS
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;

-- Políticas
CREATE POLICY "Perfis são públicos" ON profiles FOR SELECT TO public USING (true);
CREATE POLICY "Usuários podem atualizar seu perfil" ON profiles FOR UPDATE TO authenticated 
  USING (auth.uid() = id);

-- Trigger para criar perfil automaticamente
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, username, full_name)
  VALUES (
    NEW.id,
    NEW.raw_user_meta_data->>'username',
    NEW.raw_user_meta_data->>'full_name'
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();
EOF

supabase db reset
```

### Código de Autenticação

```typescript
// Signup com perfil
const { data, error } = await supabase.auth.signUp({
  email: 'user@example.com',
  password: 'senha123',
  options: {
    data: {
      username: 'johndoe',
      full_name: 'John Doe'
    }
  }
})

// Login
const { data, error } = await supabase.auth.signInWithPassword({
  email: 'user@example.com',
  password: 'senha123'
})

// Atualizar perfil
const { data, error } = await supabase
  .from('profiles')
  .update({
    bio: 'Desenvolvedor Full Stack',
    avatar_url: 'https://...'
  })
  .eq('id', user.id)
```

## 🔄 Exemplo 4: Realtime Chat

```bash
# 1. Criar tabela de mensagens
supabase migration new create_messages_table

cat > supabase/migrations/*_create_messages_table.sql << 'EOF'
-- Tabela de salas
CREATE TABLE rooms (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  name TEXT NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Tabela de mensagens
CREATE TABLE messages (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  room_id UUID REFERENCES rooms(id) ON DELETE CASCADE,
  user_id UUID REFERENCES auth.users(id),
  content TEXT NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- RLS
ALTER TABLE rooms ENABLE ROW LEVEL SECURITY;
ALTER TABLE messages ENABLE ROW LEVEL SECURITY;

-- Políticas
CREATE POLICY "Salas são públicas" ON rooms FOR SELECT TO public USING (true);
CREATE POLICY "Mensagens são públicas" ON messages FOR SELECT TO public USING (true);
CREATE POLICY "Usuários autenticados podem enviar mensagens" ON messages FOR INSERT TO authenticated 
  WITH CHECK (auth.uid() = user_id);

-- Índices
CREATE INDEX messages_room_id_idx ON messages(room_id);
CREATE INDEX messages_created_at_idx ON messages(created_at DESC);
EOF

supabase db reset
```

### Código Realtime

```typescript
// Inscrever-se em novas mensagens
const channel = supabase
  .channel('room-1')
  .on(
    'postgres_changes',
    {
      event: 'INSERT',
      schema: 'public',
      table: 'messages',
      filter: 'room_id=eq.room-uuid-here'
    },
    (payload) => {
      console.log('Nova mensagem:', payload.new)
      // Adicionar mensagem à UI
    }
  )
  .subscribe()

// Enviar mensagem
const { data, error } = await supabase
  .from('messages')
  .insert({
    room_id: 'room-uuid-here',
    user_id: user.id,
    content: 'Olá, mundo!'
  })

// Cleanup
channel.unsubscribe()
```

## 🔍 Exemplo 5: Full-Text Search

```bash
# 1. Criar tabela com busca
supabase migration new create_articles_with_search

cat > supabase/migrations/*_create_articles_with_search.sql << 'EOF'
-- Tabela de artigos
CREATE TABLE articles (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  title TEXT NOT NULL,
  content TEXT NOT NULL,
  author_id UUID REFERENCES auth.users(id),
  search_vector tsvector,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Índice para busca full-text
CREATE INDEX articles_search_idx ON articles USING GIN(search_vector);

-- Função para atualizar search_vector
CREATE OR REPLACE FUNCTION articles_search_trigger()
RETURNS TRIGGER AS $$
BEGIN
  NEW.search_vector := 
    setweight(to_tsvector('portuguese', COALESCE(NEW.title, '')), 'A') ||
    setweight(to_tsvector('portuguese', COALESCE(NEW.content, '')), 'B');
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger
CREATE TRIGGER articles_search_update
  BEFORE INSERT OR UPDATE ON articles
  FOR EACH ROW EXECUTE FUNCTION articles_search_trigger();

-- RLS
ALTER TABLE articles ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Artigos são públicos" ON articles FOR SELECT TO public USING (true);
EOF

supabase db reset
```

### Código de Busca

```typescript
// Buscar artigos
const { data, error } = await supabase
  .rpc('search_articles', {
    search_term: 'javascript tutorial'
  })

// Ou usando SQL direto
const { data, error } = await supabase
  .from('articles')
  .select('*')
  .textSearch('search_vector', 'javascript & tutorial')
  .order('created_at', { ascending: false })
```

## 🧪 Exemplo 6: Testes com Seed Data

```bash
# 1. Criar arquivo de seed
cat > supabase/seed.sql << 'EOF'
-- Inserir dados de teste

-- Produtos
INSERT INTO products (name, description, price, stock) VALUES
  ('Notebook', 'Notebook Dell Inspiron', 3500.00, 10),
  ('Mouse', 'Mouse Logitech MX Master', 350.00, 50),
  ('Teclado', 'Teclado Mecânico RGB', 450.00, 30);

-- Salas de chat
INSERT INTO rooms (name) VALUES
  ('Geral'),
  ('Desenvolvimento'),
  ('Suporte');

-- Artigos
INSERT INTO articles (title, content) VALUES
  ('Introdução ao Supabase', 'Supabase é uma alternativa open source ao Firebase...'),
  ('PostgreSQL Avançado', 'Aprenda técnicas avançadas de PostgreSQL...');
EOF

# 2. Aplicar seed
supabase db reset
```

## 📊 Exemplo 7: Edge Functions

```bash
# 1. Criar Edge Function
supabase functions new send-email

# 2. Implementar função
cat > supabase/functions/send-email/index.ts << 'EOF'
import { serve } from 'https://deno.land/std@0.168.0/http/server.ts'

serve(async (req) => {
  const { to, subject, body } = await req.json()
  
  // Lógica de envio de email
  console.log(`Enviando email para ${to}`)
  
  return new Response(
    JSON.stringify({ success: true }),
    { headers: { 'Content-Type': 'application/json' } }
  )
})
EOF

# 3. Testar localmente
supabase functions serve send-email

# 4. Invocar
curl -i --location --request POST 'http://localhost:54321/functions/v1/send-email' \
  --header 'Authorization: Bearer YOUR_ANON_KEY' \
  --header 'Content-Type: application/json' \
  --data '{"to":"user@example.com","subject":"Hello","body":"World"}'
```

## 🎯 Dicas Finais

1. **Sempre use migrations** para mudanças no schema
2. **Habilite RLS** em todas as tabelas
3. **Crie índices** para queries frequentes
4. **Use triggers** para lógica automática
5. **Teste com seed data** antes de produção
6. **Gere tipos TypeScript** para type safety
7. **Use Realtime** para features colaborativas
8. **Edge Functions** para lógica server-side

## 📚 Recursos

- [Supabase Docs](https://supabase.com/docs)
- [PostgreSQL Docs](https://www.postgresql.org/docs/)
- [SQL Tutorial](https://www.postgresqltutorial.com/)

