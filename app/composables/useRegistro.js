// composables/useRegistro.js
export const useRegistro = () => {
  const supabase = useSupabaseClient()

  /**
   * Registra un nuevo damnificado en Supabase
   */
  const registrarDamnificado = async (datos) => {
    try {
      const { data, error } = await supabase
        .from('damnificados')
        .insert([
          {
            nombres: datos.nombres.trim(),
            apellidos: datos.apellidos.trim(),
            cedula: datos.cedula.trim(),
            fecha_nacimiento: datos.fechaNacimiento,
            telefono: datos.telefono?.trim() || null,
            email: datos.email?.trim() || null,

            estado: datos.estado,
            municipio: datos.municipio,
            parroquia: datos.parroquia,
            direccion_afectada: datos.direccionAfectada.trim(),

            ubicacion_actual: datos.ubicacionActual.trim(),
            en_refugio: datos.enRefugio,
            nombre_refugio: datos.enRefugio ? datos.nombreRefugio?.trim() : null,

            tipo_dano: datos.tipoDano || [],
            descripcion_danos: datos.descripcionDanos?.trim() || null,
            heridos_en_familia: parseInt(datos.heridosEnFamilia) || 0,
            fallecidos_en_familia: parseInt(datos.fallecidosEnFamilia) || 0,
            personas_en_nucleo: parseInt(datos.personasEnNucleo) || 1,

            necesidades: datos.necesidades || [],
            necesidad_medica: datos.necesidadMedica,
            descripcion_medica: datos.necesidadMedica ? datos.descripcionMedica?.trim() : null,

            estado_registro: 'pendiente',
          },
        ])
        .select('id, numero_registro, created_at')
        .single()

      if (error) throw error

      return { exito: true, data }
    }
    catch (err) {
      console.error('Error al registrar:', err)
      return { exito: false, error: err.message || 'Error al guardar el registro' }
    }
  }

  /**
   * Busca un registro por número de registro o cédula
   */
  const consultarRegistro = async (termino) => {
    try {
      const terminoLimpio = termino.trim()

      // Intentar por número de registro primero
      let { data, error } = await supabase
        .from('damnificados')
        .select('*')
        .eq('numero_registro', terminoLimpio)
        .maybeSingle()

      if (!data && !error) {
        // Intentar por cédula
        const resultado = await supabase
          .from('damnificados')
          .select('*')
          .eq('cedula', terminoLimpio)
          .maybeSingle()

        data = resultado.data
        error = resultado.error
      }

      if (error) throw error

      return { exito: true, data }
    }
    catch (err) {
      console.error('Error al consultar:', err)
      return { exito: false, error: err.message || 'Error al consultar el registro' }
    }
  }

  /**
   * Verifica si una cédula ya está registrada
   */
  const verificarCedulaExistente = async (cedula) => {
    try {
      const { data, error } = await supabase
        .from('damnificados')
        .select('id, numero_registro')
        .eq('cedula', cedula.trim())
        .maybeSingle()

      if (error) throw error
      return { existe: !!data, registro: data }
    }
    catch {
      return { existe: false, registro: null }
    }
  }

  return {
    registrarDamnificado,
    consultarRegistro,
    verificarCedulaExistente,
  }
}
