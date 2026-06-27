<template>
  <div class="max-w-2xl mx-auto px-4 py-8">
    <!-- Encabezado -->
    <div class="text-center mb-8">
      <h1 class="font-display text-3xl font-extrabold text-ve-azul">
        Registro de Damnificado
      </h1>
      <p class="text-gray-500 mt-2">
        Completa los 4 pasos. Puedes guardar tu progreso en cualquier momento.
      </p>
    </div>

    <!-- Indicador de pasos -->
    <div class="flex items-center justify-center mb-10 gap-0">
      <template v-for="(nombre, i) in nombresPasos" :key="i">
        <div class="flex flex-col items-center">
          <button
            type="button"
            :disabled="pasoActual < i + 1"
            @click="irAPaso(i + 1)"
            class="w-10 h-10 rounded-full flex items-center justify-center font-bold text-sm transition-all duration-300 border-2 disabled:cursor-not-allowed"
            :class="{
              'bg-ve-azul text-white border-ve-azul shadow-md scale-110': pasoActual === i + 1,
              'bg-green-500 text-white border-green-500 hover:bg-green-600 cursor-pointer': pasoActual > i + 1,
              'bg-white text-gray-400 border-gray-200': pasoActual < i + 1,
            }"
          >
            <span v-if="pasoActual > i + 1">✓</span>
            <span v-else>{{ i + 1 }}</span>
          </button>
          <span
            class="text-xs mt-1 font-medium hidden sm:block"
            :class="pasoActual === i + 1 ? 'text-ve-azul' : 'text-gray-400'"
            >{{ nombre }}</span
          >
        </div>
        <div
          v-if="i < nombresPasos.length - 1"
          class="flex-1 h-0.5 mb-5 mx-1 max-w-16 transition-colors duration-300"
          :class="pasoActual > i + 1 ? 'bg-green-400' : 'bg-gray-200'"
        ></div>
      </template>
    </div>

    <!-- Alerta si ya está registrado -->
    <div
      v-if="cedulaYaRegistrada"
      class="mb-6 bg-amber-50 border border-amber-300 rounded-xl p-4 flex gap-3"
    >
      <span class="text-2xl">⚠️</span>
      <div>
        <p class="font-semibold text-amber-800">
          Esta cédula ya fue registrada
        </p>
        <p class="text-amber-700 text-sm">
          Número de registro:
          <strong>{{ cedulaYaRegistrada.numero_registro }}</strong>
          <NuxtLink to="/consultar" class="ml-2 underline"
            >Ver estado →</NuxtLink
          >
        </p>
      </div>
    </div>

    <!-- Tarjeta del formulario -->
    <div
      class="bg-white rounded-2xl shadow-sm border border-gray-100 p-6 md:p-8"
    >
      <!-- PASO 1: Datos Personales -->
      <div v-if="pasoActual === 1" class="fade-in-up">
        <h2
          class="font-display text-xl font-bold text-ve-azul mb-6 flex items-center gap-2"
        >
          <span class="text-2xl">👤</span> Datos Personales
        </h2>

        <div class="space-y-5">
          <div class="grid grid-cols-2 gap-4">
            <div>
              <label class="campo-label"
                >Nombres <span class="text-ve-rojo">*</span></label
              >
              <input
                v-model="form.nombres"
                type="text"
                class="campo-input"
                placeholder="Ej: María Elena"
              />
              <p v-if="errores.nombres" class="campo-error">
                {{ errores.nombres }}
              </p>
            </div>
            <div>
              <label class="campo-label"
                >Apellidos <span class="text-ve-rojo">*</span></label
              >
              <input
                v-model="form.apellidos"
                type="text"
                class="campo-input"
                placeholder="Ej: González Pérez"
              />
              <p v-if="errores.apellidos" class="campo-error">
                {{ errores.apellidos }}
              </p>
            </div>
          </div>

          <div class="grid grid-cols-2 gap-4">
            <div>
              <label class="campo-label"
                >Cédula de Identidad <span class="text-ve-rojo">*</span></label
              >
              <div class="flex">
                <select
                  v-model="form.tipoCedula"
                  class="campo-input rounded-r-none border-r-0 w-16"
                >
                  <option value="V">V-</option>
                  <option value="E">E-</option>
                </select>
                <input
                  v-model="form.cedula"
                  type="text"
                  class="campo-input rounded-l-none flex-1"
                  placeholder="12345678"
                  @blur="verificarCedula"
                />
              </div>
              <p v-if="errores.cedula" class="campo-error">
                {{ errores.cedula }}
              </p>
            </div>
            <div>
              <label class="campo-label"
                >Fecha de nacimiento <span class="text-ve-rojo">*</span></label
              >
              <input
                v-model="form.fechaNacimiento"
                type="date"
                class="campo-input"
              />
              <p v-if="errores.fechaNacimiento" class="campo-error">
                {{ errores.fechaNacimiento }}
              </p>
            </div>
          </div>

          <div class="grid grid-cols-2 gap-4">
            <div>
              <label class="campo-label">Teléfono / WhatsApp</label>
              <input
                v-model="form.telefono"
                type="tel"
                class="campo-input"
                placeholder="0414-1234567"
              />
              <p class="text-xs text-gray-400 mt-1">
                Para notificarte sobre asistencia
              </p>
            </div>
            <div>
              <label class="campo-label">Correo electrónico</label>
              <input
                v-model="form.email"
                type="email"
                class="campo-input"
                placeholder="tu@correo.com"
              />
            </div>
          </div>
        </div>
      </div>

      <!-- PASO 2: Ubicación -->
      <div v-if="pasoActual === 2" class="fade-in-up">
        <h2
          class="font-display text-xl font-bold text-ve-azul mb-6 flex items-center gap-2"
        >
          <span class="text-2xl">📍</span> Ubicación del Daño
        </h2>

        <div class="space-y-5">
          <div class="grid grid-cols-2 gap-4">
            <div>
              <label class="campo-label"
                >Estado <span class="text-ve-rojo">*</span></label
              >
              <select
                v-model="form.estado"
                class="campo-input"
                @change="form.municipio = ''"
              >
                <option value="">Selecciona...</option>
                <option v-for="e in estados" :key="e.nombre" :value="e.nombre">
                  {{ e.nombre }}
                </option>
              </select>
              <p v-if="errores.estado" class="campo-error">
                {{ errores.estado }}
              </p>
            </div>
            <div>
              <label class="campo-label"
                >Municipio <span class="text-ve-rojo">*</span></label
              >
              <select
                v-model="form.municipio"
                class="campo-input"
                :disabled="!form.estado"
              >
                <option value="">Selecciona...</option>
                <option v-for="m in municipiosDelEstado" :key="m" :value="m">
                  {{ m }}
                </option>
              </select>
              <p v-if="errores.municipio" class="campo-error">
                {{ errores.municipio }}
              </p>
            </div>
          </div>

          <div>
            <label class="campo-label">Parroquia</label>
            <input
              v-model="form.parroquia"
              type="text"
              class="campo-input"
              placeholder="Nombre de la parroquia"
            />
          </div>

          <div>
            <label class="campo-label"
              >Dirección de la vivienda afectada
              <span class="text-ve-rojo">*</span></label
            >
            <textarea
              v-model="form.direccionAfectada"
              class="campo-input"
              rows="2"
              placeholder="Calle, urbanización, sector, referencias..."
            ></textarea>
            <p v-if="errores.direccionAfectada" class="campo-error">
              {{ errores.direccionAfectada }}
            </p>
          </div>

          <div class="border-t border-gray-100 pt-5">
            <h3 class="font-semibold text-gray-700 mb-4">
              ¿Dónde te encuentras actualmente?
            </h3>

            <div>
              <label class="campo-label"
                >Ubicación actual <span class="text-ve-rojo">*</span></label
              >
              <input
                v-model="form.ubicacionActual"
                type="text"
                class="campo-input"
                placeholder="Casa de familiar, refugio, hotel, misma dirección..."
              />
              <p v-if="errores.ubicacionActual" class="campo-error">
                {{ errores.ubicacionActual }}
              </p>
            </div>

            <div class="mt-4">
              <label class="flex items-center gap-3 cursor-pointer">
                <input
                  v-model="form.enRefugio"
                  type="checkbox"
                  class="w-5 h-5 rounded accent-ve-azul"
                />
                <span class="font-medium text-gray-700"
                  >Estoy en un refugio oficial</span
                >
              </label>
            </div>

            <div v-if="form.enRefugio" class="mt-3">
              <label class="campo-label">Nombre o dirección del refugio</label>
              <input
                v-model="form.nombreRefugio"
                type="text"
                class="campo-input"
                placeholder="Ej: Escuela Básica Simón Bolívar, sector..."
              />
            </div>
          </div>
        </div>
      </div>

      <!-- PASO 3: Daños -->
      <div v-if="pasoActual === 3" class="fade-in-up">
        <h2
          class="font-display text-xl font-bold text-ve-azul mb-6 flex items-center gap-2"
        >
          <span class="text-2xl">🏚️</span> Daños y Situación
        </h2>

        <div class="space-y-5">
          <div>
            <label class="campo-label"
              >¿Qué daños sufriste?
              <span class="text-gray-400 font-normal"
                >(selecciona todos los que apliquen)</span
              ></label
            >
            <div class="grid grid-cols-1 gap-2 mt-2">
              <label
                v-for="tipo in tiposDano"
                :key="tipo.valor"
                class="flex items-center gap-3 p-3 rounded-xl border cursor-pointer transition-colors"
                :class="
                  form.tipoDano.includes(tipo.valor)
                    ? 'border-ve-azul bg-blue-50'
                    : 'border-gray-200 hover:border-blue-200'
                "
              >
                <input
                  type="checkbox"
                  :value="tipo.valor"
                  v-model="form.tipoDano"
                  class="w-4 h-4 accent-ve-azul"
                />
                <span class="text-sm">{{ tipo.etiqueta }}</span>
              </label>
            </div>
          </div>

          <div>
            <label class="campo-label"
              >Descripción adicional de los daños</label
            >
            <textarea
              v-model="form.descripcionDanos"
              class="campo-input"
              rows="3"
              placeholder="Cuéntanos con más detalle lo que perdiste o lo que está dañado..."
            ></textarea>
          </div>

          <div class="grid grid-cols-3 gap-4">
            <div>
              <label class="campo-label"
                >Personas en tu hogar <span class="text-ve-rojo">*</span></label
              >
              <input
                v-model.number="form.personasEnNucleo"
                type="number"
                min="1"
                max="50"
                class="campo-input"
              />
            </div>
            <div>
              <label class="campo-label">Heridos en familia</label>
              <input
                v-model.number="form.heridosEnFamilia"
                type="number"
                min="0"
                max="50"
                class="campo-input"
              />
            </div>
            <div>
              <label class="campo-label">Fallecidos</label>
              <input
                v-model.number="form.fallecidosEnFamilia"
                type="number"
                min="0"
                max="50"
                class="campo-input"
                :class="
                  form.fallecidosEnFamilia > 0 ? 'border-ve-rojo bg-red-50' : ''
                "
              />
            </div>
          </div>

          <div
            v-if="form.fallecidosEnFamilia > 0"
            class="bg-red-50 border border-red-200 rounded-xl p-4 text-sm text-red-800"
          >
            💔 Lamentamos profundamente tu pérdida. Tu registro ayudará a
            brindar apoyo a tu familia.
          </div>
        </div>
      </div>

      <!-- PASO 4: Necesidades -->
      <div v-if="pasoActual === 4" class="fade-in-up">
        <h2
          class="font-display text-xl font-bold text-ve-azul mb-6 flex items-center gap-2"
        >
          <span class="text-2xl">🤝</span> Necesidades Urgentes
        </h2>

        <div class="space-y-5">
          <div>
            <label class="campo-label"
              >¿Qué necesitas con mayor urgencia?
              <span class="text-gray-400 font-normal"
                >(puedes marcar varios)</span
              ></label
            >
            <div class="grid grid-cols-2 gap-2 mt-2">
              <label
                v-for="nec in necesidades"
                :key="nec.valor"
                class="flex items-center gap-3 p-3 rounded-xl border cursor-pointer transition-colors"
                :class="
                  form.necesidades.includes(nec.valor)
                    ? 'border-ve-rojo bg-red-50'
                    : 'border-gray-200 hover:border-red-200'
                "
              >
                <input
                  type="checkbox"
                  :value="nec.valor"
                  v-model="form.necesidades"
                  class="w-4 h-4 accent-ve-rojo"
                />
                <span class="text-sm">{{ nec.etiqueta }}</span>
              </label>
            </div>
          </div>

          <!-- Necesidad médica urgente -->
          <div
            class="border-2 rounded-xl p-4"
            :class="
              form.necesidadMedica
                ? 'border-ve-rojo bg-red-50'
                : 'border-gray-200'
            "
          >
            <label class="flex items-center gap-3 cursor-pointer">
              <input
                v-model="form.necesidadMedica"
                type="checkbox"
                class="w-5 h-5 accent-ve-rojo"
              />
              <div>
                <span class="font-semibold text-gray-800"
                  >⚕️ Tengo una necesidad médica URGENTE</span
                >
                <p class="text-xs text-gray-500 mt-0.5">
                  Esto marcará tu registro como prioritario para atención médica
                </p>
              </div>
            </label>

            <div v-if="form.necesidadMedica" class="mt-4">
              <label class="campo-label">Describe la situación médica</label>
              <textarea
                v-model="form.descripcionMedica"
                class="campo-input"
                rows="3"
                placeholder="Describe la condición médica, medicamentos que necesitas, etc..."
              ></textarea>
              <div class="mt-2 p-3 bg-red-100 rounded-lg text-xs text-red-800">
                🚨 Si es una emergencia que pone en riesgo la vida,
                <strong>llama al 171</strong> ahora mismo.
              </div>
            </div>
          </div>

          <!-- Resumen antes de enviar -->
          <div class="bg-blue-50 border border-blue-200 rounded-xl p-4">
            <h3 class="font-semibold text-ve-azul mb-3">
              📋 Resumen de tu registro
            </h3>
            <dl class="space-y-1 text-sm">
              <div class="flex gap-2">
                <dt class="text-gray-500 w-28 shrink-0">Nombre:</dt>
                <dd class="font-medium">
                  {{ form.nombres }} {{ form.apellidos }}
                </dd>
              </div>
              <div class="flex gap-2">
                <dt class="text-gray-500 w-28 shrink-0">Cédula:</dt>
                <dd class="font-medium">
                  {{ form.tipoCedula }}-{{ form.cedula }}
                </dd>
              </div>
              <div class="flex gap-2">
                <dt class="text-gray-500 w-28 shrink-0">Estado:</dt>
                <dd class="font-medium">
                  {{ form.estado }}, {{ form.municipio }}
                </dd>
              </div>
              <div class="flex gap-2">
                <dt class="text-gray-500 w-28 shrink-0">Daños:</dt>
                <dd class="font-medium">
                  {{ form.tipoDano.length }} tipo(s) reportado(s)
                </dd>
              </div>
              <div class="flex gap-2">
                <dt class="text-gray-500 w-28 shrink-0">Personas:</dt>
                <dd class="font-medium">
                  {{ form.personasEnNucleo }} en el núcleo familiar
                </dd>
              </div>
            </dl>
          </div>
        </div>
      </div>
    </div>

    <!-- Botones de navegación -->
    <div class="flex justify-between mt-6">
      <button
        v-if="pasoActual > 1"
        @click="pasoActual--"
        class="px-6 py-3 border border-gray-300 text-gray-600 rounded-xl font-semibold hover:bg-gray-50 transition-colors"
      >
        ← Anterior
      </button>
      <div v-else></div>

      <button
        v-if="pasoActual < 4"
        @click="avanzarPaso"
        class="px-8 py-3 bg-ve-azul text-white rounded-xl font-bold hover:bg-ve-azul-claro transition-colors"
      >
        Siguiente paso →
      </button>

      <button
        v-else
        @click="enviarRegistro"
        :disabled="enviando"
        class="px-8 py-3 bg-ve-rojo text-white rounded-xl font-bold hover:bg-red-700 transition-colors disabled:opacity-50 disabled:cursor-not-allowed flex items-center gap-2"
      >
        <svg
          v-if="enviando"
          class="w-5 h-5 animate-spin"
          fill="none"
          viewBox="0 0 24 24"
        >
          <circle
            class="opacity-25"
            cx="12"
            cy="12"
            r="10"
            stroke="currentColor"
            stroke-width="4"
          />
          <path
            class="opacity-75"
            fill="currentColor"
            d="M4 12a8 8 0 018-8V0C5.4 0 0 5.4 0 12h4z"
          />
        </svg>
        {{ enviando ? "Registrando..." : "✅ Completar registro" }}
      </button>
    </div>

    <!-- Error global -->
    <div
      v-if="errorGlobal"
      class="mt-4 bg-red-50 border border-red-200 rounded-xl p-4 text-ve-rojo text-sm"
    >
      ❌ {{ errorGlobal }}
    </div>
  </div>
