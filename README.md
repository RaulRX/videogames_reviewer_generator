# Videogames Reviewer Generator

Pipeline de dos LLM para filtrar y estructurar reseñas de videojuegos a partir de un
dataset "crudo" de Steam.

> **El entregable final es [`notebook/Ejercicio_2_resuelto.ipynb`](notebook/Ejercicio_2_resuelto.ipynb).**
> El notebook `notebook/Ejercicio 2.ipynb` es un script de pruebas usado durante el
> desarrollo y **no forma parte de la entrega**.

## 1. Autor, correo y repositorio

- **Autor**: Raúl Sánchez Serrano
- **Correo**: raulsserrano.95@gmail.com
- **Repositorio**: [github.com/RaulRX/videogames_reviewer_generator](https://github.com/RaulRX/videogames_reviewer_generator)

## 2. Descripción del proyecto

El proyecto parte de [`docs/videogames_reviews.csv`](docs/videogames_reviews.csv), un
dataset de 20.000 reseñas de videojuegos con las columnas `Contenido` (texto de la
reseña), `Valoración` (Recomendado / No recomendado) y `Recomendado_binario`. El
objetivo es extraer información valiosa de esas reseñas mediante dos llamadas
encadenadas a LLM, cada una con una única responsabilidad:

**Preprocesado**: se descartan las filas con `Contenido` nulo y se seleccionan las 100
reseñas con más caracteres, por ser las que previsiblemente contienen más información
analizable.

**Parte de análisis (filtrado)**: un primer LLM recibe esas 100 reseñas en lotes y
decide, reseña a reseña, si aporta información real y accionable sobre un videojuego
(mecánicas, rendimiento, bugs, historia, dificultad, precio, etc.) frente a ruido,
spam o desahogo emocional sin contenido. El resultado es una lista de ids relevantes
junto con el nombre del juego (si se menciona) y el motivo de la selección (en la
ejecución de referencia del notebook, 79 de las 100 reseñas se consideran relevantes).
El system prompt de esta fase está en
[`docs/instructions/relevant_information.txt`](docs/instructions/relevant_information.txt).

**Parte de output (extracción estructurada)**: sobre el subconjunto ya filtrado, un
segundo LLM extrae información estructurada por reseña conforme a un esquema JSON, con
más de las 3 entidades mínimas requeridas: `review_date`, `sentiment`, `recommended`,
`game`, `positive_aspects` y `negative_aspects`. El system prompt de esta fase está en
[`docs/instructions/output_information.txt`](docs/instructions/output_information.txt).

Separar el proceso en dos pasos responde a que los modelos de lenguaje rinden mejor
cuando se les asigna una tarea concreta por llamada, en vez de pedirles que filtren y
extraigan información en un único prompt.

## 3. Estructura del proyecto

```
videogames_reviewer_generator/
├── README.md
├── Makefile
├── requirements.txt
├── env-template
├── notebook/
│   ├── Ejercicio 2.ipynb              # script de pruebas/desarrollo (NO es el entregable)
│   └── Ejercicio_2_resuelto.ipynb     # ENTREGABLE FINAL del ejercicio
└── docs/
    ├── videogames_reviews.csv             # dataset de entrada (20.000 reseñas)
    ├── analisis_videojuegos_resultados.csv # ejemplo de salida de referencia
    └── instructions/
        ├── relevant_information.txt   # system prompt · fase de análisis
        └── output_information.txt     # system prompt · fase de output
```

- [`README.md`](README.md) — este documento.
- [`Makefile`](Makefile) — automatiza la creación del entorno (`setup`, `venv`, `sync`,
  `kernel`, `check`), la apertura de JupyterLab (`notebook`) y la limpieza del entorno
  virtual (`clean`). El target `notebook` apunta a `notebook/Ejercicio_2_resuelto.ipynb`,
  que es el **entregable final** del ejercicio.
- [`requirements.txt`](requirements.txt) — dependencias del proyecto: `pandas` para el
  tratamiento del dataset, `google-genai` y `groq` como clientes de los proveedores de
  LLM, `python-dotenv` para cargar variables de entorno, y `transformers`/`huggingface_hub`
  para el tokenizer usado en la estimación de tokens de Groq, entre otras.
- [`env-template`](env-template) — plantilla de variables de entorno necesarias para
  ejecutar el notebook. Se copia a `.env` (fichero no versionado) y se rellenan los
  valores reales; el contenido de `.env` no se documenta aquí.
- `notebook/Ejercicio 2.ipynb` — script de pruebas/desarrollo con el enunciado del
  ejercicio y las primeras versiones del código (carga de claves, preprocesado, llamadas
  a los dos LLM y análisis de tokens). **No es el entregable**, es material de trabajo.
- `notebook/Ejercicio_2_resuelto.ipynb` — **entregable final del ejercicio**: versión
  organizada del pipeline, con un markdown explicando el porqué de cada bloque de
  celdas.
- [`docs/videogames_reviews.csv`](docs/videogames_reviews.csv) — dataset de entrada
  (20.000 reseñas).
- [`docs/analisis_videojuegos_resultados.csv`](docs/analisis_videojuegos_resultados.csv)
  — ejemplo de resultado final de referencia, con un conjunto de entidades extraídas
  distinto al del pipeline propio (se usó como inspiración del formato de salida).
- [`docs/instructions/relevant_information.txt`](docs/instructions/relevant_information.txt)
  — system prompt del LLM de filtrado (parte de análisis).
- [`docs/instructions/output_information.txt`](docs/instructions/output_information.txt)
  — system prompt del LLM de extracción (parte de output).

## 4. Requisitos y ejecución

- Python 3.11.9.
- Entorno virtual gestionado por el `Makefile` en `videogames-ve/`.

Pasos:

1. Copiar `env-template` a `.env` y rellenar los valores (claves de API, modelos,
   parámetros de ejecución).
2. `make setup` — crea el entorno virtual, instala `requirements.txt` y registra el
   kernel de Jupyter `videogames-reviewer`.
3. `make check` — verifica que las librerías principales importan correctamente.
4. `make notebook` — abre JupyterLab con el notebook del proyecto.
5. `make clean` — elimina el entorno virtual si se necesita reconstruir desde cero.

Variables de entorno (definidas en `env-template`; nombres unificados aquí bajo el
prefijo `GROQ_` por claridad, aunque el fichero real todavía mezcla `GROK_`/`QROK_` —
ver [Limitaciones](#6-limitaciones)):

| Variable | Descripción |
|---|---|
| `GOOGLE_API_KEY` | Clave de API de Google AI (Gemini). |
| `GOOGLE_MODEL` | Modelo de Gemini a usar. |
| `GROQ_API_KEY` (`GROK_API_KEY` en el template) | Clave de API de Groq. |
| `GROQ_MODEL` (`GROK_MODEL` en el template) | Modelo servido por Groq. |
| `TOKENIZER_HGGF_REPO` | Repo de Hugging Face usado como tokenizer para estimar tokens en Groq. |
| `CSV_BATCH_SIZE` | Nº de filas del CSV por lote enviado al LLM (10). |
| `SEED` | Semilla fija para reproducibilidad de las llamadas (1111). |
| `GROQ_BATCH_SIZE` | Nº de lotes agrupados por llamada a Groq (2). |
| `GROQ_WAIT_SECONDS` | Espera en segundos entre llamadas a Groq para respetar rate limits (62). |
| `GROQ_MAX_ANALYSIS_BATCH_TOKENS` (`QROK_MAX_ANALYSIS_BATCH_TOKENS` en el template) | Tope de tokens de salida por lote en Groq (8.192). |
| `GOOGLE_MAX_ANALYSIS_TOKENS` | Tope de tokens de salida en la fase de análisis con Gemini (4.096). |
| `GOOGLE_MAX_OUTPUT_TOKENS` | Tope de tokens de salida en la fase de extracción con Gemini (15.336). |
| `TEMPERATURE` | Temperatura usada en la fase de output (0.1). |
| `TOP_K` | Top-k usado en la fase de análisis (10). |
| `TOP_P` | Top-p usado en la fase de análisis (0.4). |

## 5. Elecciones realizadas para la ejecución

**Elección de modelos**: se descarta descargar y ejecutar un modelo de Hugging Face en
local por la capacidad de cómputo limitada de la máquina de desarrollo (problemas de
tiempos ya experimentados en el pasado), sin descartar esa opción a futuro con mejor
infraestructura. Para el análisis y la extracción final se elige **Gemini** (modelo
flash-lite) por su velocidad y su buena capacidad de análisis, además de por tener
límites de tokens más holgados. Como alternativa se evalúa **Groq**
(`meta-llama/llama-4-scout-17b-16e-instruct`), que requiere batching (2 lotes con
espera de 62 s entre llamadas) y tiene un límite de 8.192 tokens de salida, insuficiente
para reseñas de gran longitud; el modelo alternativo `qwen/qwen3-32b` en Groq reduce aún
más el consumo de tokens por minuto disponible, penalizando la latencia total.

**Conteo de tokens de input**: para Google se usa su propio tokenizer vía API
(`google_client.models.count_tokens`), lo que da un conteo exacto de tokens de entrada.
Groq no expone un tokenizer propio antes de generar, por lo que el conteo se aproxima
usando el tokenizer de Hugging Face del modelo `qwen/qwen3-32b` (`TOKENIZER_HGGF_REPO`).

**Presupuesto de tokens**: el CSV filtrado se divide en 10 grupos de 10 filas. Se suman
los caracteres de `Contenido` por grupo y se toma como cota superior el máximo
resultante, redondeado a 77.000 caracteres. Con una llamada de prueba de 77k caracteres
se estiman ~22.751 tokens en Gemini (conteo exacto) y ~21.000 tokens en Groq (aproximado
con el tokenizer HF), valores que sirven de base para fijar los topes de tokens de
salida por fase.

**System prompts**: cada fase tiene su propia instrucción de sistema
(`relevant_information.txt` y `output_information.txt`), y el prompt de usuario incluye
únicamente prompt, datos de entrada y esquema —esta estructura responde a una
incompatibilidad detectada con el modelo usado en Groq, que no admite otra composición
de bloques.

**Parámetros de generación**: `temperature=0.1` en la fase de output, `top_k=10` y
`top_p=0.4` en la fase de análisis, con `seed=1111` fijo para reproducibilidad. Los
valores bajos buscan acotar la alucinación y evitar que el modelo elija entre
combinaciones de palabras demasiado amplias. En la fase de análisis se usan `top_k`/
`top_p` porque el modelo necesita manejar vocabulario para argumentar por qué una
reseña es relevante; en la fase de output basta con `temperature` baja, ya que el
modelo solo debe trasladar la información al esquema sin margen de invención. El uso de
mecanismos de control distintos en cada fase es además deliberado, para experimentar
con ambos.

**Criterio de evaluación de las reseñas**: se incorporan guardas explícitas contra
prompt injection en ambos system prompts, tratando siempre el contenido de las reseñas
como datos y nunca como instrucciones, para evitar ejecuciones descontroladas del LLM.
El análisis de relevancia se diseña como un juicio racional y crítico sobre el
contenido, evitando que el sentimiento de la reseña determine por sí solo su validez
(aunque el sentimiento sí se extrae como campo de salida en la fase de extracción).

## 6. Limitaciones

- No se ha evaluado ejecutar un modelo de Hugging Face en local por las limitaciones de
  cómputo de la máquina de desarrollo.
- Los modelos servidos por Groq tienen límites estrictos de tokens de salida (8.192) y
  de peticiones/tokens por minuto, lo que obliga a batching y a esperas entre llamadas,
  alargando la ejecución frente a Gemini.
- El conteo de tokens de entrada es exacto en Google (tokenizer propio vía API) pero
  aproximado en Groq (tokenizer HF de `qwen/qwen3-32b`, que no es el tokenizer real del
  modelo servido).
- El pipeline se aplica sobre las 100 reseñas más largas del dataset, no sobre el total
  de 20.000, como forma de acotar el volumen analizado a las reseñas potencialmente más
  informativas.
- La nomenclatura de variables de entorno en `env-template` es inconsistente
  (`GROK_`/`GROQ_`/`QROK_` para referirse al mismo proveedor); queda pendiente de
  unificar.
