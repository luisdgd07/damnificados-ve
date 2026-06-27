-- ============================================================
-- SISTEMA DE REGISTRO DE DAMNIFICADOS — TERREMOTO VENEZUELA
-- Ejecutar en: Supabase → SQL Editor → New Query
-- ============================================================

-- 1. Tabla principal
CREATE TABLE IF NOT EXISTS damnificados (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  numero_registro TEXT UNIQUE,

  -- Datos personales
  nombres TEXT NOT NULL,
  apellidos TEXT NOT NULL,
  cedula TEXT NOT NULL,
  fecha_nacimiento DATE NOT NULL,
  telefono TEXT,
  email TEXT,

  -- Ubicación del desastre
  estado TEXT NOT NULL,
  municipio TEXT NOT NULL,
  parroquia TEXT,
  direccion_afectada TEXT NOT NULL,

  -- Situación actual
  ubicacion_actual TEXT NOT NULL,
  en_refugio BOOLEAN DEFAULT FALSE,
  nombre_refugio TEXT,

  -- Daños
  tipo_dano TEXT[] DEFAULT '{}',
  descripcion_danos TEXT,
  heridos_en_familia INTEGER DEFAULT 0,
  fallecidos_en_familia INTEGER DEFAULT 0,
  personas_en_nucleo INTEGER DEFAULT 1,

  -- Necesidades urgentes
  necesidades TEXT[] DEFAULT '{}',
  necesidad_medica BOOLEAN DEFAULT FALSE,
  descripcion_medica TEXT,

  -- Estado del registro
  estado_registro TEXT DEFAULT 'pendiente'
    CHECK (estado_registro IN ('pendiente', 'verificado', 'atendido')),

  -- Metadatos
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. Índices para búsquedas
CREATE INDEX IF NOT EXISTS idx_dam_cedula    ON damnificados(cedula);
CREATE INDEX IF NOT EXISTS idx_dam_numero    ON damnificados(numero_registro);
CREATE INDEX IF NOT EXISTS idx_dam_estado    ON damnificados(estado);
CREATE INDEX IF NOT EXISTS idx_dam_estado_re ON damnificados(estado_registro);
CREATE INDEX IF NOT EXISTS idx_dam_med_urg   ON damnificados(necesidad_medica) WHERE necesidad_medica = TRUE;

-- 3. Función y trigger para número de registro automático
CREATE OR REPLACE FUNCTION generar_numero_registro()
RETURNS TRIGGER AS $$
DECLARE
  nuevo_numero TEXT;
  intentos INT := 0;
BEGIN
  LOOP
    nuevo_numero := 'VE-' || TO_CHAR(NOW(), 'YYYYMMDD') || '-' || LPAD(FLOOR(RANDOM() * 99999)::TEXT, 5, '0');
    BEGIN
      NEW.numero_registro := nuevo_numero;
      RETURN NEW;
    EXCEPTION WHEN unique_violation THEN
      intentos := intentos + 1;
      IF intentos > 10 THEN
        RAISE EXCEPTION 'No se pudo generar número de registro único';
      END IF;
    END;
  END LOOP;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trigger_numero_registro ON damnificados;
CREATE TRIGGER trigger_numero_registro
  BEFORE INSERT ON damnificados
  FOR EACH ROW
  WHEN (NEW.numero_registro IS NULL OR NEW.numero_registro = '')
  EXECUTE FUNCTION generar_numero_registro();

-- 4. Trigger updated_at
CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trigger_updated_at ON damnificados;
CREATE TRIGGER trigger_updated_at
  BEFORE UPDATE ON damnificados
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

-- 5. Row Level Security
ALTER TABLE damnificados ENABLE ROW LEVEL SECURITY;

-- Política: cualquiera puede insertar (registro público)
DROP POLICY IF EXISTS "Registro publico" ON damnificados;
CREATE POLICY "Registro publico"
  ON damnificados FOR INSERT
  TO anon
  WITH CHECK (true);

-- Política: consulta pública (para que damnificados consulten su registro)
DROP POLICY IF EXISTS "Consulta publica" ON damnificados;
CREATE POLICY "Consulta publica"
  ON damnificados FOR SELECT
  TO anon
  USING (true);

-- 6. Vista de estadísticas (opcional, útil para panel admin)
CREATE OR REPLACE VIEW estadisticas_registro AS
SELECT
  COUNT(*) as total_registros,
  COUNT(*) FILTER (WHERE estado_registro = 'pendiente') as pendientes,
  COUNT(*) FILTER (WHERE estado_registro = 'verificado') as verificados,
  COUNT(*) FILTER (WHERE estado_registro = 'atendido') as atendidos,
  COUNT(*) FILTER (WHERE necesidad_medica = TRUE) as necesidad_medica_urgente,
  SUM(personas_en_nucleo) as total_personas_afectadas,
  SUM(heridos_en_familia) as total_heridos,
  SUM(fallecidos_en_familia) as total_fallecidos,
  COUNT(*) FILTER (WHERE en_refugio = TRUE) as en_refugio
FROM damnificados;

-- ============================================================
-- ✅ Listo. El sistema está configurado.
-- Verifica en Table Editor que la tabla "damnificados" existe.
-- ============================================================
