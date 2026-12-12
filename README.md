# Agua Lima

Plataforma estática de investigación sobre la **gestión de la escasez de agua potable y el crecimiento de la demanda urbana en Lima Metropolitana y Callao**. Universidad Nacional Tecnológica de Lima Sur (UNTELS), Ingeniería de Sistemas, Dinámica y Simulación de Sistemas, 2026-II.

Incluye nueve secciones, dashboard con filtros, comparación de nueve escenarios, explorador de políticas precalculadas, sensibilidad de 38 parámetros, validación numérica, diagramas originales, biblioteca documental y modo presentación.

## Ejecutar localmente

El sitio publicado solo necesita un servidor de archivos estáticos. No utiliza backend, bases de datos ni compilación. Para revisar localmente, con Node instalado:

```powershell
node tools/serve.cjs
```

Abrir **http://127.0.0.1:4173**. También sirve Live Server o cualquier servidor HTTP estático. No abrir `index.html` mediante `file://`: los módulos ES y la carga de JSON requieren HTTP. Node se usa únicamente como herramienta local; no es un servidor de producción de la plataforma.

## Tecnologías

HTML5, CSS3, JavaScript ES modules, Chart.js 4.4.8 (MIT), Lucide 0.468.0 (ISC), visor PDF nativo y LocalStorage para el tema. Las librerías y fuentes están alojadas localmente. DM Sans y Manrope se distribuyen bajo SIL Open Font License; sus licencias están en `assets/vendor/`. Los diagramas y capturas proceden del informe del equipo. `lima-atlas.svg` es una ilustración conceptual creada para el sitio y no constituye cartografía oficial.

## Estructura

- `index.html`: documento semántico, navegación y metadatos.
- `css/`: estilos generales, dashboard, temas, responsive y fuentes.
- `js/`: interfaz, gráficas, escenarios, sensibilidad, validación, documentos y presentación.
- `data/`: JSON con series, parámetros, ecuaciones, procedencia y auditoría.
- `datasets/`: CSV completos por corrida y resumen de escenarios.
- `documents/`: informe, modelo MDL, Forrester PDF y doce VDFX originales.
- `assets/`: imágenes extraídas del informe, ilustración, iconos, librerías y fuentes.
- `tools/`: extracción de fuentes, actualización de datos, servidor local y verificaciones.
- `.github/workflows/pages.yml`: publicación del contenido estático en GitHub Pages.

## Datos y trazabilidad

Las **12 corridas VDFX originales** tienen prioridad sobre las tablas redondeadas del informe. Hay 257 observaciones entre 2024 y 2040, cada 0,0625 años, por corrida; E0_Validacion contiene 513 observaciones, cada 0,03125 años. El sitio no ejecuta el modelo ni inventa combinaciones de políticas.

`data/timeseries.json` conserva los float64 extraídos y sus archivos de origen. Los CSV contienen los mismos valores. `data/extraction-audit.json` registra hashes SHA-256, resolución y verificaciones por archivo. `data/report-points.json` conserva los puntos del informe para contraste. En sensibilidad, solo el consumo base inicial cuenta con sus tres VDFX; los demás 37 parámetros se transcriben de la tabla 8 y se identifican como reproducción en Python. No se presentan como mediciones ni nuevas ejecuciones de Python en este proyecto.

El lector `tools/extract-vdfx.cjs` es específico para la estructura de **este MDL y estos archivos Vensim 11.1**. Interpreta la tabla de campos, máscaras de almacenamiento y dobles binarios. Comprueba el eje temporal, el número de datos, valores finitos, identidades de caudal y cobertura y límites físicos. No es un lector universal de VDFX: si cambia la estructura del modelo, se debe revisar el mapeo y contrastar una exportación oficial de Vensim antes de usarlo.

Las diferencias numéricas de validación se calculan en la interfaz con precisión completa. La cobertura se muestra en porcentaje; sus diferencias se expresan en puntos porcentuales. El agua no facturada también se transforma de fracción a porcentaje. No se confunde la población sin acceso con la brecha en m³/s. El consumo base neto de 210 L/hab/día y la proporción física de pérdidas de 0,6 son supuestos de calibración.

La guía técnica no fue proporcionada. Sus resultados de sensibilidad solo están disponibles a través del informe. El contexto y las referencias reproducen el documento recibido; no se presentan como una actualización estadística a la fecha de publicación.

## Actualizar los datos

