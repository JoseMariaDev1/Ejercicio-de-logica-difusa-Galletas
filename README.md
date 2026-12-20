# Galletas de la abuela María — Control difuso en FuzzyCLIPS

Ejercicio de lógica difusa y sistemas expertos (Máster de FP en Inteligencia Artificial y Big Data).
El objetivo es modelar cómo la abuela María ajusta la temperatura del horno en función del color (índice cromático) de las galletas, resolver el caso de forma manual y comprobar los resultados en **FuzzyCLIPS**.

---

## 1. Enunciado y reglas

A partir de un **índice cromático** entre `0` (galleta cruda) y `10` (galleta chamuscada), se aplican tres reglas difusas:

- **a)** Si las galletas están *un poco crudas*, entonces la temperatura del horno debe ser *media*.
- **b)** Si las galletas están *medio hechas*, entonces la temperatura del horno debe ser *alta*.
- **c)** Si las galletas están *doraditas*, entonces la temperatura del horno debe ser *baja*.

Se pide:

1. Dibujar las funciones de pertenencia de entrada y salida.
2. Para un **índice cromático = 6**, resolver manualmente las fases de difusificación, inferencia y agregación, y desdifusificación.
3. Calcular la temperatura del horno con **Media de los máximos (MOM)** y **Centro de gravedad (COG)**.
4. Implementar en **FuzzyCLIPS** la base de conocimientos y la base de hechos.
5. Comprobar que los resultados de FuzzyCLIPS coinciden con los cálculos manuales.

---

## 2. Variables y funciones de pertenencia

En el enunciado se usa la notación `μ/x`, donde `μ` es el grado de pertenencia y `x` es el valor de la variable.

### Variable de entrada: Índice cromático (`0` a `10`)

| Conjunto difuso | Puntos (`μ/x`) | Puntos `(x, μ)` |
| :--- | :--- | :--- |
| `un poco crudas` | `(1/0, 1/4, 0.5/6, 0/7)` | `(0, 1), (4, 1), (6, 0.5), (7, 0)` |
| `medio hechas` | `(0/3, 1/5, 1/6, 0/8)` | `(3, 0), (5, 1), (6, 1), (8, 0)` |
| `doraditas` | `(0/5, 1/7, 1/10)` | `(5, 0), (7, 1), (10, 1)` |

![Funciones de pertenencia del índice cromático](graficas/entrada_indice_cromatico.png)

### Variable de salida: Temperatura del horno (`150 °C` a `250 °C`)

| Conjunto difuso | Puntos (`μ/x`) | Puntos `(x, μ)` |
| :--- | :--- | :--- |
| `baja` | `(0/150, 1/160, 1/180, 0/190)` | `(150, 0), (160, 1), (180, 1), (190, 0)` |
| `media` | `(0/170, 1/190, 1/210, 0/230)` | `(170, 0), (190, 1), (210, 1), (230, 0)` |
| `alta` | `(0/210, 1/220, 1/240, 0/250)` | `(210, 0), (220, 1), (240, 1), (250, 0)` |

![Funciones de pertenencia de la temperatura del horno](graficas/salida_temperatura_horno.png)

---

## 3. Resolución manual (índice cromático = 6)

### 3.1. Difusificación

Evaluamos el grado de pertenencia de `x = 6` en cada conjunto de entrada:

- **un poco crudas:** `μ(6) = 0,5` (dato directo del punto `0.5/6`).
- **medio hechas:** `μ(6) = 1,0` (dato directo del punto `1/6`).
- **doraditas:** `6` cae en el tramo lineal de `(5, 0)` a `(7, 1)`:

  $$\mu_{\text{doraditas}}(6) = \frac{6 - 5}{7 - 5} = 0{,}5$$

### 3.2. Inferencia (Mamdani — truncado / mínimo)

Recortamos cada conjunto de salida a la altura dada por la activación de su regla:

- **Regla a)** (`un poco crudas = 0,5` → `media` truncada a `0,5`):
  - Tramo de subida `(170, 0) → (190, 1)`: `170 + 0,5 · (190 - 170) = 180`
  - Tramo de bajada `(210, 1) → (230, 0)`: `230 - 0,5 · (230 - 210) = 220`
  - Resultado `media'`: `(170, 0), (180, 0.5), (220, 0.5), (230, 0)`

- **Regla b)** (`medio hechas = 1,0` → `alta` truncada a `1,0`):
  - No se recorta.
  - Resultado `alta'`: `(210, 0), (220, 1), (240, 1), (250, 0)`

- **Regla c)** (`doraditas = 0,5` → `baja` truncada a `0,5`):
  - Tramo de subida `(150, 0) → (160, 1)`: `150 + 0,5 · (160 - 150) = 155`
  - Tramo de bajada `(180, 1) → (190, 0)`: `190 - 0,5 · (190 - 180) = 185`
  - Resultado `baja'`: `(150, 0), (155, 0.5), (185, 0.5), (190, 0)`

### 3.3. Agregación (máximo)

Combinamos `baja'`, `media'` y `alta'` tomando el máximo punto a punto:

- De `150` a `155`: sube linealmente de `0` a `0,5` (por `baja'`).
- De `155` a `215`: se mantiene constante en `0,5` (`baja'` llega a `0,5` hasta `185` y `media'` ya está en `0,5` desde `180` hasta `220`).
- De `215` a `220`: la subida de `alta'` (`μ = (x - 210) / 10`) alcanza `0,5` en `x = 215` y supera a `media'`, subiendo de `0,5` a `1,0`.
- De `220` a `240`: se mantiene constante en `1,0` (por `alta'`).
- De `240` a `250`: baja linealmente de `1,0` a `0` (por `alta'`).