</template>

<script setup>
import {
  estadosVenezuela,
  tiposDano,
  necesidadesUrgentes,
} from "~/utils/venezuela.js";

const router = useRouter();
const { registrarDamnificado, verificarCedulaExistente } = useRegistro();

// Catálogos — referencia directa al import, sin re-asignar con alias roto
const estados = estadosVenezuela;
const necesidades = necesidadesUrgentes;
// tiposDano se usa directamente desde el import en el template

const nombresPasos = ["Personal", "Ubicación", "Daños", "Necesidades"];
const pasoActual = ref(1);
const enviando = ref(false);
const errorGlobal = ref(null);
const cedulaYaRegistrada = ref(null);

const form = reactive({
  // Paso 1
  nombres: "",
  apellidos: "",
  tipoCedula: "V",
  cedula: "",
  fechaNacimiento: "",
  telefono: "",
  email: "",
  // Paso 2
  estado: "",
  municipio: "",
  parroquia: "",
  direccionAfectada: "",
  ubicacionActual: "",
  enRefugio: false,
  nombreRefugio: "",
  // Paso 3
  tipoDano: [],
  descripcionDanos: "",
  personasEnNucleo: 1,
  heridosEnFamilia: 0,
  fallecidosEnFamilia: 0,
  // Paso 4
  necesidades: [],
  necesidadMedica: false,
  descripcionMedica: "",
});

