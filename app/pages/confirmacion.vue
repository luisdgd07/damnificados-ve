<template>
  <div class="max-w-2xl mx-auto px-4 py-12">
    <!-- Éxito -->
    <div class="text-center mb-10 fade-in-up">
      <div class="w-24 h-24 bg-green-100 rounded-full flex items-center justify-center mx-auto mb-6 text-5xl">
        ✅
      </div>
      <h1 class="font-display text-3xl font-extrabold text-green-700 mb-2">
        ¡Registro completado!
      </h1>
      <p class="text-gray-600 text-lg">
        {{ nombre }}, tu registro ha sido recibido exitosamente.
      </p>
    </div>

    <!-- Número de registro destacado -->
    <div class="bg-ve-azul text-white rounded-2xl p-8 text-center mb-8 shadow-lg">
      <p class="text-blue-200 text-sm font-semibold uppercase tracking-wider mb-2">Tu número de registro</p>
      <div class="font-display text-4xl font-extrabold tracking-wider mb-4 text-yellow-300">
        {{ numero }}
      </div>
      <p class="text-blue-100 text-sm">
        Guarda este número. Lo necesitarás para consultar el estado de tu solicitud de asistencia.
      </p>

      <div class="flex gap-3 justify-center mt-6">
        <button @click="copiarNumero"
          class="bg-white/10 hover:bg-white/20 px-5 py-2.5 rounded-xl text-sm font-semibold transition-colors flex items-center gap-2"
        >
          {{ copiado ? '✓ Copiado' : '📋 Copiar número' }}
        </button>
        <button @click="imprimir"
          class="bg-white/10 hover:bg-white/20 px-5 py-2.5 rounded-xl text-sm font-semibold transition-colors flex items-center gap-2"
        >
          🖨️ Imprimir
        </button>
      </div>
    </div>

    <!-- Próximos pasos -->
    <div class="bg-white rounded-2xl border border-gray-100 shadow-sm p-6 mb-6">
      <h2 class="font-display font-bold text-ve-azul text-lg mb-5">¿Qué pasa ahora?</h2>
      <div class="space-y-4">
        <div v-for="(paso, i) in proximosPasos" :key="i" class="flex gap-4">
          <div class="w-8 h-8 rounded-full bg-blue-100 text-ve-azul font-bold text-sm flex items-center justify-center shrink-0 mt-0.5">
            {{ i + 1 }}
          </div>
          <div>
            <h3 class="font-semibold text-gray-800 text-sm">{{ paso.titulo }}</h3>
            <p class="text-gray-500 text-sm">{{ paso.desc }}</p>
          </div>
        </div>
      </div>
    </div>

    <!-- Información de contacto de emergencia -->
    <div class="bg-amber-50 border border-amber-200 rounded-xl p-5 mb-6">
      <h3 class="font-semibold text-amber-800 mb-3">📞 Números de emergencia</h3>
      <div class="grid grid-cols-2 gap-3 text-sm">
        <a href="tel:171" class="flex items-center gap-2 text-amber-900 font-medium hover:underline">
          🏥 <span><strong>171</strong> — IMPREMEDICA</span>
        </a>
        <a href="tel:911" class="flex items-center gap-2 text-amber-900 font-medium hover:underline">
          🚒 <span><strong>911</strong> — Emergencias</span>
        </a>
        <a href="tel:08008001" class="flex items-center gap-2 text-amber-900 font-medium hover:underline">
          🛡️ <span><strong>0800-800-1</strong> — Protección Civil</span>
        </a>
        <a href="tel:08002557" class="flex items-center gap-2 text-amber-900 font-medium hover:underline">
          🔴 <span><strong>0800-ALERT</strong> — Defensa Civil</span>
        </a>
      </div>
    </div>

    <!-- Acciones -->
    <div class="flex flex-col sm:flex-row gap-3">
      <NuxtLink
        to="/consultar"
        class="flex-1 bg-ve-azul text-white text-center font-bold py-3.5 px-6 rounded-xl hover:bg-ve-azul-claro transition-colors"
      >
        Consultar estado de mi registro
      </NuxtLink>
      <NuxtLink
        to="/"
        class="flex-1 border border-gray-300 text-gray-600 text-center font-semibold py-3.5 px-6 rounded-xl hover:bg-gray-50 transition-colors"
      >
        Volver al inicio
      </NuxtLink>
    </div>
  </div>
</template>

<script setup>
const route = useRoute()

const numero = computed(() => route.query.numero || 'VE-00000000-00000')
const nombre = computed(() => route.query.nombre || 'Ciudadano/a')

const copiado = ref(false)

const copiarNumero = async () => {
  await navigator.clipboard.writeText(numero.value)
  copiado.value = true
  setTimeout(() => { copiado.value = false }, 2500)
}

const imprimir = () => window.print()

const proximosPasos = [
  {
    titulo: 'Verificación del registro',
    desc: 'Los organismos competentes revisarán la información de tu registro en las próximas 24-72 horas.',
  },
  {
    titulo: 'Contacto para asistencia',
    desc: 'Si registraste un teléfono, recibirás una llamada o mensaje indicando qué ayuda está disponible para ti.',
  },
  {
    titulo: 'Entrega de asistencia',
    desc: 'Se coordinará la entrega de asistencia humanitaria según las necesidades que registraste.',
  },
  {
    titulo: 'Consulta tu estado',
    desc: 'Puedes verificar el estado de tu solicitud en cualquier momento con tu número de registro o cédula.',
  },
]
</script>

<style>
@media print {
  header, footer, nav, button, a.btn { display: none !important; }
}
</style>
