#lang eopl

;;ESTUDIANTES:
;;Sergio Ernesto Patiño Rodriguez 2440051
;;Paula Mariana Murillo Huertas 2436488
;;Juan Diego Ledezma 2540088
;;María José Gonzalez Rosero 2439500

;;Definición BNF para las expresiones del lenguaje:
;;
;;<programa>    ::= "GLOBALS" "{" {<declaracion>}* "}" "PROGRAM" "{" "proc" "main" "(" ")" <secuencia> "}"
;;                  <un-programa (decls cuerpo)>
;;<declaracion> ::= "proc" <identificador> "=" "lambda" "(" {<tipo> <identificador>}*(",") ")" <secuencia>
;;                  <declaracion-proc (id tipos ids cuerpo)>
;;              ::= <tipo> <identificador> "=" <expresion> ";"
;;                  <declaracion-var (t id exp)>
;;              ::= "const" <tipo> <identificador> "=" <expresion> ";"
;;                  <declaracion-const (t id exp)>
;;<tipo>        ::= int
;;                  <tipo-int>
;;              ::= float
;;                  <tipo-float>
;;              ::= string
;;                  <tipo-string>
;;              ::= bool
;;                  <tipo-bool>
;;              ::= void
;;                  <tipo-void>
;;              ::= sat
;;                  <tipo-sat>
;;              ::= "list" "<" <tipo> ">"
;;                  <tipo-list (t)>
;;              ::= "vector" "<" <tipo> ">"
;;                  <tipo-vector (t)>
;;              ::= "dict" "<" <tipo> "," <tipo> ">"
;;                  <tipo-dict (tk tv)>
;;<expresion>   ::= <aritmetica> {<op-rel> <aritmetica>}* <resto-asig>
;;                  <rel-exp (a ops bs asig)>
;;<aritmetica>  ::= <termino> {<op-ad> <termino>}*
;;                  <ad-exp (t ops ts)>
;;<termino>     ::= <factor> {<op-mul> <factor>}*
;;                  <mul-exp (f ops fs)>
;;<factor>      ::= <numero>
;;                  <numero-lit (num)>
;;              ::= <cadena>
;;                  <cadena-lit (txt)>
;;              ::= True
;;                  <true-exp ()>
;;              ::= False
;;                  <false-exp ()>
;;              ::= "(" {<expresion>}*(",") ")"
;;                  <parentesis-exp (exps)>      ;; una expresión: paréntesis; varias: lista literal
;;              ::= <primitiva-unaria> "(" <expresion> ")"
;;                  <primapp-un-exp (prim exp)>
;;              ::= "print" "(" {<expresion>}*(",") ")"
;;                  <print-exp (exps)>
;;              ::= <identificador> <resto-id>
;;                  <id-exp (id resto)>
;;              ::= "empty"
;;                  <lista-vacia-exp ()>
;;              ::= <primitiva-lista> "(" {<expresion>}*(",") ")"
;;                  <primapp-lista-exp (prim exps)>
;;              ::= "[" {<expresion>}*(",") "]"
;;                  <vec-exp (exps)>
;;              ::= "make-vector" "(" <expresion> ")"
;;                  <make-vector-exp (exp)>
;;              ::= "ref-vector" "(" <expresion> "," <expresion> ")"
;;                  <ref-vec-exp (exp1 exp2)>
;;              ::= "set-vector" "(" <expresion> "," <expresion> "," <expresion> ")"
;;                  <set-vec-exp (exp1 exp2 exp3)>
;;              ::= "append-vector" "(" <expresion> "," <expresion> ")"
;;                  <append-vec-exp (exp1 exp2)>
;;              ::= "delete-val-vector" "(" <expresion> "," <expresion> ")"
;;                  <delete-val-exp (exp1 exp2)>
;;              ::= "insert-val-vector" "(" <expresion> "," <expresion> "," <expresion> ")"
;;                  <insert-val-exp (exp1 exp2 exp3)>
;;              ::= "{" {<expresion> ":" <expresion>}*(",") "}"
;;                  <dict-exp (claves valores)>
;;              ::= <primitiva-diccionario> "(" {<expresion>}*(",") ")"
;;                  <primapp-dict-exp (prim exps)>
;;              ::= "FNC" <numero> "(" <clausula-sat> {"and" <clausula-sat>}* ")"
;;                  <sat-exp (nvars primera resto)>
;;              ::= "solve" "(" <expresion> ")"
;;                  <solve-exp (exp)>
;;<clausula-sat> ::= "(" <numero> {"or" <numero>}* ")"
;;                  <una-clausula-sat (primero resto)>
;;<resto-asig>  ::= "->" <expresion>
;;                  <con-asignacion (exp)>
;;              ::= (vacío)
;;                  <sin-asignacion ()>
;;<resto-id>    ::= {"(" {<expresion>}*(",") ")"}*
;;                  <resto-llamadas (argss)>
;;<op-rel>      ::= > | < | >= | <= | != | ==
;;                  <primitiva-mayor> | <primitiva-menor> | <primitiva-mayor-igual>
;;                  <primitiva-menor-igual> | <primitiva-diferente> | <primitiva-comparador-igual>
;;<op-ad>       ::= + | - | concatenar
;;                  <primitiva-suma> | <primitiva-resta> | <primitiva-concat>
;;<op-mul>      ::= * | / | %
;;                  <primitiva-multi> | <primitiva-div> | <primitiva-mod>
;;<primitiva-unaria> ::= longitud | add1 | sub1 | neg | vector?
;;                  <primitiva-longitud> | <primitiva-add1> | <primitiva-sub1>
;;                  <primitiva-negacion-booleana> | <primitiva-vec?>
;;<primitiva-lista> ::= empty? | make-list | list? | head | tail | append | ref-list | length
;;                  <primitiva-empty?> | <primitiva-make-list> | <primitiva-list?> | <primitiva-head>
;;                  <primitiva-tail> | <primitiva-append> | <primitiva-ref-list> | <primitiva-length>
;;<primitiva-diccionario> ::= create-dict | dict? | ref-dict | set-dict | keys | values
;;                  <primitiva-create-dict> | <primitiva-dict?> | <primitiva-ref-dict>
;;                  <primitiva-set-dict> | <primitiva-keys> | <primitiva-values>
;;<secuencia>   ::= "{" <sentencia> {<sentencia>}* "}"
;;                  <una-secuencia (s ss)>
;;<sentencia>   ::= <expresion> ";"
;;                  <sentencia-exp (exp)>
;;              ::= <estructura>
;;                  <sentencia-estructura (est)>
;;              ::= "return" <retorno>
;;                  <sentencia-return (r)>
;;<retorno>     ::= <expresion> ";"
;;                  <retorno-exp (exp)>
;;              ::= <estructura>
;;                  <retorno-estructura (est)>
;;<estructura>  ::= "BLOCK" <secuencia>
;;                  <block-est (sec)>
;;              ::= "LOCALS" "{" <declaracion> {<declaracion>}* "}" <secuencia>
;;                  <locals-est (d ds sec)>
;;              ::= "if" <expresion> <secuencia> "else" <secuencia>
;;                  <if-est (test sec-v sec-f)>
;;              ::= "switch" <expresion> "{" {"case" <expresion> ":" <secuencia>}* "default" ":" <secuencia> "}"
;;                  <switch-est (exp vals secs default)>
;;              ::= "while" <expresion> <secuencia>
;;                  <while-est (test sec)>
;;              ::= "for" "(" <expresion> ";" <expresion> ";" <expresion> ")" <secuencia>
;;                  <for-est (init test update sec)>


;;Especificacion Lexica

