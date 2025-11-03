;; ----------------------------------------------------
;; ------------- 3. BASE DE REGLAS --------------------
;; ----------------------------------------------------

;; --- Reglas de la Tarea ---

; 1. En la compra de un iPhone 16, con tarjetas Banamex, ofrece 24 meses sin intereses.
(defrule oferta-msi-iphone16-banamex 
  (orden-compra (id-orden ?ido) (id-tarjeta ?idt))
  (item-orden (id-orden ?ido) (modelo "iPhone16"))
  (tarjeta (id-tarjeta ?idt) (banco banamex))
=>
  (printout t "[Oferta " ?ido "]: 24 Meses Sin Intereses con Banamex en iPhone16." crlf)
)

; 2. En la compra de un “Samsung Note 21”, con tarjeta de Liverpool VISA, ofrece 12 meses sin intereses.
(defrule oferta-msi-samsung-liverpool
  (orden-compra (id-orden ?ido) (id-tarjeta ?idt))
  (item-orden (id-orden ?ido) (modelo "Samsung Note 21"))
  (tarjeta (id-tarjeta ?idt) (banco liverpool) (grupo VISA))
=>
  (printout t "[Oferta " ?ido "]: 12 Meses Sin Intereses con Liverpool VISA en Samsung Note 21." crlf)
)

; 3. En la compra, al contado, de una “MacBook Air” y un iPhone16, ofrecer 100 pesos en vales por cada 1000 pesos de compra.
(defrule oferta-vales-combo-contado
  (orden-compra (id-orden ?ido) (id-cliente ?idc) (metodo-pago contado))
  (item-orden (id-orden ?ido) (modelo "MacBook Air") (qty ?q1))
  (item-orden (id-orden ?ido) (modelo "iPhone16") (qty ?q2))
  (producto (modelo "MacBook Air") (precio ?p1))
  (producto (modelo "iPhone16") (precio ?p2))
=>
  (bind ?total (+ (* ?p1 ?q1) (* ?p2 ?q2)))
  (bind ?monto-vale (* (integer (/ ?total 1000)) 100))
  (printout t "[Oferta " ?ido "]: Combo Contado genera Vales por $" ?monto-vale crlf)
  (assert (vale-generado (id-orden ?ido) (id-cliente ?idc) (monto ?monto-vale)))
)

; 4. Si el Cliente compra un Smartphone, ofrece una funda y mica con un 15% de descuento sobre accesorios.
(defrule recomendacion-desc-accesorios-por-smartphone
  (item-orden (id-orden ?ido) (modelo ?m))
  (producto (tipo smartphone) (modelo ?m))
=>
  (printout t "[Recomendacion " ?ido "]: Ofrecer 15% de descuento en Funda y Mica para " ?m "." crlf)
)


;; --- Reglas Mayorista/Menudista ---

; 5. Si CUALQUIER item de la orden tiene más de 10 unidades, es Mayorista.
(defrule clasificacion-mayorista
  (declare (salience 10)) ; Prioridad alta para clasificar primero
  ?o <- (orden-compra (id-orden ?ido) (id-cliente ?idc))
  (item-orden (id-orden ?ido) (qty ?q&:(> ?q 10)))
  ?c <- (cliente (id-cliente ?idc) (tipo menudista))
=>
  (printout t "[Clasificacion " ?ido "]: Cliente " ?idc " es MAYORISTA (compró " ?q " unidades)." crlf)
  (modify ?c (tipo mayorista))
)

; 6. Si NINGÚN item supera los 10, es Menudista (se queda como default).
(defrule clasificacion-menudista
  (declare (salience 5)) ; Prioridad menor
  (orden-compra (id-orden ?ido) (id-cliente ?idc) (status activa))
  (not (item-orden (id-orden ?ido) (qty ?q&:(> ?q 10))))
  (cliente (id-cliente ?idc) (tipo menudista))
=>
  (printout t "[Clasificacion " ?ido "]: Cliente " ?idc " es MENUDISTA." crlf)
)


;; --- Reglas de Stock o disponibilidad de articulos ---

; 7. Regla para Actualizar el Stock (se ejecuta al final)
(defrule actualizar-stock
  (declare (salience -10)) ; Prioridad baja, se ejecuta al final
  ?o <- (orden-compra (id-orden ?ido) (status activa))
  ?i <- (item-orden (id-orden ?ido) (modelo ?m) (qty ?q))
  ?p <- (producto (modelo ?m) (stock ?s&:(>= ?s ?q)))
=>
  (bind ?nuevo-stock (- ?s ?q))
  (modify ?p (stock ?nuevo-stock))
  (printout t "[Stock " ?ido "]: Stock de '" ?m "' actualizado a " ?nuevo-stock "." crlf)
  (retract ?i) ; Elimina el item de la orden para no procesarlo de nuevo
)

; 8. Regla para marcar la orden como procesada (cuando ya no quedan items)
(defrule orden-procesada
  (declare (salience -11))
  ?o <- (orden-compra (id-orden ?ido) (status activa))
  (not (item-orden (id-orden ?ido))) ; Si ya no hay items para esta orden
=>
  (modify ?o (status procesada))
  (printout t "[Sistema]: Orden " ?ido " procesada exitosamente." crlf)
)