// Objeto de errores como ref para reactividad correcta en Vue 3
const errores = ref({});

const municipiosDelEstado = computed(() => {
  if (!form.estado) return [];
  const e = estados.find((e) => e.nombre === form.estado);
  return e?.municipios || [];
});

const verificarCedula = async () => {
  if (!form.cedula || form.cedula.length < 5) return;
  const cedulaCompleta = `${form.tipoCedula}-${form.cedula}`;
  const resultado = await verificarCedulaExistente(cedulaCompleta);
  cedulaYaRegistrada.value = resultado.existe ? resultado.registro : null;
};

const validarPaso = () => {
  // Reemplazar referencia completa para disparar reactividad
  const nuevosErrores = {};

  if (pasoActual.value === 1) {
    if (!form.nombres.trim()) nuevosErrores.nombres = "El nombre es requerido";
    if (!form.apellidos.trim())
      nuevosErrores.apellidos = "El apellido es requerido";
    if (!form.cedula.trim()) nuevosErrores.cedula = "La cédula es requerida";
    if (!form.fechaNacimiento)
      nuevosErrores.fechaNacimiento = "La fecha de nacimiento es requerida";
  }

  if (pasoActual.value === 2) {
    if (!form.estado) nuevosErrores.estado = "Selecciona el estado";
    if (!form.municipio) nuevosErrores.municipio = "Selecciona el municipio";
    if (!form.direccionAfectada.trim())
      nuevosErrores.direccionAfectada = "La dirección es requerida";
    if (!form.ubicacionActual.trim())
      nuevosErrores.ubicacionActual = "Indica dónde estás actualmente";
  }

  errores.value = nuevosErrores;
  return Object.keys(nuevosErrores).length === 0;
};

