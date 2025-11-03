;; Carga de templates de usuarios, tarejtas, pcomputadoras, etc. 
(clear)
(load "market/templates.clp")

;; Carga de hechos, datos para trabajar
(load "market/facts.clp")

;; Carga de reglas, reglas de tarea, y 20 reglas mias  
(load "market/rules.clp")
(reset)

;; Muestra de hechos registrados   
(facts)

(run)