(define especificacion-lexica
  '((espacio-blanco
     (whitespace) skip)
    (comentario
     ("#" (arbno (not #\newline))) skip)
    (identificador
     (letter (arbno (or letter digit "_" "?"))) symbol)
    (numero
     (digit (arbno digit)) number)
    (numero
     ("-" digit (arbno digit)) number)
    (numero
     (digit (arbno digit) "." digit (arbno digit)) number)
    (numero
     ("-" digit (arbno digit) "." digit (arbno digit)) number)
    (cadena
     ("\"" (arbno (not #\")) "\"") string)))

;;Especificación Sintáctica (gramática)

(define gramatica
  '((programa ("GLOBALS" "{" (arbno declaracion) "}" "PROGRAM" "{" "proc" "main" "(" ")" secuencia "}") un-programa)
    (declaracion ("proc" identificador "=" "lambda" "(" (separated-list tipo identificador ",") ")" secuencia) declaracion-proc)
    (declaracion (tipo identificador "=" expresion ";") declaracion-var)
    (declaracion ("const" tipo identificador "=" expresion ";") declaracion-const)
    
    (tipo ("int") tipo-int)
    (tipo ("float") tipo-float)
    (tipo ("string") tipo-string)
    (tipo ("bool") tipo-bool)
    (tipo ("void") tipo-void)
    (tipo ("sat") tipo-sat)
    (tipo ("list" "<" tipo ">") tipo-list)
    (tipo ("vector" "<" tipo ">") tipo-vector)
    (tipo ("dict" "<" tipo "," tipo ">") tipo-dict)
    
    (expresion (aritmetica (arbno op-rel aritmetica) resto-asig) rel-exp)
    (aritmetica (termino (arbno op-ad termino)) ad-exp)
    (termino (factor (arbno op-mul factor)) mul-exp)

    (factor (numero) numero-lit)
    (factor (cadena) cadena-lit)
    (factor ("True") true-exp)
    (factor ("False") false-exp)
    (factor ("(" (separated-list expresion ",") ")") parentesis-exp)
    (factor (primitiva-unaria "(" expresion ")") primapp-un-exp)
    (factor ("print" "(" (separated-list expresion ",") ")") print-exp)
    (factor ("and" "(" expresion "," expresion ")") and-exp)
    (factor ("or" "(" expresion "," expresion ")") or-exp)
    (factor (identificador resto-id) id-exp)
    

    (op-rel (">") primitiva-mayor)
    (op-rel ("<") primitiva-menor)
    (op-rel (">=") primitiva-mayor-igual)
    (op-rel ("<=") primitiva-menor-igual)
    (op-rel ("!=") primitiva-diferente)
    (op-rel ("<>") primitiva-distinto)
    (op-rel ("==") primitiva-comparador-igual)
    (op-ad ("+") primitiva-suma)
    (op-ad ("-") primitiva-resta)
    (op-ad ("concatenar") primitiva-concat)
    (op-mul ("*") primitiva-multi)
    (op-mul ("/") primitiva-div)
    (op-mul ("%") primitiva-mod)
    
    (resto-id ((arbno "(" (separated-list expresion ",") ")")) resto-llamadas)
    (resto-asig ("->" expresion) con-asignacion)
    (resto-asig () sin-asignacion)
    
    (primitiva-unaria ("longitud") primitiva-longitud)
    (primitiva-unaria ("add1") primitiva-add1)
    (primitiva-unaria ("sub1") primitiva-sub1)
    (primitiva-unaria ("neg") primitiva-negacion-booleana)
    (primitiva-unaria ("not") primitiva-not)

    (secuencia ("{" sentencia (arbno sentencia) "}") una-secuencia)
    (sentencia (expresion ";") sentencia-exp)
    (sentencia (estructura) sentencia-estructura)
    (sentencia ("return" retorno) sentencia-return)
    (retorno (expresion ";") retorno-exp)
    (retorno (estructura) retorno-estructura)

    (estructura ("BLOCK" secuencia) block-est)
    (estructura ("LOCALS" "{" declaracion (arbno declaracion) "}" secuencia) locals-est)
    (estructura ("if" expresion secuencia "else" secuencia) if-est)
    (estructura ("switch" expresion "{" (arbno "case" expresion ":" secuencia) "default" ":" secuencia "}") switch-est)
    (estructura ("while" expresion secuencia) while-est)
    (estructura ("for" "(" expresion ";" expresion ";" expresion ")" secuencia) for-est)
    
    ;; --- listas ---
    (factor ("empty") lista-vacia-exp)
    (factor (primitiva-lista "(" (separated-list expresion ",") ")") primapp-lista-exp)
    (primitiva-lista ("empty?") primitiva-empty?)
    (primitiva-lista ("make-list") primitiva-make-list)
    (primitiva-lista ("list?") primitiva-list?)
    (primitiva-lista ("head") primitiva-head)
    (primitiva-lista ("tail") primitiva-tail)
    (primitiva-lista ("append") primitiva-append)
    (primitiva-lista ("ref-list") primitiva-ref-list)
    (primitiva-lista ("length") primitiva-length)
    
    
    
    
    ;; --- vectores: producciones aquí ---

    (factor ("["(separated-list expresion ",") "]" ) vec-exp)
    (factor ("make-vector" "(" expresion ")" ) make-vector-exp)
    (factor ("ref-vector" "(" expresion "," expresion ")") ref-vec-exp)
    (factor("set-vector" "(" expresion "," expresion "," expresion ")") set-vec-exp)
    (factor("append-vector" "(" expresion "," expresion ")") append-vec-exp)
    (factor("delete-val-vector" "(" expresion "," expresion ")") delete-val-exp)
    (factor("insert-val-vector" "(" expresion "," expresion "," expresion ")") insert-val-exp)



    (primitiva-unaria ("vector?") primitiva-vec?)
    


    
    ;; --- diccionarios ---
    (factor ("{" (separated-list expresion ":" expresion ",") "}") dict-exp)
    (factor (primitiva-diccionario "(" (separated-list expresion ",") ")") primapp-dict-exp)
    (primitiva-diccionario ("create-dict") primitiva-create-dict)
    (primitiva-diccionario ("dict?") primitiva-dict?)
    (primitiva-diccionario ("ref-dict") primitiva-ref-dict)
    (primitiva-diccionario ("set-dict") primitiva-set-dict)
    (primitiva-diccionario ("keys") primitiva-keys)
    (primitiva-diccionario ("values") primitiva-values)
    
    
  
    ;; --- SAT ---
    (factor ("FNC" numero "(" clausula-sat (arbno "and" clausula-sat) ")") sat-exp)
    (factor ("solve" "(" expresion ")") solve-exp)
    (clausula-sat ("(" numero (arbno "or" numero) ")") una-clausula-sat)
    
    ))

;;Tipos de datos para la sintaxis abstracta de la gramática

(sllgen:make-define-datatypes especificacion-lexica gramatica)

;;show-the-datatypes
;;No recibe argumentos y muestra la lista de datatypes que sllgen
;;genera a partir de la léxica y la gramática.
;;Sirve para verificar los nombres de los constructores del árbol de sintaxis abstracta

(define show-the-datatypes
  (lambda () (sllgen:list-define-datatypes especificacion-lexica gramatica)))

;;Parser y scanner

;;scan&parse
;;Recibe un string con un programa y devuelve su árbol de sintaxis abstracta.
;;Hace el análisis léxico y sintáctico en un solo paso con la léxica y la gramática.
;;Se usa para probar el parser, por ejemplo: (scan&parse "GLOBALS { int a = 10; } PROGRAM { proc main() { return a; } }")

(define scan&parse
  (sllgen:make-string-parser especificacion-lexica gramatica))

;;just-scan
;;Recibe un string con un programa y devuelve la lista de tokens que reconoce
;;la especificación léxica, sin construir el árbol.
;;Sirve para revisar si la léxica reconoce bien números, cadenas e identificadores

(define just-scan
  (sllgen:make-string-scanner especificacion-lexica gramatica))

;;Interpretador
;;Inicia el ciclo de lectura-evaluación-impresión (REPL) con el prompt "-->".
;;Lee cada programa escrito, lo convierte en árbol con el parser y lo evalúa
;;con eval-programa. Es la función que se ejecuta para usar el lenguaje.

(define interpretador
  (sllgen:make-rep-loop  "--> "
   (lambda (pgm) (valor-a-dato (eval-programa  pgm)))
    (sllgen:make-stream-parser 
      especificacion-lexica
      gramatica)))

;;eval-programa
;;Evalúa GLOBALS para construir el ambiente global y luego ejecuta main.

(define eval-programa
  (lambda (pgm)
    (cases programa pgm
      (un-programa (decls cuerpo-main)
                   (let ((amb-global (evaluar-declaraciones decls (ambiente-vacio))))
                     (evaluar-secuencia cuerpo-main amb-global))))))

;;evaluar-declaracion
;;Evalúa una declaración y devuelve el ambiente extendido con ella.
;;Para proc: primero se crea la variable, luego la cerradura captura el ambiente que
;;ya contiene esa variable, y por último se guarda la cerradura en la referencia.
;;Así el procedimiento se encuentra a sí mismo y la recursión funciona por defecto.

(define evaluar-declaracion
  (lambda (decl env)
    (cases declaracion decl
      (declaracion-var (t id exp)
        (extender-ambiente-var (list id)
                               (list (validar-tipo t id (evaluar-expresion exp env)))
                               (list t) (list #f) env))
      (declaracion-const (t id exp)
        (extender-ambiente-var (list id)
                               (list (validar-tipo t id (evaluar-expresion exp env)))
                               (list t) (list #t) env))
      (declaracion-proc (id tipos ids cuerpo)
        (let* ((nuevo-env (extender-ambiente-var (list id) (list 0)
                                                 (list (tipo-void)) (list #f) env))
               (ref (car (buscar-info id nuevo-env))))
          (setref! ref (cerradura tipos ids cuerpo nuevo-env))
          nuevo-env)))))

;;evaluar-declaraciones
;;Evalúa una lista de declaraciones en orden, cada una con el ambiente de la anterior.

(define evaluar-declaraciones
  (lambda (decls env)
    (if (null? decls)
        env
        (evaluar-declaraciones (cdr decls)
                               (evaluar-declaracion (car decls) env)))))

;*******************************************************************************************
;Ambientes

;definición del tipo de dato ambiente
;;Tiene dos variantes: vacio (ambiente sin variables) y extendido, que guarda los
;;símbolos, sus referencias (vectores de un elemento con el valor mutable), sus tipos,
;;si cada variable es constante y el ambiente padre. La recursión no necesita una
;;variante aparte: al declarar un proc, su cerradura captura el ambiente que ya
;;contiene la variable del propio procedimiento, así se puede llamar a sí mismo.

(define-datatype ambiente ambiente?
  (vacio)
  (extendido (syms (list-of symbol?))
                       (vals (list-of scheme-value?))
                       (tipos (list-of tipo?))
                       (consts (list-of boolean?))
                       (amb ambiente?)))
  

(define scheme-value? (lambda (v) #t))

;ambiente-vacio:      -> ambiente
;función que crea un ambiente vacío

(define ambiente-vacio  
  (lambda ()
    (vacio)))       ;llamado al constructor de ambiente vacío 

;extender-ambiente-var: <list-of symbols> <list-of valores> <list-of tipos> <list-of boolean> ambiente -> ambiente
;;Crea un ambiente extendido; cada valor se guarda en una referencia nueva (crear-ref).

;extender-ambiente: <list-of symbols> <list-of valores> ambiente -> ambiente
;;Versión corta: las variables quedan de tipo void y no constantes.

(define extender-ambiente-var
  (lambda (syms vals tipos consts amb)
    (extendido syms (map crear-ref vals) tipos consts amb)))

(define extender-ambiente
  (lambda (syms vals amb)
    (extender-ambiente-var syms vals
                           (map (lambda (s) (tipo-void)) syms)
                           (map (lambda (s) #f) syms)
                           amb)))

;Funciones Auxiliares

; funciones auxiliares para encontrar la posición de un símbolo
; en la lista de símbolos de un ambiente

(define buscar-posicion
  (lambda (sym los)
    (indice-lista (lambda (sym1) (eqv? sym1 sym)) los)))

(define indice-lista
  (lambda (pred ls)
    (cond
      ((null? ls) #f)
      ((pred (car ls)) 0)
      (else (let ((indice-lista-r (indice-lista pred (cdr ls))))
              (if (number? indice-lista-r)
                (+ indice-lista-r 1)
                #f))))))

;;crear-ref / deref / setref!
;;Una referencia es un vector de un solo elemento que guarda el valor mutable.

(define crear-ref (lambda (v) (vector v)))
(define deref (lambda (r) (vector-ref r 0)))
(define setref! (lambda (r v) (vector-set! r 0 v)))


;******************************************************************************************

;;buscar-info: devuelve (list referencia tipo const?) de la variable

(define buscar-info
  (lambda (sym env)
    (cases ambiente env
      (vacio () (eopl:error 'buscar-variable "La variable ~s no existe" sym))
      (extendido (syms vals tipos consts amb)
                 (let ((pos (buscar-posicion sym syms)))
                   (if (number? pos)
                       (list (list-ref vals pos) (list-ref tipos pos) (list-ref consts pos))
                       (buscar-info sym amb)))))))


;;buscar-variable
;;Recibe un símbolo y un ambiente y devuelve el valor actual de la variable.
;;Si no existe, buscar-info lanza un error.

(define buscar-variable
  (lambda (sym env)
    (deref (car (buscar-info sym env)))))

;;valor-coincide-tipo?
;;Verifica si el valor v corresponde al tipo t (void no se valida). float acepta enteros.

(define valor-coincide-tipo?
  (lambda (t v)
    (cases tipo t
      (tipo-int () (and (number? v) (integer? v) (exact? v)))
      (tipo-float () (number? v))
      (tipo-string () (string? v))
      (tipo-bool () (boolean? v))
      (tipo-void () #t)
      (tipo-sat () (instancia-sat? v))
      (tipo-list (t1) (and (list? v) (todos-coinciden? t1 v)))
      (tipo-vector (t1) (and (vector-lf? v) (todos-coinciden? t1 (contenido-vector v))))
      (tipo-dict (tk tv) (and (dict-lf? v) (pares-coinciden? tk tv (pares-dict v)))))))

;;todos-coinciden?: cada elemento coincide con t (las posiciones sin inicializar se aceptan).

(define todos-coinciden?
  (lambda (t lst)
    (cond ((null? lst) #t)
          ((or (eq? (car lst) 'sin-valor) (valor-coincide-tipo? t (car lst)))
           (todos-coinciden? t (cdr lst)))
          (else #f))))

;;pares-coinciden?: cada clave y cada valor coinciden con los tipos del diccionario.

(define pares-coinciden?
  (lambda (tk tv pares)
    (cond ((null? pares) #t)
          ((and (valor-coincide-tipo? tk (car (car pares)))
                (valor-coincide-tipo? tv (cdr (car pares))))
           (pares-coinciden? tk tv (cdr pares)))
          (else #f))))

(define void-tipo?
  (lambda (t) (cases tipo t (tipo-void () #t) (else #f))))

;;valor-por-defecto: valor inicial de cada posición de make-vector según el tipo de elementos.

(define valor-por-defecto
  (lambda (t)
    (cases tipo t
      (tipo-int () 0)
      (tipo-float () 0.0)
      (tipo-string () "")
      (tipo-bool () #f)
      (tipo-void () 0)
      (tipo-list (t1) '())
      (else 'sin-valor))))

;;preparar-valor
;;Si el valor es un vector o diccionario que aún no tiene tipo, le asigna el declarado
;;(y en el vector rellena las posiciones de make-vector con el valor por defecto).

(define preparar-valor
  (lambda (t v)
    (cases tipo t
      (tipo-vector (t1)
                   (if (vector-lf? v)
                       (cases vector-lf v
                         (un-vector (tref eref)
                                    (begin
                                      (if (void-tipo? (deref tref))
                                          (begin
                                            (setref! tref t)
                                            (setref! eref (map (lambda (x) (if (eq? x 'sin-valor) (valor-por-defecto t1) x))
                                                               (deref eref))))
                                          #f)
                                      v)))
                       v))
      (tipo-dict (tk tv)
                 (if (dict-lf? v)
                     (cases dict-lf v
                       (un-dict (tref pref)
                                (begin
                                  (if (void-tipo? (deref tref)) (setref! tref t) #f)
                                  v)))
                     v))
      (else v))))

;;validar-tipo: devuelve v (ya preparado) si coincide con el tipo, o lanza error

(define validar-tipo
  (lambda (t id v)
    (let ((v2 (preparar-valor t v)))
      (if (valor-coincide-tipo? t v2)
          v2
          (eopl:error 'tipo "El valor ~a no coincide con el tipo declarado de ~s" (formatear-elemento v) id)))))

;;asignar-variable
;;Cambia el valor de una variable existente validando el tipo y bloqueando constantes.
;;La usa la asignación x -> exp (resto-asignacion).

(define asignar-variable
  (lambda (sym nuevo env)
    (let* ((info (buscar-info sym env))
           (ref (car info))
           (t (cadr info))
           (const? (caddr info)))
      (if const?
          (eopl:error 'asignacion "No se puede modificar la constante ~s" sym)
          (setref! ref (validar-tipo t sym nuevo))))))

;*******************************************************************************************

;;procVal
;;Tipo de dato que representa un procedimiento del lenguaje (cerradura).
;;Tiene cuatro campos: la lista de tipos de los parámetros, la lista de
;;identificadores (parámetros), el cuerpo (una secuencia de sentencias) y el ambiente donde
;;fue declarado. Se crea al evaluar una declaración proc y se usa en
;;aplicar-procedimiento para evaluar el cuerpo con los argumentos.

(define-datatype procVal procVal?
  (cerradura (tipos (list-of tipo?))
             (lista-ID (list-of symbol?))
             (cuerpo secuencia?)
             (amb ambiente?)))


;;*******************************************************************************************
;;Valores de las estructuras de datos y SAT

;;vector-lf: vector mutable. Guarda su tipo (en una referencia; void mientras no se declare)
;;y su contenido (en una referencia a una lista, para poder cambiar el tamaño).

(define-datatype vector-lf vector-lf?
  (un-vector (tipo-ref vector?) (elems-ref vector?)))

;;dict-lf: diccionario mutable. Guarda su tipo y una lista de pares (clave . valor).
(define-datatype dict-lf dict-lf?

  (un-dict (tipo-ref vector?) (pares-ref vector?)))

;;instancia-sat: número de variables y lista de cláusulas (cada una, una lista de enteros no nulos).

(define-datatype instancia-sat instancia-sat?
  (una-instancia (nvars integer?) (clausulas (list-of (list-of integer?)))))

(define contenido-vector (lambda (v) (cases vector-lf v (un-vector (t e) (deref e)))))
(define cambiar-contenido-vector! (lambda (v nuevo) (cases vector-lf v (un-vector (t e) (setref! e nuevo)))))
(define tipo-del-vector (lambda (v) (cases vector-lf v (un-vector (t e) (deref t)))))
(define pares-dict (lambda (d) (cases dict-lf d (un-dict (t p) (deref p)))))
(define cambiar-pares-dict! (lambda (d nuevo) (cases dict-lf d (un-dict (t p) (setref! p nuevo)))))
(define tipo-del-dict (lambda (d) (cases dict-lf d (un-dict (t p) (deref t)))))

;;exigir-n: verifica la cantidad de argumentos de una primitiva.

(define exigir-n
  (lambda (nombre args n)
    (if (= (length args) n)
        #t
        (eopl:error nombre "Se esperaban ~s argumentos y se recibieron ~s" n (length args)))))

;;argumento: verifica la cantidad de argumentos y devuelve el k-ésimo.

(define argumento
  (lambda (nombre args n k)
    (begin (exigir-n nombre args n)
           (list-ref args k))))

(define exigir-lista
  (lambda (nombre v)
    (if (list? v) v (eopl:error nombre "Se esperaba una lista y se recibio ~a" (formatear-elemento v)))))
(define exigir-vector
  (lambda (nombre v)
    (if (vector-lf? v) v (eopl:error nombre "Se esperaba un vector y se recibio ~a" (formatear-elemento v)))))
(define exigir-dict
  (lambda (nombre v)
    (if (dict-lf? v) v (eopl:error nombre "Se esperaba un diccionario y se recibio ~a" (formatear-elemento v)))))
(define exigir-entero
  (lambda (nombre v)
    (if (and (number? v) (integer? v) (exact? v))
        v
        (eopl:error nombre "Se esperaba un entero y se recibio ~s" v))))

;;exigir-posicion: verifica que 0 <= pos < limite y devuelve pos.

(define exigir-posicion
  (lambda (nombre pos limite)
    (if (and (exigir-entero nombre pos) (>= pos 0) (< pos limite))
        pos
        (eopl:error nombre "Posicion ~s fuera de rango" pos))))

                                               
;;evaluar-expresion
;;Evalúa una expresión: una comparación, o una asignación x -> exp cuando hay "->".
;;En la asignación, el lado izquierdo debe ser solo un identificador.

(define evaluar-expresion
  (lambda (exp env)
    (cases expresion exp
      (rel-exp (a ops bs asig)
               (cases resto-asig asig
                 (sin-asignacion ()
                                 (evaluar-nivel-rel (evaluar-aritmetica a env) ops bs env))
                 (con-asignacion (rhs)
                                 (if (null? ops)
                                     (let* ((id (identificador-de a))
                                            (v (evaluar-expresion rhs env)))
                                       (asignar-variable id v env)
                                       v)
                                     (error-lado-izquierdo))))))))

;;identificador-de
;;Si la expresión aritmética es solo un identificador (sin operadores ni llamadas),
;;retorna ese identificador; en otro caso lanza un error.

(define identificador-de
  (lambda (a)
    (cases aritmetica a
      (ad-exp (t ops ts)
              (if (null? ops)
                  (cases termino t
                    (mul-exp (f ops2 fs)
                             (if (null? ops2)
                                 (cases factor f
                                   (id-exp (id resto)
                                           (cases resto-id resto
                                             (resto-llamadas (argss)
                                                             (if (null? argss)
                                                                 id
                                                                 (error-lado-izquierdo)))))
                                   (else (error-lado-izquierdo)))
                                 (error-lado-izquierdo))))
                  (error-lado-izquierdo))))))


;;error-lado-izquierdo
;;Lanza el error cuando el lado izquierdo de -> no es una variable.

(define error-lado-izquierdo
  (lambda ()
    (eopl:error 'asignacion "El lado izquierdo de -> debe ser una variable")))


;;evaluar-nivel-rel
;;Recibe el valor acumulado, los operadores relacionales y las expresiones aritméticas
;;que faltan; aplica cada operador de izquierda a derecha y retorna el resultado.

(define evaluar-nivel-rel
  (lambda (acc ops bs env)
    (if (null? ops)
        acc
        (evaluar-nivel-rel (aplicar-op-rel (car ops) acc (evaluar-aritmetica (car bs) env))
                           (cdr ops) (cdr bs) env))))

;;evaluar-aritmetica
;;Evalúa sumas, restas y concatenaciones de izquierda a derecha.

(define evaluar-aritmetica
  (lambda (a env)
    (cases aritmetica a
      (ad-exp (t ops ts)
              (evaluar-nivel-ad (evaluar-termino t env) ops ts env)))))

;;evaluar-nivel-ad
;;Igual que evaluar-nivel-rel pero para +, - y concatenar sobre términos.

(define evaluar-nivel-ad
  (lambda (acc ops ts env)
    (if (null? ops)
        acc
        (evaluar-nivel-ad (aplicar-op-ad (car ops) acc (evaluar-termino (car ts) env))
                          (cdr ops) (cdr ts) env))))

;;evaluar-termino
;;Evalúa multiplicaciones y divisiones de izquierda a derecha.

(define evaluar-termino
  (lambda (t env)
    (cases termino t
      (mul-exp (f ops fs)
               (evaluar-nivel-mul (evaluar-factor f env) ops fs env)))))


;;evaluar-nivel-mul
;;Igual que evaluar-nivel-rel pero para * y / sobre factores.

(define evaluar-nivel-mul
  (lambda (acc ops fs env)
    (if (null? ops)
        acc
        (evaluar-nivel-mul (aplicar-op-mul (car ops) acc (evaluar-factor (car fs) env))
                           (cdr ops) (cdr fs) env))))

;;evaluar-factor
;;Evalúa literales, booleanos, paréntesis, primitivas unarias, print e identificadores
;;(variable o llamada a procedimiento).

(define evaluar-factor
  (lambda (f env)
    (cases factor f
      (numero-lit (num) num)
      (cadena-lit (txt) (substring txt 1 (- (string-length txt) 1)))
      (true-exp () #t)
      (false-exp () #f)
      (and-exp (exp1 exp2)
               (if (valor-verdad? (evaluar-expresion exp1 env))
                   (valor-verdad? (evaluar-expresion exp2 env))
                   #f))
      (or-exp (exp1 exp2)
              (if (valor-verdad? (evaluar-expresion exp1 env))
                  #t
                  (valor-verdad? (evaluar-expresion exp2 env))))
      (parentesis-exp (exps)
                      (if (= (length exps) 1)
                             (evaluar-expresion (car exps) env)
                             (evaluar-lista-exp exps env)))
      (primapp-un-exp (prim-unaria exp)
                      (aplicar-primitiva-unaria prim-unaria (evaluar-expresion exp env)))
      (print-exp (exps)
                 (begin (imprimir-valores (evaluar-lista-exp exps env))
                        0))
      (id-exp (id resto)
        (cases resto-id resto
          (resto-llamadas (argss)
                          (aplicar-llamadas (buscar-variable id env) id argss env))))
      ;; --- lista ---
      (lista-vacia-exp () '())
      (primapp-lista-exp (prim exps)
                         (aplicar-primitiva-listas prim(evaluar-lista-exp exps env)))
      
;; --- vectores ---
      (vec-exp (exps)
               (un-vector (crear-ref (tipo-void))
                          (crear-ref (evaluar-lista-exp exps env))))

      (make-vector-exp (exp)
                       (let ((n (exigir-entero 'make-vector (evaluar-expresion exp env))))
                         (if (< n 0)
                             (eopl:error 'make-vector "El tamaño no puede ser negativo")
                             (un-vector (crear-ref (tipo-void))
                                        (crear-ref (repetir 'sin-valor n))))))

      (ref-vec-exp (exp1 exp2)
                   (let* ((v (exigir-vector 'ref-vector (evaluar-expresion exp1 env)))
                          (c (contenido-vector v))
                          (p (exigir-posicion 'ref-vector (evaluar-expresion exp2 env) (length c))))
                     (list-ref c p)))

      (set-vec-exp (exp1 exp2 exp3)
                   (let* ((v (exigir-vector 'set-vector (evaluar-expresion exp1 env)))
                          (c (contenido-vector v))
                          (p (exigir-posicion 'set-vector (evaluar-expresion exp2 env) (length c)))
                          (x (validar-elemento-vector v (evaluar-expresion exp3 env))))
                     (begin (cambiar-contenido-vector! v (reemplazar-en c p x))
                            v)))

      (append-vec-exp (exp1 exp2)
                      (let* ((v (exigir-vector 'append-vector (evaluar-expresion exp1 env)))
                             (x (validar-elemento-vector v (evaluar-expresion exp2 env))))
                        (begin (cambiar-contenido-vector! v (unir-listas (contenido-vector v) (list x)))
                               v)))

      (delete-val-exp (exp1 exp2)
                      (let* ((v (exigir-vector 'delete-val-vector (evaluar-expresion exp1 env)))
                             (c (contenido-vector v))
                             (p (exigir-posicion 'delete-val-vector (evaluar-expresion exp2 env) (length c))))
                        (begin (cambiar-contenido-vector! v (eliminar-en c p))
                               v)))

      (insert-val-exp (exp1 exp2 exp3)
                      (let* ((v (exigir-vector 'insert-val-vector (evaluar-expresion exp1 env)))
                             (c (contenido-vector v))
                             (p (exigir-posicion 'insert-val-vector (evaluar-expresion exp2 env) (+ (length c) 1)))
                             (x (validar-elemento-vector v (evaluar-expresion exp3 env))))
                        (begin (cambiar-contenido-vector! v (insertar-en c p x))
                               v)))
      ;; --- diccionarios ---
      (dict-exp (claves valores)
                (crear-dict (evaluar-lista-exp claves env)
                            (evaluar-lista-exp valores env)))
      (primapp-dict-exp (prim exps)
                        (aplicar-primitiva-dict prim (evaluar-lista-exp exps env)))

      
      ;; --- SAT ---
      (sat-exp (nvars primera resto)
               (crear-instancia-sat nvars primera resto))
      (solve-exp (exp)
                 (resolver-sat (evaluar-expresion exp env)))
      )))

;;Funciones auxiliares
;;repetir
;;Recibe un valor x y un entero n y retorna una lista con n copias de x.

(define repetir
  (lambda (x n)
    (if (= n 0) '() (cons x (repetir x (- n 1))))))

;;reemplazar-en
;;Retorna una lista nueva igual a lst pero con x en la posición pos.

(define reemplazar-en
  (lambda (lst pos x)
    (if (= pos 0)
        (cons x (cdr lst))
        (cons (car lst) (reemplazar-en (cdr lst) (- pos 1) x)))))

;;eliminar-en
;;Retorna una lista nueva sin el elemento de la posición pos.

(define eliminar-en
  (lambda (lst pos)
    (if (= pos 0)
        (cdr lst)
        (cons (car lst) (eliminar-en (cdr lst) (- pos 1))))))

;;insertar-en
;;Retorna una lista nueva con x insertado en la posición pos (el resto se desplaza a la derecha).

(define insertar-en
  (lambda (lst pos x)
    (if (= pos 0)
        (cons x lst)
        (cons (car lst) (insertar-en (cdr lst) (- pos 1) x)))))

;;validar-elemento-vector
;;Si el vector ya tiene tipo vector<T>, valida que x sea de tipo T y lo retorna; si no, lo retorna tal cual.

(define validar-elemento-vector
  (lambda (v x)
    (cases tipo (tipo-del-vector v)
      (tipo-vector (t1) (validar-tipo t1 'vector x))
      (else x))))

;;contar-elementos
;;Recibe una lista y devuelve cuántos elementos tiene.
;;Se usa para calcular la longitud de un texto (primitiva longitud)

(define contar-elementos
  (lambda (lst)
    (if (null? lst)
        0
        (+ 1 (contar-elementos (cdr lst))))))

;;unir-listas
;;Recibe dos listas y devuelve una sola con los elementos de la primera
;;seguidos de los de la segunda.
;;Se usa para concatenar textos (primitiva concatenar)

(define unir-listas
  (lambda (l1 l2)
    (if (null? l1)
        l2
        (cons (car l1)
              (unir-listas (cdr l1) l2)))))

;;aplicar-llamadas
;;Si no hay listas de argumentos, devuelve el valor de la variable tal cual.
;;Si las hay, aplica el procedimiento a cada lista en orden (normalmente es solo una).

(define aplicar-llamadas
  (lambda (valor id argss env)
    (if (null? argss)
        valor
        (if (procVal? valor)
            (aplicar-llamadas (aplicar-procedimiento valor (evaluar-lista-exp (car argss) env))
                              id
                              (cdr argss)
                              env)
            (eopl:error 'app-exp "~s no es un procedimiento" id)))))

;;aplicar-op-rel
;;Aplica un operador relacional a dos valores ya evaluados; retorna un booleano.

(define aplicar-op-rel
  (lambda (prim v1 v2)
    (cases op-rel prim
      (primitiva-mayor () (> v1 v2))
      (primitiva-menor () (< v1 v2))
      (primitiva-mayor-igual () (>= v1 v2))
      (primitiva-menor-igual () (<= v1 v2))
      (primitiva-diferente () (not (iguales? v1 v2)))
      (primitiva-distinto () (not (iguales? v1 v2)))
      (primitiva-comparador-igual () (iguales? v1 v2)))))

;;aplicar-op-ad
;;Aplica suma, resta o concatenación a dos valores ya evaluados.

(define aplicar-op-ad
  (lambda (prim v1 v2)
    (cases op-ad prim
      (primitiva-suma () (+ v1 v2))
      (primitiva-resta () (- v1 v2))
      (primitiva-concat () (list->string (unir-listas (string->list v1) (string->list v2)))))))

;;aplicar-op-mul
;;Aplica multiplicación o división a dos valores ya evaluados.

(define aplicar-op-mul
  (lambda (prim v1 v2)
    (cases op-mul prim
      (primitiva-multi () (* v1 v2))
      (primitiva-div () (/ v1 v2))
      (primitiva-mod ()
        (if (= v2 0)
            (eopl:error 'modulo "No se puede calcular modulo por cero")
            (- v1 (* v2 (floor (/ v1 v2)))))))))

;;iguales?
;;Recibe dos valores y retorna #t si son iguales. Compara booleanos con eq? y
;;números con =. Se usa en las primitivas == y !=.

(define iguales?
  (lambda (v1 v2)
    (if (and (boolean? v1) (boolean? v2))
        (eq? v1 v2)
        (= v1 v2))))
                       

;;aplicar-primitiva-unaria
;;Recibe una primitiva unaria y un valor ya evaluado, y devuelve el resultado
;;de aplicarle la primitiva (longitud, add1, sub1, neg).
;;Se usa en evaluar-factor para las expresiones de la forma primitiva(exp)

(define aplicar-primitiva-unaria
  (lambda (prim v1)
    (cases primitiva-unaria prim
      (primitiva-longitud () (contar-elementos (string->list v1))) 
      (primitiva-add1 () (+ v1 1))
      (primitiva-sub1 () (- v1 1))
      (primitiva-negacion-booleana () (not (valor-verdad? v1)))
      (primitiva-not () (not (valor-verdad? v1)))
      (primitiva-vec? () (vector-lf? v1))
     )))

;;aplicar-primitiva-listas
(define aplicar-primitiva-listas
  (lambda (prim args)
    (cases primitiva-lista prim
      (primitiva-empty? () (null? (car args)))
      (primitiva-make-list () (if (mismo-tipo? (car args)(cadr args))
                                  (cons (car args) (cadr args))
                                  (eopl:error 'make-list "El elemento ~s no es del mismo tipo que los de la lista" (car args))))
      (primitiva-list? () (list? (car args)))
      (primitiva-head () (if (null? (car args))
                              (eopl:error 'head "La lista está vacía")
                              (car (car args))))
      (primitiva-tail () (if (null? (car args))
                            (eopl:error 'tail "No se puede sacar tail de una lista vacia")
                            (cdr (car args))))
      (primitiva-append ()(let ((l1 (car args))
                                (l2 (cadr args)))
                            (if (or (null? l1)(mismo-tipo? (car l1) l2))
                                (unir-listas l1 l2)
                                (eopl:error 'append "Las dos listas deben tener el mismo tipo de elementos"))))
      (primitiva-ref-list () (list-ref (car args)
                                       (exigir-posicion 'ref-list (cadr args)(contar-elementos (car args)))))
      (primitiva-length () (contar-elementos (exigir-lista 'length (argumento 'length args 1 0)))))))
      
;;aplicar-primitiva-dict
;;Recibe una primitiva de diccionarios y la lista de argumentos ya evaluados.
(define aplicar-primitiva-dict
  (lambda (prim args)
    (cases primitiva-diccionario prim
      (primitiva-create-dict () (crear-dict '() '()))
      (primitiva-dict? () (dict-lf? (car args)))
      (primitiva-ref-dict ()
                          (buscar-clave (pares-dict (exigir-dict 'ref-dict (car args))) (cadr args)))
      (primitiva-set-dict ()
                         (let ((d (exigir-dict 'set-dict (car args)))
                               (k (cadr args))
                               (v (caddr args)))
                           (validar-par-dict d k v)
                           (cambiar-pares-dict! d (poner-clave (pares-dict d) k v))
                           d))
      (primitiva-keys ()
                      (map car (pares-dict (exigir-dict 'keys (car args)))))
      (primitiva-values ()
                      (map cdr (pares-dict (exigir-dict 'values (car args))))))))
      

;;tipo-de
;;Recibe un valor y devuelve un símbolo con su tipo
;;int y float cuentan como  el mismo tipo ('numero)
(define tipo-de
  (lambda (v)
    (cond ((number? v) 'numero)
          ((string? v) 'string)
          ((boolean? v) 'bool)
          ((list? v) 'lista)
          (else 'otro))))

;;mismo-tipo?
;;Recibe un valor y una lista; retorna #t si la lista está vacía o si el valor es
;;del mismo tipo que el primer elemento de la lista.
(define mismo-tipo?
  (lambda (v lst)
    (or (null? lst)
        (eq? (tipo-de v)(tipo-de (car lst))))))

;;crear-dict
;;Recibe la lista de claves y la de valores ya evaluadas y crea un diccionario nuevo.
;;Su tipo empieza en void; validar-tipo le pone el tipo declarado (preparar-valor).
;;Si una clave se repite en el literal, lanza error porque las claves son únicas.

(define crear-dict
  (lambda (claves valores)
    (un-dict (crear-ref (tipo-void))
             (crear-ref (armar-pares claves valores)))))

;;armar-pares
;;Une claves y valores en pares.
(define armar-pares
  (lambda (claves valores)
    (cond ((null? claves) '())
          ((esta-clave? (car claves) (cdr claves))
           (eopl:error 'dict "La clave ~s esta repetida" (car claves)))
          (else (cons (cons (car claves) (car valores))
                      (armar-pares (cdr claves) (cdr valores)))))))

;;esta-clave?: #t si la clave k aparece en la lista de claves.
(define esta-clave?
  (lambda (k claves)
    (cond ((null? claves) #f)
          ((valores-iguales? k (car claves)) #t)
          (else (esta-clave? k (cdr claves))))))

;;buscar-clave: devuelve el valor asociado a k en la lista de pares, o error si no está.
(define buscar-clave
  (lambda (pares k)
    (cond ((null? pares) (eopl:error 'ref-dict "La clave ~s no existe" k))
          ((valores-iguales? (car (car pares)) k) (cdr (car pares)))
          (else (buscar-clave (cdr pares) k)))))

;;poner-clave: devuelve los pares con k cambiada a v; si k no está, agrega el par al final.
(define poner-clave
  (lambda (pares k v)
    (cond ((null? pares) (list (cons k v)))
          ((valores-iguales? (car (car pares)) k) (cons (cons k v) (cdr pares)))
          (else (cons (car pares) (poner-clave (cdr pares) k v))))))

;;validar-par-dict: si el diccionario ya tiene tipo dict<T,U>, la clave debe ser T y el valor U.
(define validar-par-dict
  (lambda (d k v)
    (cases tipo (tipo-del-dict d)
      (tipo-dict (tk tv)
                 (if (and (valor-coincide-tipo? tk k) (valor-coincide-tipo? tv v))
                     #t
                     (eopl:error 'set-dict "El par ~s : ~s no coincide con el tipo del diccionario" k v)))
      (else #t))))

;;*******************************************************************************************
;;Implementación de instancias SAT y primitiva solve

;;crear-instancia-sat
;;Valida que nvars sea un entero positivo y que todos los literales de las cláusulas
;;estén en el rango [-nvars, nvars] sin incluir el 0. Retorna un valor instancia-sat.

(define crear-instancia-sat
  (lambda (nvars primera resto)
    (if (and (number? nvars) (integer? nvars) (exact? nvars) (> nvars 0))
        (una-instancia nvars
                       (map (lambda (c) (extraer-clausula c nvars))
                            (cons primera resto)))
        (eopl:error 'FNC "El numero de variables debe ser un entero positivo, se recibio ~s" nvars))))

;;extraer-clausula
;;Convierte una clausula-sat del árbol de sintaxis abstracta en una lista de enteros validados.

(define extraer-clausula
  (lambda (c nvars)
    (cases clausula-sat c
      (una-clausula-sat (primero resto)
                        (validar-literales (cons primero resto) nvars)))))

;;validar-literales
;;Verifica que cada literal sea un entero exacto distinto de 0 con valor absoluto <= nvars.

(define validar-literales
  (lambda (lits nvars)
    (if (null? lits)
        '()
        (let ((lit (car lits)))
          (if (and (number? lit)
                   (integer? lit)
                   (exact? lit)
                   (not (= lit 0))
                   (<= (abs lit) nvars))
              (cons lit (validar-literales (cdr lits) nvars))
              (eopl:error 'FNC
                          "Literal invalido ~s para una instancia de ~s variables"
                          lit nvars))))))

;;resolver-sat
;;Implementación de la primitiva solve. Verifica que el argumento sea una instancia SAT
;;y realiza búsqueda exhaustiva de una asignación que satisfaga todas las cláusulas.

(define resolver-sat
  (lambda (val)
    (if (instancia-sat? val)
        (cases instancia-sat val
          (una-instancia (nvars clausulas)
                         (let ((sol (buscar-asignacion nvars '() clausulas)))
                           (if sol
                               (list 'satisfactible sol)
                               (list 'insatisfactible '())))))
        (eopl:error 'solve "Se esperaba una instancia SAT y se recibio ~s" val))))

;;buscar-asignacion
;;Explora recursivamente las 2^n asignaciones posibles de valores booleanos (#f y #t).
;;Se detiene inmediatamente al encontrar la primera asignación que satisface la fórmula.

(define buscar-asignacion
  (lambda (restantes actual clausulas)
    (if (= restantes 0)
        (let ((asignacion (invertir-lista actual '())))
          (if (formula-satisfecha? clausulas asignacion)
              asignacion
              #f))
        (let ((con-false (buscar-asignacion (- restantes 1) (cons #f actual) clausulas)))
          (if con-false
              con-false
              (buscar-asignacion (- restantes 1) (cons #t actual) clausulas))))))

;;invertir-lista
;;Invierte una lista usando un acumulador para dejar las variables en orden 1..n.

(define invertir-lista
  (lambda (lst acc)
    (if (null? lst)
        acc
        (invertir-lista (cdr lst) (cons (car lst) acc)))))

;;formula-satisfecha?
;;Retorna #t si todas las cláusulas (conectadas por and) son verdaderas bajo la asignación.

(define formula-satisfecha?
  (lambda (clausulas asignacion)
    (cond
      ((null? clausulas) #t)
      ((clausula-satisfecha? (car clausulas) asignacion)
       (formula-satisfecha? (cdr clausulas) asignacion))
      (else #f))))

;;clausula-satisfecha?
;;Retorna #t si al menos un literal (conectado por or) es verdadero bajo la asignación.

(define clausula-satisfecha?
  (lambda (clausula asignacion)
    (cond
      ((null? clausula) #f)
      ((literal-satisfecho? (car clausula) asignacion) #t)
      (else (clausula-satisfecha? (cdr clausula) asignacion)))))

;;literal-satisfecho?
;;Evalúa un literal contra la asignación: positivo exige #t, negativo exige #f.

(define literal-satisfecho?
  (lambda (lit asignacion)
    (let ((val (list-ref asignacion (- (abs lit) 1))))
      (if (> lit 0)
          val
          (not val)))))

;;valor-verdad?
;;Función que recibe un booleano o un numero y retorna #f si es 0 y #t en cualquier otro caso.

(define valor-verdad?
  (lambda (x)
    (cond
      ((boolean? x) x)
      ((number? x) (not (zero? x)))
      (else (eopl:error 'valor-verdad? "El valor ~s no se puede usar como condición" x)))))

;;evaluar-lista-exp
;;Funcion que recibe una lista de expresiones y un entorno donde opera retorna la
;;lista del resultado de evaluar cada expresion en el entorno dado

(define evaluar-lista-exp
  (lambda(exps env)
    (cond
      [(null? exps) '()]
      [else
       (cons (evaluar-expresion (car exps) env) (evaluar-lista-exp (cdr exps) env))]
      )
    )
  )


;;aplicar-procedimiento
;;Verifica cantidad y tipo de los argumentos y evalúa el cuerpo en un ambiente nuevo
;;que extiende el de la cerradura. El paso es por valor: cada parámetro es una
;;referencia nueva.

(define aplicar-procedimiento
  (lambda (proc args)
    (cases procVal proc
      (cerradura (tipos ids cuerpo amb)
                 (if (not (= (length ids) (length args)))
                     (eopl:error 'aplicar-procedimiento
                                 "Se esperaban ~s argumentos y se recibieron ~s"
                                 (length ids) (length args))
                     (evaluar-secuencia
                      cuerpo
                      (extender-ambiente-var ids
                                             (validar-args tipos ids args)
                                             tipos
                                             (map (lambda (i) #f) ids)
                                             amb)))))))


;;validar-args
;;Recibe la lista de tipos, de identificadores y de argumentos de un procedimiento,
;;valida cada argumento contra su tipo y retorna la lista de argumentos.

(define validar-args
  (lambda (tipos ids args)
    (if (null? tipos)
        '()
        (cons (validar-tipo (car tipos) (car ids) (car args))
              (validar-args (cdr tipos) (cdr ids) (cdr args))))))

;;evaluar-secuencia
;;Evalúa las sentencias de una secuencia en orden y retorna el valor de la última.

(define evaluar-secuencia
  (lambda (sec env)
    (cases secuencia sec
      (una-secuencia (s ss) (evaluar-sentencias (cons s ss) env)))))

;;evaluar-sentencias
;;Evalúa una lista de sentencias en orden y retorna el valor de la última.

(define evaluar-sentencias
  (lambda (sents env)
    (let ((v (evaluar-sentencia (car sents) env)))
      (if (null? (cdr sents))
          v
          (evaluar-sentencias (cdr sents) env)))))

;;evaluar-sentencia
;;Evalúa una sentencia: expresión simple, estructura de control o return.
;;return no interrumpe la ejecución; solo produce el valor de su expresión.

(define evaluar-sentencia
  (lambda (sent env)
    (cases sentencia sent
      (sentencia-exp (exp) (evaluar-expresion exp env))
      (sentencia-estructura (est) (evaluar-estructura est env))
      (sentencia-return (r) (evaluar-retorno r env)))))


;;evaluar-retorno
;;Evalúa lo que va después de return: una expresión o una estructura de control.

(define evaluar-retorno
  (lambda (r env)
    (cases retorno r
      (retorno-exp (exp) (evaluar-expresion exp env))
      (retorno-estructura (est) (evaluar-estructura est env)))))

;;evaluar-estructura
;;Evalúa BLOCK, LOCALS, if, switch, while y for.

(define evaluar-estructura
  (lambda (est env)
    (cases estructura est
      (block-est (sec) (evaluar-secuencia sec env))
      (locals-est (d ds sec)
                  (evaluar-secuencia sec (evaluar-declaraciones (cons d ds) env)))
      (if-est (test sec-v sec-f)
              (if (valor-verdad? (evaluar-expresion test env))
                  (evaluar-secuencia sec-v env)
                  (evaluar-secuencia sec-f env)))
      (switch-est (exp vals secs default)
                  (evaluar-switch (evaluar-expresion exp env) vals secs default env))
      (while-est (test sec) (evaluar-while test sec env))
      (for-est (init test update sec)
               (begin (evaluar-expresion init env)
                      (evaluar-for test update sec env))))))

;;evaluar-switch
;;Ejecuta la secuencia del primer case cuyo valor coincide; si ninguno, el default.

(define evaluar-switch
  (lambda (v vals secs default env)
    (cond
      ((null? vals) (evaluar-secuencia default env))
      ((valores-iguales? v (evaluar-expresion (car vals) env))
       (evaluar-secuencia (car secs) env))
      (else (evaluar-switch v (cdr vals) (cdr secs) default env)))))


;;valores-iguales?
;;Compara dos valores para el switch: números con = y los demás (cadenas, booleanos) con equal?.

(define valores-iguales?
  (lambda (a b)
    (if (and (number? a) (number? b))
        (= a b)
        (equal? a b))))

;;evaluar-while
;;Repite la secuencia mientras la condición sea verdadera. Retorna 0.

(define evaluar-while
  (lambda (test sec env)
    (if (valor-verdad? (evaluar-expresion test env))
        (begin (evaluar-secuencia sec env)
               (evaluar-while test sec env))
        0)))

;;evaluar-for
;;Evalúa condición, cuerpo y actualización hasta que la condición sea falsa. Retorna 0.

(define evaluar-for
  (lambda (test update sec env)
    (if (valor-verdad? (evaluar-expresion test env))
        (begin (evaluar-secuencia sec env)
               (evaluar-expresion update env)
               (evaluar-for test update sec env))
        0)))

;;imprimir-valores
;;Imprime los valores separados por espacio y termina con salto de línea.

(define imprimir-valores
  (lambda (vals)
    (if (null? vals)
        (newline)
        (begin
          (display (formatear-valor (car vals)))
          (if (null? (cdr vals)) (newline) (display " "))
          (imprimir-valores (cdr vals))))))


;;formatear-valor
;;Convierte un valor a texto para print: True/False, listas (1 2 3), vectores [1, 2],
;;diccionarios {"a": 1}, instancias SAT y procedimientos.

(define formatear-valor
  (lambda (v)
    (cond
      ((eq? v #t) "True")
      ((eq? v #f) "False")
      ((number? v) (number->string v))
      ((string? v) v)
      ((symbol? v) (symbol->string v))
      ((null? v) "()")
      ((list? v) (string-append "(" (unir-con " " (map formatear-elemento v)) ")"))
      ((vector-lf? v) (string-append "[" (unir-con ", " (map formatear-elemento (contenido-vector v))) "]"))
      ((dict-lf? v) (string-append "{" (unir-con ", " (map formatear-par (pares-dict v))) "}"))
      ((instancia-sat? v) (formatear-sat v))
      ((procVal? v) "<procedimiento>")
      (else v))))

(define formatear-elemento
  (lambda (v)
    (if (string? v) (string-append "\"" v "\"") (formatear-valor v))))

(define formatear-par
  (lambda (p)
    (string-append (formatear-elemento (car p)) ": " (formatear-elemento (cdr p)))))

(define formatear-sat
  (lambda (v)
    (cases instancia-sat v
      (una-instancia (n cs)
                     (string-append "FNC " (number->string n) " ("
                                    (unir-con " and "
                                              (map (lambda (c)
                                                     (string-append "(" (unir-con " or " (map number->string c)) ")"))
                                                   cs))
                                    ")")))))

(define unir-con
  (lambda (sep strs)
    (cond ((null? strs) "")
          ((null? (cdr strs)) (car strs))
          (else (string-append (car strs) sep (unir-con sep (cdr strs)))))))

;;valor-a-dato
;;Convierte un valor del lenguaje en un dato simple que el REPL escribe de forma legible
;;(True/False, <procedimiento>, vectores, diccionarios e instancias SAT).

(define valor-a-dato
  (lambda (v)
    (cond
      ((eq? v #t) 'True)
      ((eq? v #f) 'False)
      ((procVal? v) '<procedimiento>)
      ((vector-lf? v) (list->vector (map valor-a-dato (contenido-vector v))))
      ((dict-lf? v) (map (lambda (p) (cons (valor-a-dato (car p)) (valor-a-dato (cdr p))))
                         (pares-dict v)))
      ((instancia-sat? v) (cases instancia-sat v
                            (una-instancia (n cs) (list 'FNC n cs))))
      ((list? v) (map valor-a-dato v))
      (else v))))

;(interpretador)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;Ejemplos de listas con scan&parse

;;Literal de lista y lista vacía
;(scan&parse "GLOBALS { list<int> nums = (1, 2, 3); list<int> vacia = empty; } PROGRAM { proc main() { return nums; } }")
;;empty? y list?
;(scan&parse "GLOBALS { } PROGRAM { proc main() { print(empty?(empty), list?(42)); return 0; } }")
;;make-list
;(scan&parse "GLOBALS { list<int> nums = make-list(1, empty); } PROGRAM { proc main() { nums -> make-list(2, nums); return nums; } }")
;;head y tail
;(scan&parse "GLOBALS { list<int> nums = (10, 20, 30); } PROGRAM { proc main() { print(head(nums)); return tail(nums); } }")
;;append
;(scan&parse "GLOBALS { list<int> a = (1, 2); list<int> b = (3, 4); } PROGRAM { proc main() { return append(a, b); } }")
;;ref-list y length
;(scan&parse "GLOBALS { list<int> nums = (10, 20, 30); } PROGRAM { proc main() { print(ref-list(nums, 1)); return length(nums); } }")
;;Procedimiento recursivo que suma una lista
;(scan&parse "GLOBALS { proc suma = lambda (list<int> l) { if empty?(l) { return 0; } else { return head(l) + suma(tail(l)); } } } PROGRAM { proc main() { return suma((1, 2, 3, 4)); } }")


;;Ejemplos de diccionarios con scan&parse

;;Literal de diccionario
;(scan&parse "GLOBALS { dict<string, int> edades = {\"Juan\": 25, \"Ana\": 30}; } PROGRAM { proc main() { return edades; } }")
;;create-dict y dict?
;(scan&parse "GLOBALS { dict<string, int> d = create-dict(); } PROGRAM { proc main() { print(dict?(d), dict?(42)); return 0; } }")
;;set-dict y ref-dict
;(scan&parse "GLOBALS { dict<string, int> d = create-dict(); } PROGRAM { proc main() { set-dict(d, \"edad\", 34); set-dict(d, \"edad\", 35); return ref-dict(d, \"edad\"); } }")
;;keys y values
;(scan&parse "GLOBALS { dict<string, int> edades = {\"Juan\": 25, \"Ana\": 30}; } PROGRAM { proc main() { print(keys(edades)); return values(edades); } }")

;;Ejemplos de SAT con scan&parse

;;Instancia SAT satisfactible (Ejemplo 1 del enunciado)
;(scan&parse "GLOBALS { sat x = FNC 4 ((1 or -2 or 3 or 4) and (-2 or 3) and (-1 or -2 or -3) and (3 or 4) and (2)); } PROGRAM { proc main() { return solve(x); } }")

;;Instancia SAT insatisfactible (Ejemplo 2 del enunciado)
;(scan&parse "GLOBALS { sat x = FNC 2 ((1 or 2) and (-1) and (-2)); } PROGRAM { proc main() { return solve(x); } }")

;;Instancia SAT como parámetro de un procedimiento y guardada en void
;(scan&parse "GLOBALS { proc probar = lambda (sat f) { return solve(f); } } PROGRAM { proc main() { return LOCALS { sat formula = FNC 3 ((1 or -2) and (2) and (-1 or 3)); void res = probar(formula); } { print(formula); print(res); return res; } } }")

;;Ejemplos de vectores con scan&parse

;;Literal de vector (int y float)
;(scan&parse "GLOBALS { vector<int> nums = [10, 20, 30]; vector<float> vals = [1.5, 2.3, 3.8]; } PROGRAM { proc main() { print(nums, vals); return 0; } }")
;;vector? (imprime True False)
;(scan&parse "GLOBALS { vector<int> v = [10, 20, 30]; } PROGRAM { proc main() { print(vector?(v), vector?(42)); return 0; } }")
;;make-vector (imprime [0, 0, 0])
;(scan&parse "GLOBALS { vector<int> v = make-vector(3); } PROGRAM { proc main() { print(v); return 0; } }")
;;ref-vector (retorna 20)
;(scan&parse "GLOBALS { vector<int> v = [10, 20, 30]; } PROGRAM { proc main() { return ref-vector(v, 1); } }")
;;set-vector (imprime [10, 50, 30] y retorna 50)
;(scan&parse "GLOBALS { vector<int> v = [10, 20, 30]; } PROGRAM { proc main() { set-vector(v, 1, 50); print(v); return ref-vector(v, 1); } }")
;;append-vector (imprime [10, 20, 30, 40] y retorna 40)
;(scan&parse "GLOBALS { vector<int> v = [10, 20, 30]; } PROGRAM { proc main() { append-vector(v, 40); print(v); return ref-vector(v, 3); } }")
;;delete-val-vector (imprime [10, 30, 40] y retorna 30)
;(scan&parse "GLOBALS { vector<int> v = [10, 20, 30, 40]; } PROGRAM { proc main() { delete-val-vector(v, 1); print(v); return ref-vector(v, 1); } }")
;;insert-val-vector (imprime [10, -5, 20, 30, 40] y retorna -5)
;(scan&parse "GLOBALS { vector<int> v = [10, 20, 30, 40]; } PROGRAM { proc main() { insert-val-vector(v, 1, -5); print(v); return ref-vector(v, 1); } }")
;;Recorrer un vector con while y sumar sus elementos (retorna 10)
;(scan&parse "GLOBALS { vector<int> v = [1, 2, 3, 4]; } PROGRAM { proc main() { return LOCALS { int i = 0; int suma = 0; } { while (i < 4) { suma -> suma + ref-vector(v, i); i -> i + 1; } suma; } } }")
;;Vector pasado a un procedimiento: el procedimiento lo modifica (imprime [100, 2, 3] y retorna 100)
;(scan&parse "GLOBALS { vector<int> v = [1, 2, 3]; proc duplicar = lambda (vector<int> w) { return set-vector(w, 0, 100); } } PROGRAM { proc main() { duplicar(v); print(v); return ref-vector(v, 0); } }")
;;Vector local dentro de LOCALS (imprime [1, 2, 3] y retorna 3)
;(scan&parse "GLOBALS { } PROGRAM { proc main() { return LOCALS { vector<int> v = [1, 2]; } { append-vector(v, 3); print(v); return ref-vector(v, 2); } } }")
;;Error: el valor no coincide con el tipo del vector
;(scan&parse "GLOBALS { vector<int> v = [10, 20, 30]; } PROGRAM { proc main() { append-vector(v, \"hola\"); return 0; } }")
;;Error: posición fuera de rango
;(scan&parse "GLOBALS { vector<int> v = [10, 20, 30]; } PROGRAM { proc main() { return ref-vector(v, 5); } }")
;;Ejemplos de módulo (%) con scan&parse
;(scan&parse "GLOBALS { } PROGRAM { proc main() { return 10 % 3; } }")
;(scan&parse "GLOBALS { } PROGRAM { proc main() { return 7.5 % 2.0; } }")