const irAPaso = (paso) => {
  if (paso === pasoActual.value) return;
  if (paso < pasoActual.value) {
    pasoActual.value = paso;
    window.scrollTo({ top: 0, behavior: "smooth" });
    return;
  }
  avanzarPaso();
};

const avanzarPaso = () => {
  if (validarPaso()) {
    pasoActual.value++;
    window.scrollTo({ top: 0, behavior: "smooth" });
  }
};

const enviarRegistro = async () => {
  errorGlobal.value = null;
  enviando.value = true;

  const datosFinal = {
    ...form,
    cedula: `${form.tipoCedula}-${form.cedula}`,
  };

  const resultado = await registrarDamnificado(datosFinal);

  if (resultado.exito) {
    router.push({
      path: "/confirmacion",
      query: {
        numero: resultado.data.numero_registro,
        nombre: `${form.nombres} ${form.apellidos}`,
      },
    });
  } else {
    errorGlobal.value =
      resultado.error || "Ocurrió un error. Intenta de nuevo.";
    enviando.value = false;
  }
};
</script>

<style scoped>
.campo-label {
  @apply block text-sm font-semibold text-gray-700 mb-1.5;
}

.campo-input {
  @apply w-full border border-gray-200 rounded-xl px-4 py-2.5 text-gray-800 text-sm
    focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent
    transition-all duration-150 bg-gray-50 focus:bg-white;
}

.campo-error {
  @apply text-xs  mt-1;
}
</style>