Por tanto, el conjunto difuso agregado queda definido por:

`(150, 0), (155, 0.5), (215, 0.5), (220, 1), (240, 1), (250, 0)`

![Inferencia, agregación y desdifusificación](graficas/inferencia_agregacion_desdifusificacion.png)

### 3.4. Desdifusificación

#### Media de los máximos (MOM)

La función agregada alcanza su valor máximo (`μ = 1,0`) en el intervalo `[220, 240]`:

$$\text{MOM} = \frac{220 + 240}{2} = 230{,}0\text{ °C}$$

#### Centro de gravedad (COG / centroide)

Dividimos el área bajo la curva agregada en triángulos y rectángulos:

| Figura | Tramo (°C) | Área (`Aᵢ`) | Centroide (`xᵢ`) | `Aᵢ · xᵢ` |
| :--- | :--- | ---: | ---: | ---: |
| Triángulo (`0 → 0,5`) | `[150, 155]` | `0,5 · 5 · 0,5 = 1,25` | `150 + 2/3 · 5 = 153,3333` | `191,6667` |
| Rectángulo (`h = 0,5`) | `[155, 215]` | `60 · 0,5 = 30,00` | `(155 + 215) / 2 = 185,0000` | `5550,0000` |
| Rectángulo (`h = 0,5`) | `[215, 220]` | `5 · 0,5 = 2,50` | `(215 + 220) / 2 = 217,5000` | `543,7500` |
| Triángulo (`0,5 → 1,0`) | `[215, 220]` | `0,5 · 5 · 0,5 = 1,25` | `215 + 2/3 · 5 = 218,3333` | `272,9167` |
| Rectángulo (`h = 1,0`) | `[220, 240]` | `20 · 1,0 = 20,00` | `(220 + 240) / 2 = 230,0000` | `4600,0000` |
| Triángulo (`1,0 → 0`) | `[240, 250]` | `0,5 · 10 · 1,0 = 5,00` | `240 + 1/3 · 10 = 243,3333` | `1216,6667` |
| **Total** | | **60,00** | | **12375,0000** |

Calculamos el cociente:

$$\text{COG} = \frac{\sum A_i \cdot x_i}{\sum A_i} = \frac{12375}{60} = 206{,}25\text{ °C}$$

---

## 4. Implementación en FuzzyCLIPS

El código fuente está en [`galletas.clp`](galletas.clp):

- Define las plantillas difusas `indice_cromatico` y `temperatura_horno` con los puntos en formato `(x μ)` (el orden que usa FuzzyCLIPS).
- Define el hecho inicial para un índice cromático de `6` como singleton `(indice_cromatico (6 0) (6 1) (6 0))`.
- Implementa las tres reglas (`regla_a`, `regla_b`, `regla_c`) usando la inferencia por defecto `max-min`.
- Añade la regla `obtener_temperatura` con `(declare (salience -1))` para mostrar el resultado agregado y calcular `maximum-defuzzify` (MOM) y `moment-defuzzify` (COG) después de que se disparen las tres reglas.

> **Nota sobre FuzzyCLIPS:** un valor de un solo punto como `(6 1.0)` en FuzzyCLIPS se interpreta como una función constante de altura `1.0` en todo el universo, no como un singleton. Para representar el valor exacto `6` hay que escribir `(6 0) (6 1) (6 0)`.

### Cómo ejecutarlo

En Ubuntu / WSL (con `fzclips` compilado desde [rorchard/FuzzyCLIPS](https://github.com/rorchard/FuzzyCLIPS)):

```bash
fzclips
```

Dentro de la consola de FuzzyCLIPS:

```clips
(load galletas.clp)
(watch facts)
(watch rules)
(reset)
(run)
(exit)
```

### Captura de ejecución

![Ejecución en FuzzyCLIPS](graficas/ejecucion_fuzzyclips.png)

---

## 5. Comparativa de resultados

| Elemento | Cálculo manual | FuzzyCLIPS V6.10d | ¿Coincide? |
| :--- | :--- | :--- | :---: |
| Conjunto agregado | `(150, 0), (155, 0.5), (215, 0.5), (220, 1), (240, 1), (250, 0)` | `((150.0 0.0) (155.0 0.5) (215.0 0.5) (220.0 1.0) (240.0 1.0) (250.0 0.0))` | Sí |
| Media de los máximos (MOM) | `230,0 °C` | `230.0 C` | Sí |
| Centro de gravedad (COG) | `206,25 °C` | `206.25 C` | Sí |

---

## 6. Contenido del repositorio

- `galletas.clp` — Base de conocimientos y base de hechos en FuzzyCLIPS.
- `graficas/entrada_indice_cromatico.png` — Gráfica de la variable de entrada.
- `graficas/salida_temperatura_horno.png` — Gráfica de la variable de salida.
- `graficas/inferencia_agregacion_desdifusificacion.png` — Gráfica del truncado, agregación, MOM y COG.
- `graficas/ejecucion_fuzzyclips.png` — Captura de la ejecución real en FuzzyCLIPS.
- `README.md` — Explicación del ejercicio, cálculos manuales y comparativa.
