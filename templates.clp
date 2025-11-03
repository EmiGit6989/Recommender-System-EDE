;; ----------------------------------------------------
;; --- 1. TEMPLATES (Estructuras de Datos)
;; ----------------------------------------------------

(deftemplate producto
  "Define los productos en el inventario"
  (slot tipo (type SYMBOL))        ; smartphone, computador, accesorio
  (slot marca (type SYMBOL))
  (slot modelo (type STRING))
  (slot precio (type FLOAT))
  (slot stock (type INTEGER))
)

(deftemplate tarjeta
  "Define la información de las tarjetas de crédito"
  (slot id-tarjeta (type INTEGER))
  (slot banco (type SYMBOL))
  (slot grupo (type SYMBOL))      ; VISA, MASTERCARD, AMEX
  (slot tipo (type SYMBOL))       ; oro, clasica, etc.
)

(deftemplate cliente
  "Define la información del cliente"
  (slot id-cliente (type INTEGER))
  (slot nombre (type STRING))
  (slot tipo (type SYMBOL) (default menudista)) ; menudista, mayorista
)

(deftemplate orden-compra
  "Define la cabecera de la orden (el 'carrito')"
  (slot id-orden (type INTEGER))
  (slot id-cliente (type INTEGER))
  (slot metodo-pago (type SYMBOL))  ; contado, tarjeta
  (slot id-tarjeta (type INTEGER) (default 0))
  (slot status (type SYMBOL) (default activa)) ; activa, procesada, cancelada
)

(deftemplate item-orden
  "Define cada producto dentro de una orden"
  (slot id-orden (type INTEGER))
  (slot modelo (type STRING))
  (slot qty (type INTEGER))
)

(deftemplate vale-generado
  "Un hecho que se crea cuando se genera un vale"
  (slot id-orden (type INTEGER))
  (slot id-cliente (type INTEGER))
  (slot monto (type FLOAT))
)