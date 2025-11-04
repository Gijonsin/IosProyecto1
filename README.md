# 📱 Guía de Exposición - Proyecto Consumo Responsable de Agua

## 🎯 Resumen del Proyecto

Esta es una aplicación macOS que ayuda a los usuarios a **monitorear y controlar su consumo de agua** de forma responsable. La app registra el consumo diario, muestra gráficas visuales, alerta cuando se excede el límite recomendado y proporciona consejos para ahorrar agua.

---

## 🏗️ Arquitectura de la Aplicación

La aplicación sigue el patrón **MVC (Modelo-Vista-Controlador)**:

### 📦 MODELO (Lógica de Negocio)

- **ConsumptionManager** → Cerebro de la app, gestiona todos los datos
- **WaterConsumptionEntry** → Representa una entrada individual de consumo

### 🎨 VISTA (Interfaz Visual)

- **Main.storyboard** → Diseño visual de la interfaz
- **GraphView** → Vista personalizada que dibuja las gráficas

### 🎮 CONTROLADOR (Coordinador)

- **ViewController** → Conecta la interfaz con la lógica
- **AppDelegate** → Gestiona el ciclo de vida de la app

---

## 📁 Estructura de Archivos

```
ProyectoConsumoResponsable/
│
├── main.m                         → Punto de entrada de la app
├── AppDelegate.h / .m             → Gestor del ciclo de vida
├── ViewController.h / .m          → Controlador principal
│
├── ConsumptionManager.h / .m      → Gestor de datos (SINGLETON)
├── WaterConsumptionEntry.h / .m   → Modelo de datos individual
│
├── GraphView.h / .m               → Vista personalizada de gráficas
│
└── Main.storyboard                → Diseño visual de la interfaz
```

---

## 🔑 Componentes Clave Explicados

### 1️⃣ **main.m** - Punto de Entrada

- **Función**: Arranca toda la aplicación
- **Qué hace**: Inicia `NSApplicationMain()` que carga la interfaz y comienza el ciclo de eventos
- **Analogía**: Es como el motor de un carro que arranca todo

### 2️⃣ **AppDelegate** - Gestor de la Aplicación

- **Función**: Recibe notificaciones del sistema sobre el estado de la app
- **Métodos importantes**:
  - `applicationDidFinishLaunching` → Cuando la app termina de cargar
  - `applicationWillTerminate` → Cuando la app va a cerrarse
- **Analogía**: Es como un asistente personal que avisa cuando algo importante ocurre

### 3️⃣ **WaterConsumptionEntry** - Modelo de Datos

- **Función**: Representa UNA entrada de consumo (fecha + litros)
- **Propiedades**:
  - `date` → Fecha del consumo
  - `litersConsumed` → Cantidad de litros
- **Características especiales**:
  - Implementa `NSSecureCoding` para poder guardarse en disco
- **Analogía**: Es como una ficha en un cuaderno: "30/10: 50 litros"

### 4️⃣ **ConsumptionManager** - Cerebro de la App (SINGLETON)

- **Función**: Gestiona TODOS los datos de consumo
- **Patrón Singleton**: Solo existe UNA instancia en toda la app
- **Métodos principales**:
  - `registerConsumption:` → Registra nuevo consumo
  - `getTotalConsumptionForToday` → Calcula consumo del día
  - `getConsumptionSummaryForLastDays:` → Genera resumen para gráficas
  - `clearAllConsumptionData` → Borra todo el historial
- **Persistencia**: Guarda datos en `NSUserDefaults` (no se pierden al cerrar la app)
- **Analogía**: Es como un libro de registros único que todos consultan

### 5️⃣ **ViewController** - Coordinador Principal

- **Función**: Conecta la interfaz visual con la lógica de datos
- **Outlets** (conexiones a la interfaz):
  - `litersInputTextField` → Campo de entrada de litros
  - `alertMessageLabel` → Mensaje de alerta (rojo/verde)
  - `recommendationLabel` → Consejo de ahorro
  - `weeklyGraphBox` → Contenedor de gráfica semanal
  - `monthlyGraphBox` → Contenedor de gráfica mensual
- **Acciones** (respuestas a eventos):
  - `registerConsumptionAction:` → Cuando presionas "Registrar"
  - `clearDataAction:` → Cuando presionas "Borrar Datos"
- **Método clave**: `updateUI` → Actualiza toda la interfaz
- **Sistema de Notificaciones**: Se suscribe a cambios de datos para actualizar automáticamente

### 6️⃣ **GraphView** - Vista de Gráficas

