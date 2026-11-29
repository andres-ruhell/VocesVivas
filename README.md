# Voces Vivas

App iOS nativa para **aprender lenguas indígenas de México** y conocer los pueblos que las hablan. El curso es un **viaje**: cada lengua se aprende recorriendo los pueblos donde se habla, y cada lección terminada deja una **estampilla sellada** en un pasaporte.

Tres cursos —náhuatl, maya yucateco y zapoteco del Istmo—, 10 lecciones repartidas en 5 destinos, 50 palabras con audio, y un mapa con 20 lenguas del país.

**Todo funciona sin conexión.** No hay cuentas, no se piden datos personales y la app no cobra nada.

Proyecto final de la materia de Aplicaciones Móviles.

![Las tres pestañas principales](capturas/mosaico-pestanas.png)

## Qué hace

| | |
|---|---|
| **Viaje** | El pasaporte y sus paradas: un pueblo real por unidad, con sus estampillas, la racha, los puntos y la postal del día. Con el GPS, cada parada dice a cuántos kilómetros está de ti |
| **Repasar** | Repetición espaciada: cada palabra vuelve a los 1, 2, 4, 7 o 15 días según cuántas veces la aciertes |
| **Mapa** | 20 lenguas ubicadas y coloreadas por su grado de riesgo de desaparición; con el GPS, las ordena por cercanía |
| **Perfil** | Racha, puntos, avance por curso y seis medallas |

### El viaje

![El pasaporte, otro curso y una estampilla recién sellada](capturas/mosaico-viaje.png)

Las unidades son **paradas**: Cuetzalan del Progreso, Milpa Alta, Valladolid, Felipe Carrillo Puerto y Juchitán de Zaragoza. Las lecciones son **estampillas** que se pegan en la página de su parada, y al terminarlas quedan selladas con la fecha —en naranja si hubo errores, en dorado si no—. Cuando se sellan todas las de una parada, la página muestra la palomita *Visitado*.

Todo el pasaporte está dibujado con código: las grecas escalonadas y el borde dentado de las estampillas son `Shape` de SwiftUI, no imágenes.

### Las lecciones

![Una lección de principio a fin](capturas/mosaico-leccion.png)

Cada lección son seis pasos: cinco preguntas y un ejercicio de unir pares. Hay cuatro tipos de pregunta que se alternan solos:

- **¿Qué significa?** — suena la palabra, eliges la traducción
- **¿Cómo se dice?** — lees el español, eliges el término
- **¿Cuál oíste?** — solo suena: la palabra está oculta
- **Unir pares** — cuatro palabras y cuatro significados revueltos

Empiezas con tres vidas. Cada palabra tiene un botón para repetirla **a media velocidad sin que cambie el tono**, que es como se aprende a pronunciar.

![Otros ejercicios y el mapa con GPS](capturas/mosaico-ejercicios-mapa.png)

## Cómo correrlo

Necesitas Xcode 17 o posterior y un simulador de iPhone con iOS 17 o superior. No hay dependencias externas: ni CocoaPods, ni SPM, ni nada que descargar.

```sh
open ios/VocesVivas.xcodeproj
```

Esquema **VocesVivas**, un simulador de iPhone, y Run.

Para probar el GPS, dale una ubicación falsa al simulador:

```sh
xcrun simctl location booted set 20.9674,-89.5926
```

Son las coordenadas de Mérida: la lengua más cercana debe salir el maya, a 96 km.

El `.xcodeproj` se genera con [XcodeGen](https://github.com/yonaskolb/XcodeGen) a partir de `project.yml`, pero **ya viene generado**. Solo si cambias `project.yml` hay que correr `xcodegen generate`.

## Cómo está hecho

Swift y SwiftUI, 40 archivos y unas 2,600 líneas, en seis capas donde cada una solo conoce a la de abajo:

| Carpeta | Qué contiene |
|---|---|
| `Modelos/` | `Palabra`, `Leccion`, `Unidad`, `Destino`, `Lengua`, `Ejercicio`, `Logro` |
| `Datos/` | `ContenidoRepositorio` lee el JSON; `ProgresoRepositorio` guarda el avance |
| `Servicios/` | `Puntos`, `RachaServicio`, `RepasoServicio`, `GeneradorEjercicios`, `Reproductor`, `Ubicacion`, `Notificaciones` |
| `VistaModelos/` | Uno por pantalla |
| `Vistas/` | Las pantallas y los componentes reutilizables |
| `App/` | Arranque y pestañas |

Las reglas del curso no viven en las pantallas: cuánto XP vale una lección está en `Puntos`, cuándo vuelve una palabra en `RepasoServicio`, cuándo sube la racha en `RachaServicio`. Cambiar una regla es tocar un archivo.

Solo frameworks del sistema: SwiftUI, Foundation, AVFoundation, CoreLocation, MapKit y UserNotifications.

## Agregar una lengua

No hay que programar. Se edita `ios/VocesVivas/contenido.json` —cada lección lleva su `destino` con nombre, estado y coordenadas—, se agregan los `.m4a` a `ios/VocesVivas/Audio/` y el viaje aparece solo en el selector con sus paradas y sus estampillas.

Así se agregó el curso de zapoteco del Istmo: dos lecciones, diez palabras, diez audios y una parada nueva, **sin tocar una línea de Swift**.

## Dos advertencias importantes

**El audio no es de hablantes nativos.** Se generó con voz sintética, dándole a cada palabra una reescritura fonética. Sirve para probar el reproductor y **no sirve para aprender pronunciación**. Sustituirlo por grabaciones hechas con permiso de la comunidad es la tarea pendiente más importante del proyecto.

**El contenido lingüístico no está validado.** Las 50 palabras son vocabulario documentado y de uso común, tomado de referencias publicadas, pero ningún hablante las ha revisado. La app lo advierte en pantalla y siempre declara la variante que está enseñando.

Las cifras de hablantes son aproximadas del Censo 2020 del INEGI y el grado de riesgo sigue la clasificación del INALI; deben cargarse del catálogo oficial antes de cualquier uso real. Los puntos del mapa marcan una región de referencia, no una frontera.

## Qué falta

- La app de Android.
- El servidor Node.js, para actualizar contenido sin publicar una versión nueva.
- Grabaciones con hablantes y permiso documentado.
- El buscador con filtros del catálogo y la pantalla de reporte de error.