; 9. Regla de Error de Stock (se ejecuta primero)
(defrule error-stock-insuficiente
  (declare (salience 20)) ; La prioridad MÁS ALTA
  ?o <- (orden-compra (id-orden ?ido) (status activa))
  (item-orden (id-orden ?ido) (modelo ?m) (qty ?q))
  (producto (modelo ?m) (stock ?s&:(< ?s ?q)))
=>
  (printout t "[ERROR " ?ido "]: Stock insuficiente para " ?m ". (Pedido: " ?q ", Stock: " ?s ")" crlf)
  (modify ?o (status cancelada)) ; Cancela la orden
)

; 10. Regla para limpiar items de una orden cancelada
(defrule limpiar-orden-cancelada
  (declare (salience 19))
  (orden-compra (id-orden ?ido) (status cancelada))
  ?i <- (item-orden (id-orden ?ido))
=>
  (retract ?i) ; Borra los items para que no disparen otras reglas
)


;; --- Recomendaciones y Ofertas ---

; 11. Recomendación: Si compra iPhone, ofrecer AirPods
(defrule recomendar-airpods
  (item-orden (id-orden ?ido) (modelo "iPhone16"))
  ; Y si NO compró AirPods en la misma orden
  (not (item-orden (id-orden ?ido) (modelo "AirPods Pro")))
=>
  (printout t "[Recomendacion " ?ido "]: ¡No olvides tus AirPods Pro para tu nuevo iPhone!" crlf)
)

; 12. Recomendación: Si compra MacBook, ofrecer funda
(defrule recomendar-funda-macbook
  (item-orden (id-orden ?ido) (modelo "MacBook Air"))
=>
  (printout t "[Recomendacion " ?ido "]: Protege tu MacBook Air con una funda." crlf)
)

; 13. Oferta: Envío Gratis en compras mayores a 30,000 (contado o tarjeta)
(defrule oferta-envio-gratis
  (orden-compra (id-orden ?ido) (status activa))
  ; (Se necesita sumar el total. Esta regla es más compleja)
  ; Esta es una forma de hacerlo (se dispara por CADA item que califica)
  (item-orden (id-orden ?ido) (modelo ?m) (qty ?q))
  (producto (modelo ?m) (precio ?p))
  (test (> (* ?p ?q) 30000)) ; Si UN solo item ya califica
=>
  (printout t "[Oferta " ?ido "]: ¡Envío Gratis Aplicado! (Superaste $30,000)." crlf)
)

; 14. Oferta: Descuento 5% en pago de contado (sobre el total)
(defrule oferta-descuento-contado
  (orden-compra (id-orden ?ido) (metodo-pago contado) (status activa))
=>
  (printout t "[Oferta " ?ido "]: 5% de descuento aplicado por pago de contado." crlf)
)

; 15. Oferta: Puntos dobles con AMEX
(defrule oferta-puntos-amex
  (orden-compra (id-orden ?ido) (id-tarjeta ?idt))
  (tarjeta (id-tarjeta ?idt) (banco amex))
=>
  (printout t "[Oferta " ?ido "]: ¡Acumulas Puntos Dobles con AMEX!" crlf)
)

; 16. Alerta de Stock: Si una compra deja el stock bajo (< 10)
(defrule alerta-stock-bajo
  (declare (salience -9)) ; Justo después de actualizar stock
  (producto (modelo ?m) (stock ?s&:(< ?s 10)))
=>
  (printout t "[Alerta Inventario]: Stock de '" ?m "' está bajo (" ?s " unidades)." crlf)
)

; 17. Oferta: Regalo en compra de Google Pixel
(defrule regalo-google-pixel
  (item-orden (id-orden ?ido) (modelo "Pixel 9"))
=>
  (printout t "[Oferta " ?ido "]: ¡Recibe un Google Nest Mini de REGALO con tu Pixel 9!" crlf)
)

; 18. Oferta: Bundle Computadora + Accesorio
(defrule oferta-bundle-computador
  (item-orden (id-orden ?ido) (modelo ?m1))
  (producto (tipo computador) (modelo ?m1))
  (item-orden (id-orden ?ido) (modelo ?m2))
  (producto (tipo accesorio) (modelo ?m2))
=>
  (printout t "[Oferta " ?ido "]: 10% de descuento en " ?m2 " por comprarlo con " ?m1 "." crlf)
)

; 19. Regla de Bienvenida (si es cliente nuevo)
; (Asumimos que un cliente nuevo se marca o se detecta de otra forma)
(defrule bienvenida-cliente-nuevo
  (orden-compra (id-orden ?ido) (id-cliente 1) (status activa)) ; Asumimos que el cliente 1 es nuevo
  (cliente (id-cliente 1))
=>
  (printout t "[Oferta " ?ido "]: ¡10% de descuento de bienvenida para Juan Perez!" crlf)
)

; 20. Regla para imprimir vales (si se generó uno)
(defrule imprimir-vale
  ?v <- (vale-generado (id-orden ?ido) (monto ?m))
=>
  (printout t "[Vale Generado]: Imprimiendo vale de $" ?m " para la orden " ?ido "." crlf)
  (retract ?v) ; Retrae el vale para no imprimirlo de nuevo
)