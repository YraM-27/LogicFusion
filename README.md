# LogicFusion
# LogicFusion

Intérprete del lenguaje **LogicFusion**, un lenguaje funcional e imperativo con soporte para
estructuras de datos y para instancias SAT en forma normal conjuntiva (FNC).
Está implementado en Racket con la librería SLLGEN (`#lang eopl`).

Proyecto final de **Fundamentos de Lenguajes de Programación**, Universidad del Valle (2026-II).
Profesor: Robinson Duque.

## Cómo ejecutarlo

1. Instalar [Racket](https://racket-lang.org/) (incluye DrRacket).
2. Abrir `interpretador.rkt` en DrRacket y presionar **Run**.
3. En la ventana de interacciones, evaluar un programa:

```racket
(eval-programa (scan&parse "GLOBALS { int a = 10; } PROGRAM { proc main() { return a; } }"))
```
Retorna `10`. Para solo ver el árbol de sintaxis abstracta se usa `scan&parse` sin `eval-programa`.

Al final de `interpretador.rkt` hay ejemplos de `scan&parse` de cada construcción del lenguaje
(variables, procedimientos, estructuras de control, listas, vectores, diccionarios y SAT).

## Estructura del programa

Todo programa tiene dos bloques: `GLOBALS` (declaraciones globales) y `PROGRAM` (con `proc main`).

```
GLOBALS {
  int a = 10;
  proc square = lambda(int x) { return x * x; }
}
PROGRAM {
  proc main() { return square(a); }
}
```

## Características del lenguaje

**Tipos:** `int`, `float`, `string`, `bool` (`True`/`False`), `void`, `sat`, `list<T>`, `vector<T>`
y `dict<T, U>`. Los tipos primitivos aceptan `const`.

**Validación de tipos (parcial, en ejecución):** solo se valida al crear una variable o constante y
al modificarla con `->`. Las variables `void` no se validan. Modificar una `const` lanza error.

**Variables y asignación:** `int a = 5;` y `a -> 9;`. El alcance va del bloque `LOCALS` más cercano
hasta `GLOBALS`.

**Procedimientos:** `proc nombre = lambda(int x) { return x * x; }`. La recursión funciona por defecto.
Los argumentos se pasan por valor y sus tipos se validan.

**Operaciones:** aritméticas `+ - * /`, relacionales `== != > < >= <=` (retornan `bool`), asignación `->`,
y cadenas con `longitud(s)` y `a concatenar b`.

**Secuenciación:** `BLOCK { ... }` y `LOCALS { declaraciones } { cuerpo }`.
Retornan el valor de la última sentencia.

**Estructuras de control:** `if ... else`, `switch / case / default`, `while` y `for`.

**Impresión:** `print(a, b, ...)`.

**Listas (inmutables):** literal `(1, 2, 3)`, `empty`, `empty?`, `make-list`, `list?`, `head`, `tail`,
`append`, `ref-list`, `length`.

**Vectores (mutables):** literal `[1, 2, 3]`, `vector?`, `make-vector`, `ref-vector`, `set-vector`,
`append-vector`, `delete-val-vector`, `insert-val-vector`. Modifican directamente el vector recibido.

**Diccionarios (mutables):** literal `{"Juan": 25}`, `create-dict`, `dict?`, `ref-dict`, `set-dict`,
`keys`, `values`.

**SAT:** instancias `FNC n ((1 or -2) and (2))` como valores del lenguaje y la primitiva `solve`,
que busca exhaustivamente una asignación. Retorna `(satisfactible (v1 ... vn))` o `(insatisfactible ())`.

## Ejemplos

Factorial con `for` y `LOCALS`:
```
GLOBALS {
  proc factorial = lambda(int num) {
    return LOCALS { int result = 1; int i = 1; } {
      for (i -> 1; i <= num; i -> i + 1) { result -> result * i; }
      result;
    }
  }
}
PROGRAM { proc main() { return factorial(5); } }
```
Retorna `120`.

Vectores:
```
GLOBALS { vector<int> v = [10, 20, 30, 40]; }
PROGRAM {
  proc main() {
    delete-val-vector(v, 1);
    insert-val-vector(v, 1, -5);
    append-vector(v, 99);
    set-vector(v, 0, 7);
    print(v);
    return ref-vector(v, 0);
  }
}
```
Imprime `[7, -5, 30, 40, 99]` y retorna `7`.

SAT:
```
GLOBALS { sat x = FNC 2 ((1 or 2) and (-1) and (-2)); }
PROGRAM { proc main() { return solve(x); } }
```
Retorna `(insatisfactible ())`.

## Decisiones de diseño y adaptaciones al enunciado

- **Expresiones infijas con precedencia**, de menor a mayor: comparaciones, `+ - concatenar`, `* /`.
  Todos los operadores asocian a la izquierda y se pueden agrupar con paréntesis.
- **La resta se escribe con espacios** (`a - b`), porque `-5` pegado se interpreta como un número negativo.
- **Cada sentencia termina en `;`**, incluida la última de un bloque. Las estructuras de control
  (`if`, `while`, `for`, `switch`, `BLOCK`, `LOCALS`) no llevan `;` después de su `}`.
- **`else` es obligatorio** en el `if`. La condición puede ser un `bool` o un número (0 es falso).
- **`return` no interrumpe la ejecución**: el valor de un bloque es el de su última sentencia.
- **`while`, `for` y `print` retornan 0.**
- **Un vector o diccionario pasado a un procedimiento se comparte** (es mutable): si el procedimiento
  lo modifica, el cambio se ve afuera. Las listas son inmutables.
- **La asignación `->` requiere una variable a la izquierda.** `a + 1 -> 3` lanza error.
- **Recursión mediante referencias:** al declarar un `proc` se crea primero su variable y luego su
  cerradura captura el ambiente que ya la contiene. No hay recursión mutua entre procedimientos.
- **Una lista de un solo elemento** se crea con `make-list(5, empty)`, porque `(5)` es solo un paréntesis.
- **`/` entre enteros** usa la división de Racket (`7 / 2` da `7/2`).
- **`solve` recorre las asignaciones empezando por `False`**, por eso para la fórmula del enunciado
  retorna `(False True True False)`: es otra solución válida, y el enunciado indica que no es la única.
