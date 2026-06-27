<template>
  <div>
    <!-- Hero -->
    <section
      class="bg-gradient-to-br from-ve-azul via-blue-900 to-ve-azul text-white"
    >
      <div class="max-w-5xl mx-auto px-4 py-16 md:py-24">
        <div class="max-w-2xl">
          <div
            class="inline-flex items-center gap-2 bg-ve-rojo/80 rounded-full px-4 py-1.5 text-sm font-semibold mb-6"
          >
            <span class="w-2 h-2 bg-white rounded-full animate-pulse"></span>
            EMERGENCIA ACTIVA
          </div>

          <h1
            class="font-display text-4xl md:text-5xl font-extrabold leading-tight mb-4"
          >
            Si el terremoto te<br />
            <span class="text-yellow-300">afectó, regístrate</span><br />
            para recibir ayuda.
          </h1>

          <p class="text-blue-100 text-lg mb-8 leading-relaxed">
            El registro es
            <strong class="text-white">gratuito, rápido y confidencial</strong>.
            Tu información nos ayuda a llegar a ti con asistencia humanitaria:
            alimentos, agua, medicamentos y refugio.
          </p>

          <div class="flex flex-col sm:flex-row gap-3">
            <NuxtLink
              to="/registrar"
              class="bg-yellow-400 text-ve-azul font-bold px-8 py-4 rounded-xl text-center text-lg hover:bg-yellow-300 transition-colors shadow-lg"
            >
              🆘 Quiero registrarme
            </NuxtLink>
            <NuxtLink
              to="/consultar"
              class="border-2 border-white text-white font-semibold px-8 py-4 rounded-xl text-center text-lg hover:bg-white/10 transition-colors"
            >
              Consultar mi registro
            </NuxtLink>
          </div>
        </div>
      </div>
    </section>

    <!-- Cómo funciona -->
    <section class="max-w-5xl mx-auto px-4 py-16">
      <h2
        class="font-display text-2xl font-bold text-ve-azul text-center mb-12"
      >
        ¿Cómo funciona el registro?
      </h2>

      <div class="grid md:grid-cols-4 gap-6">
        <div v-for="(paso, i) in pasos" :key="i" class="text-center">
          <div
            class="w-16 h-16 rounded-2xl flex items-center justify-center text-3xl mx-auto mb-4"
            :class="paso.bg"
          >
            {{ paso.icono }}
          </div>
          <div
            class="text-xs font-bold text-gray-400 uppercase tracking-widest mb-1"
          >
            Paso {{ i + 1 }}
          </div>
          <h3 class="font-bold text-ve-azul mb-2">{{ paso.titulo }}</h3>
          <p class="text-gray-600 text-sm">{{ paso.desc }}</p>
        </div>
      </div>
    </section>

    <!-- Qué necesitas -->
    <section class="bg-blue-50 border-y border-blue-100">
      <div class="max-w-5xl mx-auto px-4 py-12">
        <div class="grid md:grid-cols-2 gap-12 items-center">
          <div>
            <h2 class="font-display text-2xl font-bold text-ve-azul mb-4">
              ¿Qué necesitas para registrarte?
            </h2>
            <ul class="space-y-3">
              <li
                v-for="req in requisitos"
                :key="req"
                class="flex items-start gap-3"
              >
                <span class="text-green-500 font-bold text-lg mt-0.5">✓</span>
                <span class="text-gray-700">{{ req }}</span>
              </li>
            </ul>
          </div>
          <div
            class="bg-white rounded-2xl p-6 shadow-sm border border-blue-100"
          >
            <div class="font-display font-bold text-ve-azul text-lg mb-4">
              El registro toma menos de
            </div>
            <div
              class="text-7xl font-display font-extrabold text-ve-azul text-center py-4"
            >
              5 min
            </div>
            <p class="text-gray-500 text-sm text-center">
              4 pasos simples, en español,<br />desde cualquier celular.
            </p>
            <NuxtLink
              to="/registrar"
              class="mt-6 block bg-ve-azul text-white text-center font-bold py-3 rounded-xl hover:bg-ve-azul-claro transition-colors"
            >
              Comenzar registro →
            </NuxtLink>
          </div>
        </div>
      </div>
    </section>

    <!-- Aviso urgente -->
    <section class="max-w-5xl mx-auto px-4 py-12">
      <div
        class="bg-ve-rojo/5 border-2 border-ve-rojo rounded-2xl p-6 flex gap-4 items-start"
      >
        <span class="text-3xl">🚨</span>
        <div>
          <h3 class="font-bold text-ve-rojo text-lg mb-1">
            ¿Tienes una emergencia médica urgente?
          </h3>
          <p class="text-gray-700">
            No esperes al registro. Llama al <strong>171</strong> (IMPREMEDICA)
            o acude al centro de atención más cercano. Este sistema es para
            coordinar asistencia humanitaria, no para emergencias inmediatas en
            riesgo de vida.
          </p>
        </div>
      </div>
    </section>
  </div>
</template>

<script setup>
const pasos = [
  {
    icono: "👤",
    bg: "bg-blue-100",
    titulo: "Datos personales",
    desc: "Tu nombre, cédula y cómo contactarte.",
  },
  {
    icono: "📍",
    bg: "bg-red-100",
    titulo: "Ubicación afectada",
    desc: "Dónde ocurrió el daño y dónde estás ahora.",
  },
  {
    icono: "🏚️",
    bg: "bg-yellow-100",
    titulo: "Daños reportados",
    desc: "Qué perdiste o qué resultó dañado.",
  },
  {
    icono: "🤝",
    bg: "bg-green-100",
    titulo: "Número de registro",
    desc: "Guarda tu código para hacer seguimiento.",
  },
];

const requisitos = [
  "Tu nombre y apellido",
  "Número de cédula de identidad",
  "Estado y municipio donde ocurrió el daño",
  "Dirección aproximada de la vivienda afectada",
  "Un número de teléfono (si tienes)",
];
</script>
