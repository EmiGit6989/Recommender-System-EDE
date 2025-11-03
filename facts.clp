;; ----------------------------------------------------
;; --- 2. HECHOS INICIALES (Inventario, Clientes, Tarjetas)
;; ----------------------------------------------------

(deffacts inventario-inicial
  ;; Smartphones
  (producto (tipo smartphone) (marca apple) (modelo "iPhone16") (precio 27000.0) (stock 50))
  (producto (tipo smartphone) (marca samsung) (modelo "Samsung Note 21") (precio 22000.0) (stock 30))
  (producto (tipo smartphone) (marca google) (modelo "Pixel 9") (precio 19000.0) (stock 25))
  (producto (tipo smartphone) (marca motorola) (modelo "Moto Edge 50 neo") (precio 7500.0) (stock 10))

  ;; Computadoras
  (producto (tipo computador) (marca apple) (modelo "MacBook Air") (precio 30000.0) (stock 20))
  (producto (tipo computador) (marca "Hewlett Packard") (modelo "Victus 15") (precio 25000.0) (stock 30))
  (producto (tipo computador) (marca lenovo) (modelo "Ideapad 3") (precio 17000.0) (stock 15))

  ;; Accesorios
  (producto (tipo accesorio) (marca generica) (modelo "Funda iPhone16") (precio 500.0) (stock 100))
  (producto (tipo accesorio) (marca generica) (modelo "Mica iPhone16") (precio 300.0) (stock 100))
  (producto (tipo accesorio) (marca apple) (modelo "AirPods Pro") (precio 4500.0) (stock 80))
  (producto (tipo accesorio) (marca motorola) (modelo "moto buds bose") (precio 1500.0) (stock 30))

  ;; Tarjetas
  (tarjeta (id-tarjeta 10) (banco banamex) (grupo MASTERCARD) (tipo oro))
  (tarjeta (id-tarjeta 20) (banco liverpool) (grupo VISA) (tipo clasica))
  (tarjeta (id-tarjeta 30) (banco bbva) (grupo VISA) (tipo oro))
  (tarjeta (id-tarjeta 40) (banco "Mercado pago") (grupo VISA) (tipo clasica))

  ;; Clientes
  (cliente (id-cliente 1) (nombre "Juan Perez"))
  (cliente (id-cliente 2) (nombre "Sofia Equihua"))
  (cliente (id-cliente 3) (nombre "Emiliano Diaz"))
)