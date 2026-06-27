<template>
  <div class="max-w-2xl mx-auto px-4 py-12">
    <div class="text-center mb-10">
      <h1 class="font-display text-3xl font-extrabold text-ve-azul mb-2">Consulta tu Registro</h1>
      <p class="text-gray-500">Ingresa tu número de registro o cédula para ver el estado de tu solicitud.</p>
    </div>

    <!-- Formulario de búsqueda -->
    <div class="bg-white rounded-2xl border border-gray-100 shadow-sm p-6 mb-6">
      <div class="flex gap-3">
        <input
          v-model="terminoBusqueda"
          type="text"
          class="flex-1 border border-gray-200 rounded-xl px-4 py-3 text-gray-800 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent bg-gray-50 focus:bg-white"
          placeholder="Ej: VE-20250612-04521 o V-12345678"
          @keyup.enter="buscar"
        />
        <button
          @click="buscar"
          :disabled="buscando || !terminoBusqueda.trim()"
          class="bg-ve-azul text-white px-6 py-3 rounded-xl font-bold hover:bg-ve-azul-claro transition-colors disabled:opacity-50 disabled:cursor-not-allowed"
        >
          {{ buscando ? '...' : 'Buscar' }}
        </button>
      </div>
      <p class="text-xs text-gray-400 mt-2">
        Puedes buscar por número de registro (VE-XXXXXXXX-XXXXX) o por tu cédula (V-12345678)
      </p>
    </div>

    <!-- Resultado: no encontrado -->
    <div v-if="buscado && !registro" class="bg-gray-50 border border-gray-200 rounded-2xl p-8 text-center">
      <div class="text-5xl mb-4">🔍</div>
      <h2 class="font-bold text-gray-700 text-lg mb-2">No encontramos ese registro</h2>
      <p class="text-gray-500 text-sm mb-4">
        Verifica que el número de registro o cédula esté correcto.
        Si acabas de registrarte, puede tardar unos minutos.
      </p>
      <NuxtLink to="/registrar" class="text-ve-azul font-semibold hover:underline text-sm">
        ¿Aún no te has registrado? Regístrate aquí →
      </NuxtLink>
    </div>

    <!-- Resultado: encontrado -->
    <div v-if="registro" class="space-y-4 fade-in-up">
      <!-- Badge de estado -->
      <div class="bg-white rounded-2xl border border-gray-100 shadow-sm overflow-hidden">
        <div class="p-5 border-b border-gray-50 flex items-center justify-between">
          <div>
            <p class="text-xs text-gray-400 uppercase tracking-wider mb-1">Número de registro</p>
            <p class="font-display font-bold text-ve-azul text-xl">{{ registro.numero_registro }}</p>
          </div>
          <div class="text-right">
            <span class="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-full text-sm font-semibold"
              :class="estadoClases[registro.estado_registro]"
            >
              <span class="w-2 h-2 rounded-full animate-pulse" :class="estadoPunto[registro.estado_registro]"></span>
              {{ estadoTexto[registro.estado_registro] || registro.estado_registro }}
            </span>
          </div>
        </div>

        <!-- Datos personales -->
        <div class="p-5">
          <h3 class="font-semibold text-gray-700 text-sm uppercase tracking-wide mb-4">Datos del Registro</h3>
          <dl class="grid grid-cols-2 gap-x-6 gap-y-3 text-sm">
            <div>
              <dt class="text-gray-400">Nombre completo</dt>
              <dd class="font-semibold text-gray-800">{{ registro.nombres }} {{ registro.apellidos }}</dd>
            </div>
            <div>
              <dt class="text-gray-400">Cédula</dt>
              <dd class="font-semibold text-gray-800">{{ registro.cedula }}</dd>
            </div>
            <div>
              <dt class="text-gray-400">Estado / Municipio</dt>
              <dd class="font-semibold text-gray-800">{{ registro.estado }}, {{ registro.municipio }}</dd>
            </div>
            <div>
              <dt class="text-gray-400">Registrado el</dt>
              <dd class="font-semibold text-gray-800">{{ formatFecha(registro.created_at) }}</dd>
            </div>
            <div>
              <dt class="text-gray-400">Personas en el hogar</dt>
              <dd class="font-semibold text-gray-800">{{ registro.personas_en_nucleo }}</dd>
            </div>
            <div>
              <dt class="text-gray-400">Ubicación actual</dt>
              <dd class="font-semibold text-gray-800">{{ registro.en_refugio ? `Refugio: ${registro.nombre_refugio}` : registro.ubicacion_actual }}</dd>
            </div>
          </dl>
        </div>

        <!-- Daños -->
        <div v-if="registro.tipo_dano?.length" class="px-5 pb-4 border-t border-gray-50 pt-4">
          <h3 class="font-semibold text-gray-700 text-sm uppercase tracking-wide mb-3">Daños Reportados</h3>
          <div class="flex flex-wrap gap-2">
            <span v-for="dano in registro.tipo_dano" :key="dano"
              class="bg-red-50 text-ve-rojo text-xs px-3 py-1 rounded-full font-medium"
            >
              {{ etiquetaDano(dano) }}
            </span>
          </div>
        </div>

        <!-- Necesidades -->
        <div v-if="registro.necesidades?.length" class="px-5 pb-4 border-t border-gray-50 pt-4">
          <h3 class="font-semibold text-gray-700 text-sm uppercase tracking-wide mb-3">Necesidades Urgentes</h3>
          <div class="flex flex-wrap gap-2">
            <span v-for="nec in registro.necesidades" :key="nec"
              class="bg-amber-50 text-amber-700 text-xs px-3 py-1 rounded-full font-medium"
            >
              {{ etiquetaNecesidad(nec) }}
            </span>
          </div>
        </div>

        <!-- Alerta médica -->
        <div v-if="registro.necesidad_medica" class="mx-5 mb-5 bg-red-50 border border-red-200 rounded-xl p-4">
          <p class="text-ve-rojo font-semibold text-sm">⚕️ Registro marcado con necesidad médica urgente</p>
          <p v-if="registro.descripcion_medica" class="text-red-700 text-sm mt-1">{{ registro.descripcion_medica }}</p>
        </div>
      </div>

      <!-- Botones de acción -->
      <div class="flex gap-3">
        <button @click="registro = null; buscado = false; terminoBusqueda = ''"
          class="flex-1 border border-gray-300 text-gray-600 font-semibold py-3 rounded-xl hover:bg-gray-50 transition-colors text-sm"
        >
          Nueva consulta
        </button>
        <NuxtLink to="/"
          class="flex-1 bg-ve-azul text-white text-center font-bold py-3 rounded-xl hover:bg-ve-azul-claro transition-colors text-sm"
        >
          Inicio
        </NuxtLink>
      </div>
    </div>
  </div>