- **Función**: Dibuja las gráficas de barras personalizadas
- **Propiedades**:
  - `dataToDisplay` → Diccionario con los datos a graficar
  - `graphTitle` → Título de la gráfica
  - `isWeekly` → Si es semanal (7 días) o mensual (30 días)
- **Método principal**: `drawRect:` → Aquí ocurre toda la magia del dibujo
- **Características**:
  - Escala automática según los datos
  - Línea roja de umbral en gráfica semanal (250L)
  - Etiquetas de fechas y valores
  - Mensaje cuando no hay datos
- **Analogía**: Es como un artista que pinta las gráficas cada vez que hay nuevos datos

---

## 🔄 Flujo de Datos de la Aplicación

### Cuando el usuario registra consumo:

```
1. Usuario escribe "50" y presiona "Registrar"
   ↓
2. ViewController recibe la acción (registerConsumptionAction)
   ↓
3. ViewController valida el número (debe ser > 0)
   ↓
4. ViewController llama a ConsumptionManager.registerConsumption(50)
   ↓
5. ConsumptionManager:
   - Busca si ya existe entrada para HOY
   - Si existe: suma 50 a los litros existentes (ACUMULACIÓN)
   - Si NO existe: crea nueva entrada con fecha de hoy
   - Ordena las entradas por fecha
   - Guarda en NSUserDefaults (PERSISTENCIA)
   - Envía notificación de cambio de datos
   ↓
6. ViewController recibe la notificación
   ↓
7. ViewController llama a updateUI()
   ↓
8. updateUI() actualiza:
   - Gráfica semanal con datos de últimos 7 días
   - Gráfica mensual con datos de últimos 30 días
   - Mensaje de alerta (rojo si excede 250L, verde si está bien)
   - Nueva recomendación aleatoria
   ↓
9. GraphView recibe nuevos datos
   ↓
10. GraphView se redibuja automáticamente (drawRect)
    ↓
11. Usuario ve las gráficas actualizadas ✅
```

---

## 💾 Persistencia de Datos

### ¿Cómo se guardan los datos?

1. **NSKeyedArchiver** → Convierte objetos en datos binarios (serialización)
2. **NSUserDefaults** → Almacén de preferencias del sistema (como un mini-database)
3. **Clave**: `"WaterConsumptionEntries"`

### ¿Cuándo se guardan?

- Cada vez que se registra un consumo
- Cada vez que se borra el historial

### ¿Cuándo se cargan?

- Cuando se crea el `ConsumptionManager` por primera vez (Singleton)

### ¿Por qué es seguro?

- Implementa `NSSecureCoding` → Verifica que los datos cargados sean del tipo correcto

---

## 🎨 Sistema de Notificaciones

### ¿Qué es una notificación?

Es un mensaje que se envía a TODA la app cuando algo importante ocurre.

### Notificación principal:

**`ConsumptionDataDidUpdateNotification`**

- Se envía cuando los datos de consumo cambian
- Quien la escucha: `ViewController`
- Qué hace cuando la recibe: Llama a `updateUI()`

### Analogía:

Es como un anuncio por altavoz en un centro comercial: "¡Atención todos! Los datos han cambiado."

---

## 🚨 Sistema de Alertas

### Umbral diario: **250 litros**

### Lógica:

```
Si consumo HOY >= 250 litros:
   → Mostrar mensaje ROJO: "¡ALERTA! Has excedido 250 litros"

Si consumo HOY < 250 litros:
   → Mostrar mensaje VERDE: "¡EXCELENTE! Sigue así"
```

### ¿Por qué 250 litros?

Según la OMS (Organización Mundial de la Salud), el consumo promedio responsable es de 150-250 litros por persona al día.

---

## 📊 Sistema de Gráficas

### Dos tipos de gráficas:

#### 1. **Gráfica Semanal (7 días)**

- Muestra últimos 7 días
- Línea roja de umbral en 250L
- Formato de fechas: "dd/MM" (ejemplo: "30/10")

#### 2. **Gráfica Mensual (30 días)**

- Muestra últimos 30 días
- Umbral diferente (7500L total = 250L × 30 días)
- Formato de fechas: "dd/MM" (ejemplo: "30/10")

### Características técnicas:

- **Escalado automático**: Si el consumo excede el umbral, la gráfica se ajusta
- **Barras azules**: Color consistente para todas las barras
- **Etiquetas**:
  - Arriba de cada barra: valor exacto en litros
  - Abajo de cada barra: fecha
  - Eje Y: valor máximo

---

