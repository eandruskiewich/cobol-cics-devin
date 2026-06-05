# Ejemplos de Prueba Unitaria — Programa PGMDEVIN (Transacción TRDV)

## Prerrequisitos

| Recurso          | Definición requerida                                |
|------------------|-----------------------------------------------------|
| Transacción TRDV | `CEDA DEFINE TRANSACTION(TRDV) PROGRAM(PGMDEVIN)`  |
| Programa PGMDEVIN| `CEDA DEFINE PROGRAM(PGMDEVIN) LANGUAGE(COBOL)`    |
| Mapset MAPADEVI  | `CEDA DEFINE MAPSET(MAPADEVI)`                      |
| Archivo PTOSQ    | VSAM KSDS, clave = 10 bytes (PTOSQ-USUARIO)        |
| Archivo LOGD     | VSAM KSDS, clave = 26 bytes (USUARIO + TIMESTAMP)  |

---

## Datos de prueba — Archivo VSAM PTOSQ

| PTOSQ-USUARIO | PTOSQ-PUNTOS |
|---------------|-------------|
| `0000001   `  | `000005000` |
| `0000002   `  | `000000500` |
| `0000003   `  | `000000000` |

---

## Caso 1 — Canje exitoso (saldo suficiente)

**Entrada en mapa MAPADEVI:**

| Campo            | Valor              |
|------------------|--------------------|
| COD-TRANSACCION  | `XTnnIDAR0nnAR534` |
| USUARIO          | `0000001   `       |
| VUELO            | `AR534`            |
| PUNTOS           | `000001000`        |

**Tecla pulsada:** ENTER

**Resultado esperado:**
- Mensaje en pantalla: `Operacion exitosa.`
- PTOSQ: PTOSQ-PUNTOS de usuario `0000001` actualizado a `000004000`
- LOGD: nuevo registro con:
  - LOG-SALDO-ANTERIOR = `000005000`
  - LOG-PUNTOS-OPERACION = `000001000`
  - LOG-SALDO-ACTUALIZADO = `000004000`
  - LOG-RESULTADO = `Operacion exitosa   `

---

## Caso 2 — Saldo insuficiente

**Entrada en mapa MAPADEVI:**

| Campo            | Valor              |
|------------------|--------------------|
| COD-TRANSACCION  | `XTnnIDAR0nnAR777` |
| USUARIO          | `0000002   `       |
| VUELO            | `AR777`            |
| PUNTOS           | `000001000`        |

**Tecla pulsada:** ENTER

**Resultado esperado:**
- Mensaje en pantalla: `Saldo insuficiente.`
- PTOSQ: PTOSQ-PUNTOS de usuario `0000002` **no se modifica** (sigue `000000500`)
- LOGD: nuevo registro con:
  - LOG-SALDO-ANTERIOR = `000000500`
  - LOG-PUNTOS-OPERACION = `000001000`
  - LOG-SALDO-ACTUALIZADO = `000000500`
  - LOG-RESULTADO = `Saldo insuficiente  `

---

## Caso 3 — Usuario inexistente

**Entrada en mapa MAPADEVI:**

| Campo            | Valor              |
|------------------|--------------------|
| COD-TRANSACCION  | `XTnnIDAR0nnAR100` |
| USUARIO          | `9999999   `       |
| VUELO            | `AR100`            |
| PUNTOS           | `000000100`        |

**Tecla pulsada:** ENTER

**Resultado esperado:**
- Mensaje en pantalla: `Usuario inexistente.`
- PTOSQ: sin cambios
- LOGD: nuevo registro con:
  - LOG-RESULTADO = `Usuario inexistente `

---

## Caso 4 — Campos vacíos / inválidos

### 4a — USUARIO vacío

| Campo            | Valor              |
|------------------|--------------------|
| COD-TRANSACCION  | `XTnnIDAR0nnAR534` |
| USUARIO          | (vacío)            |
| VUELO            | `AR534`            |
| PUNTOS           | `000001000`        |

**Tecla pulsada:** ENTER

**Resultado esperado:**
- Mensaje en pantalla: `Complete el campo USUARIO.`
- PTOSQ y LOGD: sin cambios

### 4b — PUNTOS en cero

| Campo            | Valor              |
|------------------|--------------------|
| COD-TRANSACCION  | `XTnnIDAR0nnAR534` |
| USUARIO          | `0000001   `       |
| VUELO            | `AR534`            |
| PUNTOS           | `000000000`        |

**Tecla pulsada:** ENTER

**Resultado esperado:**
- Mensaje en pantalla: `Complete el campo PUNTOS.`
- PTOSQ y LOGD: sin cambios

---

## Caso 5 — Primera invocación (EIBCALEN = 0)

**Acción:** El operador ingresa `TRDV` en la línea de comandos CICS.

**Resultado esperado:**
- Se despliega el mapa MAPADEVI vacío con:
  - Título `COMPRA DE VUELOS` centrado
  - Transacción `TRDV` en esquina superior izquierda
  - Fecha y hora del sistema en esquina superior derecha
  - Campos de entrada vacíos
  - Línea de teclas de función: `PF12=SALIR  PF3=ATRAS  ENTER=PROCESA`

---

## Caso 6 — Tecla PF12 (SALIR)

**Acción:** Con el mapa desplegado, el operador pulsa PF12.

**Resultado esperado:**
- La transacción finaliza y CICS retorna al entorno (pantalla en blanco o menú).
- PTOSQ y LOGD: sin cambios.

---

## Caso 7 — Tecla PF3 (ATRAS)

**Acción:** Con el mapa desplegado, el operador pulsa PF3.

**Resultado esperado:**
- Comportamiento idéntico a PF12 (salida de la transacción).

---

## Caso 8 — Tecla no válida

**Acción:** Con el mapa desplegado, el operador pulsa PF1 (u otra tecla no mapeada).

**Resultado esperado:**
- Mensaje en pantalla: `Tecla no valida.`
- El mapa se redespliega con el cursor en el primer campo de entrada.
- PTOSQ y LOGD: sin cambios.

---

## Caso 9 — Canje exacto (saldo queda en cero)

**Entrada en mapa MAPADEVI:**

| Campo            | Valor              |
|------------------|--------------------|
| COD-TRANSACCION  | `XTnnIDAR0nnAR200` |
| USUARIO          | `0000002   `       |
| VUELO            | `AR200`            |
| PUNTOS           | `000000500`        |

**Tecla pulsada:** ENTER

**Resultado esperado:**
- Mensaje en pantalla: `Operacion exitosa.`
- PTOSQ: PTOSQ-PUNTOS de usuario `0000002` actualizado a `000000000`
- LOGD: registro con LOG-SALDO-ACTUALIZADO = `000000000`

---

## Verificación del archivo de log LOGD

Después de ejecutar los casos 1, 2, 3 y 9, el archivo LOGD debe contener
los registros correspondientes. Para verificar:

```
CECI READ FILE(LOGD) RIDFLD('0000001   DD/MM/YYYYHH:MM:SS') INTO(*)
```

Revisar que los campos LOG-SALDO-ANTERIOR, LOG-PUNTOS-OPERACION,
LOG-SALDO-ACTUALIZADO y LOG-RESULTADO coincidan con los valores esperados.