1. Guardar las corridas originales en `documents/`, conservando sus nombres.
2. Si se actualizó el informe, ejecutar su extracción y reconstruir las tablas:

```powershell
& ([scriptblock]::Create((Get-Content -Raw -Encoding UTF8 tools/extract.ps1)))
node tools/build-data.cjs
```

3. Extraer las series completas, recalcular los resultados y crear los CSV:

```powershell
node tools/extract-vdfx.cjs
node tools/build-resources.cjs
```

4. Revisar `data/extraction-audit.json`, las procedencias y el dashboard. No sustituir las series originales por curvas interpoladas. Mantener resultados Python y Vensim identificados por separado.

La extracción se detiene ante una estructura temporal inesperada o una identidad incompatible. Cambiar el nombre o agregar variables al MDL exige revisar el lector antes de actualizar sus posiciones de campos.

## Documentos y revisión de publicación

El informe y el MDL originales se conservan. El PDF generado contiene 36 páginas, incluidas las dos páginas horizontales (17 y 20); se renderizaron todas las páginas para revisar tablas, diagramas y referencias. La revisión del texto y de las propiedades del Word no detectó DNI, teléfonos, correos privados ni datos de contacto de los autores. Se mantienen los nombres académicos de la portada. No se añadieron perfiles ni fotografías personales.

Para reemplazar el informe, usar `documents/informe-final.docx` y su PDF correspondiente. Conservar las páginas horizontales, tablas, diagramas y referencias. Revisar visualmente todas las páginas después de convertir y ejecutar `node tools/build-resources.cjs` para actualizar los tamaños reales. El generador solo ofrece archivos que existen; no crea enlaces ficticios. La guía técnica puede agregarse cuando se disponga de su archivo y autorización de publicación.

## Publicar en GitHub Pages

Repositorio público: https://github.com/neyfernandez26/escasez-agua-lima

Dirección de GitHub Pages: https://neyfernandez26.github.io/escasez-agua-lima/

El repositorio usa GitHub Actions para desplegar automáticamente cada cambio en `main`. Para configurar una copia nueva:

```powershell
git init
git add .
git commit -m "Implementa plataforma Agua Lima con datos originales de Vensim"
git branch -M main
git remote add origin https://github.com/neyfernandez26/escasez-agua-lima.git
git push -u origin main
```

En **Settings → Pages → Build and deployment → Source**, seleccionar **GitHub Actions**. El workflow publica únicamente `index.html`, `css`, `js`, `data`, `assets`, `documents`, `datasets` y `.nojekyll`. Las herramientas locales, dependencias de prueba y temporales no entran al artefacto. Tras el workflow, abrir la URL que GitHub proporcione y comprobar el sitio. El estado de cada despliegue se puede comprobar en la pestaña Actions del repositorio.

Todas las rutas de la aplicación son relativas. La navegación interna utiliza fragmentos (`#dashboard`, etc.), de modo que funciona bajo el subdirectorio de un repositorio.

## Verificación

Con el servidor local activo, `tools/verify.cjs` realiza comprobaciones de integridad y enlaces, y una revisión de navegador en escritorio y móvil. Las pruebas usan Playwright como herramienta de desarrollo; no es una dependencia del sitio:

```powershell
npm.cmd install --prefix tmp/browser --cache tmp/npm-cache playwright --no-audit --no-fund
node tools/verify.cjs
```

El script usa un navegador Chromium instalado. Se puede indicar la ruta mediante `AGUA_BROWSER`; si no, intenta Brave y Edge. Revisa las nueve rutas, los JSON, las descargas, filtros, comparación, combinaciones no simuladas, persistencia del tema, presentación, reproducción temporal y ausencia de errores de consola. Los resultados y capturas quedan en `tmp/` y no se publican.

Verificación manual de publicación: recorrer todas las secciones, descargar el informe y los datos, abrir el Forrester, probar el móvil y el tema oscuro, activar presentación y usar las flechas; salir con Escape. Revisar Network y Console del navegador para detectar 404 o errores. En móviles cuyo navegador no incluya visor PDF, utilizar los botones de apertura y descarga.

## Limitaciones de interpretación

Las corridas representan comportamientos posibles bajo los supuestos del modelo. La estabilidad numérica no equivale a validación empírica ni a predicciones garantizadas. E8 modifica el acceso inicial y no representa una política. E7 reduce la brecha aproximadamente 40,06 %, pero mantiene un déficit de 5,621246 m³/s en 2040.