## 🎓 Conceptos Importantes para la Exposición

### 1. **Patrón MVC (Modelo-Vista-Controlador)**

- **Modelo**: Datos y lógica de negocio (ConsumptionManager, WaterConsumptionEntry)
- **Vista**: Interfaz visual (Storyboard, GraphView)
- **Controlador**: Coordinador (ViewController)

### 2. **Patrón Singleton**

- Solo UNA instancia del objeto en toda la app
- Se accede con `[ConsumptionManager sharedManager]`
- Garantiza consistencia de datos

### 3. **Serialización (NSCoding)**

- Convertir objetos en datos binarios para guardarlos
- Permite persistencia de datos

### 4. **Sistema de Notificaciones**

- Comunicación desacoplada entre componentes
- Permite que múltiples partes reaccionen a un cambio

### 5. **Outlets e IBActions**

- **Outlet**: Conexión del código a un elemento visual
- **IBAction**: Método que responde a un evento del usuario

### 6. **Custom Views (NSView)**

- Vistas personalizadas que podemos dibujar manualmente
- GraphView hereda de NSView
- Método `drawRect:` para dibujar

---

## 💡 Puntos Fuertes para Destacar

1. ✅ **Persistencia de datos**: Los datos NO se pierden al cerrar la app
2. ✅ **Interfaz clara e intuitiva**: Gráficas visuales fáciles de entender
3. ✅ **Sistema de alertas**: Notifica cuando se excede el consumo
4. ✅ **Educación**: Proporciona recomendaciones para ahorrar agua
5. ✅ **Acumulación inteligente**: Suma consumos del mismo día
6. ✅ **Escalado automático**: Las gráficas se ajustan a cualquier valor
7. ✅ **Arquitectura limpia**: Separación clara de responsabilidades (MVC)
8. ✅ **Código documentado**: Todos los archivos tienen comentarios explicativos

---

## 🎤 Sugerencias para la Exposición

### 1. **Introducción (2 min)**

- Problema: Desperdicio de agua
- Solución: App de monitoreo
- Objetivo: Promover consumo responsable

### 2. **Demostración en Vivo (3 min)**

- Mostrar la app funcionando
- Registrar consumo
- Mostrar gráficas actualizándose
- Mostrar alerta roja y verde
- Mostrar recomendaciones

### 3. **Arquitectura (5 min)**

- Explicar patrón MVC con diagrama
- Mostrar flujo de datos (uso del diagrama de arriba)
- Explicar patrón Singleton
- Explicar sistema de notificaciones

### 4. **Código Importante (5 min)**

- Mostrar `registerConsumption:` (lógica de acumulación)
- Mostrar `drawRect:` (dibujo de gráficas)
- Mostrar `updateUI` (actualización de interfaz)
- Destacar comentarios del código

### 5. **Conclusión (1 min)**

- Logros técnicos
- Impacto social (ahorro de agua)
- Futuras mejoras

---

## 🔮 Posibles Preguntas y Respuestas

### P: ¿Por qué usaron el patrón Singleton?

**R**: Para garantizar que solo exista UN gestor de datos en toda la app. Esto previene inconsistencias y facilita el acceso desde cualquier parte del código.

### P: ¿Dónde se guardan los datos?

**R**: En NSUserDefaults, que es un almacén de preferencias del sistema de macOS. Los datos se serializan usando NSKeyedArchiver.

### P: ¿Qué pasa si registro varios consumos en un día?

**R**: La app es inteligente y ACUMULA los consumos del mismo día. Si registras 50L en la mañana y 100L en la tarde, el total será 150L.

### P: ¿Por qué dibujamos las gráficas manualmente?

**R**: Para tener control total sobre la apariencia y el comportamiento. Podemos personalizar colores, etiquetas, escalado y la línea de umbral.

### P: ¿Cómo se comunican los componentes?

**R**: Usamos el sistema de Notificaciones de Cocoa. Cuando los datos cambian, se envía una notificación y el ViewController actualiza la interfaz automáticamente.

### P: ¿Es segura la app?

**R**: Sí, usamos NSSecureCoding que verifica que los datos cargados sean del tipo correcto, previniendo inyección de objetos maliciosos.

---

## 🚀 ¡Todo listo para la exposición!

Ahora tienes:

- ✅ Código completamente documentado
- ✅ Comprensión clara de la arquitectura
- ✅ Flujo de datos bien explicado
- ✅ Puntos clave para destacar
- ✅ Respuestas a posibles preguntas

**¡Mucha suerte en tu exposición!** 💪🎓
