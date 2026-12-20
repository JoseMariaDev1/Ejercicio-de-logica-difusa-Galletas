;;; =====================================================================
;;; Galletas de la abuela Maria - Control difuso de un horno
;;; Implementado en FuzzyCLIPS 6.10d
;;; =====================================================================

;;; ----- Variables difusas (deftemplate) -----

(deftemplate indice_cromatico
  0 10 puntos
  ((un_poco_crudas (0 1) (4 1) (6 0.5) (7 0))
   (medio_hechas   (3 0) (5 1) (6 1) (8 0))
   (doraditas      (5 0) (7 1) (10 1))))

(deftemplate temperatura_horno
  150 250 grados_C
  ((baja  (150 0) (160 1) (180 1) (190 0))
   (media (170 0) (190 1) (210 1) (230 0))
   (alta  (210 0) (220 1) (240 1) (250 0))))

;;; ----- Base de hechos -----
;;; Indice cromatico = 6 (singleton en FuzzyCLIPS: tres puntos (6 0) (6 1) (6 0))

(deffacts hechos_iniciales
  (indice_cromatico (6 0) (6 1) (6 0)))

;;; ----- Base de conocimientos (reglas difusas) -----

;; a) Si las galletas estan un poco crudas, entonces la temperatura debe ser media.
(defrule regla_a
  (indice_cromatico un_poco_crudas)
  =>
  (assert (temperatura_horno media)))

;; b) Si las galletas estan medio hechas, entonces la temperatura debe ser alta.
(defrule regla_b
  (indice_cromatico medio_hechas)
  =>
  (assert (temperatura_horno alta)))

;; c) Si las galletas estan doraditas, entonces la temperatura debe ser baja.
(defrule regla_c
  (indice_cromatico doraditas)
  =>
  (assert (temperatura_horno baja)))

;;; ----- Desdifusificacion y salida por pantalla -----
;;; Salience -1 para ejecutar tras disparar las tres reglas y agregar sus salidas.

(defrule obtener_temperatura
  (declare (salience -1))
  ?t <- (temperatura_horno ?)
  =>
  (printout t crlf "=== RESULTADOS EN FUZZYCLIPS ===" crlf)
  (printout t "Conjunto difuso agregado (temperatura_horno):" crlf)
  (plot-fuzzy-value t "*" 150 250 ?t)
  (printout t "Media de los maximos (maximum-defuzzify): " (maximum-defuzzify ?t) " C" crlf)
  (printout t "Centro de gravedad   (moment-defuzzify):  " (moment-defuzzify ?t) " C" crlf)
  (printout t "================================" crlf crlf))