</template>

<script setup>
import { tiposDano, necesidadesUrgentes } from '~/utils/venezuela.js'

const { consultarRegistro } = useRegistro()

const terminoBusqueda = ref('')
const buscando = ref(false)
const buscado = ref(false)
const registro = ref(null)

const estadoClases = {
  pendiente: 'bg-amber-100 text-amber-800',
  verificado: 'bg-blue-100 text-blue-800',
  atendido: 'bg-green-100 text-green-800',
}

const estadoPunto = {
  pendiente: 'bg-amber-500',
  verificado: 'bg-blue-500',
  atendido: 'bg-green-500',
}

const estadoTexto = {
  pendiente: '⏳ Pendiente de revisión',
  verificado: '✓ Verificado',
  atendido: '✅ Asistencia coordinada',
}

const buscar = async () => {
  if (!terminoBusqueda.value.trim()) return
  buscando.value = true
  buscado.value = false
  registro.value = null

  const resultado = await consultarRegistro(terminoBusqueda.value)
  registro.value = resultado.data
  buscado.value = true
  buscando.value = false
}

const formatFecha = (fecha) => {
  if (!fecha) return '—'
  return new Date(fecha).toLocaleDateString('es-VE', {
    year: 'numeric', month: 'long', day: 'numeric', hour: '2-digit', minute: '2-digit',
  })
}

const etiquetaDano = (valor) => {
  return tiposDano.find(t => t.valor === valor)?.etiqueta || valor
}

const etiquetaNecesidad = (valor) => {
  return necesidadesUrgentes.find(n => n.valor === valor)?.etiqueta || valor
}
</script>
