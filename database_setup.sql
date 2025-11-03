-- =====================================================
-- SCRIPT DE BASE DE DATOS PARA FLUTTER USER MANAGEMENT
-- Ejecutar en Supabase SQL Editor
-- =====================================================

-- 1. CREAR TABLA DE PERFILES
-- =====================================================
CREATE TABLE IF NOT EXISTS profiles (
  id UUID REFERENCES auth.users ON DELETE CASCADE PRIMARY KEY,
  username TEXT,
  website TEXT,
  avatar_url TEXT,
  updated_at TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 2. HABILITAR ROW LEVEL SECURITY (RLS)
-- =====================================================
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;

-- 3. CREAR POLÍTICAS DE SEGURIDAD
-- =====================================================

-- Política: Los usuarios pueden ver su propio perfil
CREATE POLICY "Users can view their own profile"
  ON profiles
  FOR SELECT
  USING (auth.uid() = id);

-- Política: Los usuarios pueden insertar su propio perfil
CREATE POLICY "Users can insert their own profile"
  ON profiles
  FOR INSERT
  WITH CHECK (auth.uid() = id);

-- Política: Los usuarios pueden actualizar su propio perfil
CREATE POLICY "Users can update their own profile"
  ON profiles
  FOR UPDATE
  USING (auth.uid() = id);

-- 4. CREAR FUNCIÓN PARA AUTO-CREAR PERFIL AL REGISTRARSE
-- =====================================================
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, username, avatar_url, created_at, updated_at)
  VALUES (
    NEW.id,
    COALESCE(NEW.raw_user_meta_data->>'username', SPLIT_PART(NEW.email, '@', 1)),
    NEW.raw_user_meta_data->>'avatar_url',
    NOW(),
    NOW()
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 5. CREAR TRIGGER PARA EJECUTAR LA FUNCIÓN
-- =====================================================
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;

CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_new_user();

-- 6. CREAR BUCKET DE STORAGE PARA AVATARES
-- =====================================================
-- IMPORTANTE: Este paso debe hacerse desde la interfaz de Supabase
-- Dashboard -> Storage -> Create Bucket
-- Nombre: "avatars"
-- Public: YES (marcado)

-- Alternativamente, puedes ejecutar este SQL:
INSERT INTO storage.buckets (id, name, public)
VALUES ('avatars', 'avatars', true)
ON CONFLICT (id) DO NOTHING;

-- 7. POLÍTICAS DE STORAGE PARA EL BUCKET DE AVATARES
-- =====================================================

-- Política: Cualquiera puede ver los avatares (bucket público)
CREATE POLICY "Avatar images are publicly accessible"
  ON storage.objects
  FOR SELECT
  USING (bucket_id = 'avatars');

-- Política: Los usuarios autenticados pueden subir avatares
CREATE POLICY "Users can upload their own avatar"
  ON storage.objects
  FOR INSERT
  WITH CHECK (
    bucket_id = 'avatars' 
    AND auth.role() = 'authenticated'
  );

-- Política: Los usuarios pueden actualizar su propio avatar
CREATE POLICY "Users can update their own avatar"
  ON storage.objects
  FOR UPDATE
  USING (
    bucket_id = 'avatars' 
    AND auth.uid()::text = (storage.foldername(name))[1]
  );

-- Política: Los usuarios pueden eliminar su propio avatar
CREATE POLICY "Users can delete their own avatar"
  ON storage.objects
  FOR DELETE
  USING (
    bucket_id = 'avatars' 
    AND auth.uid()::text = (storage.foldername(name))[1]
  );

-- =====================================================
-- VERIFICACIÓN DE LA INSTALACIÓN
-- =====================================================

-- Verificar que la tabla existe
SELECT 
  table_name, 
  table_type 
FROM information_schema.tables 
WHERE table_name = 'profiles';

-- Verificar políticas RLS
SELECT 
  schemaname, 
  tablename, 
  policyname, 
  permissive, 
  roles, 
  cmd 
FROM pg_policies 
WHERE tablename = 'profiles';

-- Verificar bucket de storage
SELECT * FROM storage.buckets WHERE name = 'avatars';

-- =====================================================
-- DATOS DE PRUEBA (OPCIONAL)
-- =====================================================

-- Puedes insertar datos de prueba después de crear un usuario
-- NOTA: Reemplaza 'USER_ID_AQUI' con un ID real de auth.users

/*
INSERT INTO profiles (id, username, website, avatar_url, updated_at)
VALUES (
  'USER_ID_AQUI'::uuid,
  'usuario_prueba',
  'https://ejemplo.com',
  null,
  NOW()
);
*/

-- =====================================================
-- FIN DEL SCRIPT
-- =====================================================
