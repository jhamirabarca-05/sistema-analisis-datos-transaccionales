package com.analisis.service;

import com.analisis.model.ResultadoValidacion;
import com.analisis.model.Transaccion;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.time.format.ResolverStyle;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

/**
 * Aplica reglas de negocio e integridad de datos sobre las transacciones:
 * - Campos críticos no nulos/vacíos
 * - Detección de IDs duplicados (Set)
 * - Validación estricta de fechas (uuuu-MM-dd)
 * - Validación de montos y cantidades positivas
 * - Detección de outliers estadísticos mediante rango intercuartílico (IQR)
 */
public class ValidadorTransacciones {

    private static final DateTimeFormatter DATE_FORMATTER =
            DateTimeFormatter.ofPattern("uuuu-MM-dd").withResolverStyle(ResolverStyle.STRICT);

    public ResultadoValidacion validar(List<Transaccion> transacciones) {
        ResultadoValidacion resultado = new ResultadoValidacion();
        Set<String> idsVistos = new HashSet<>();

        double umbralOutlier = calcularUmbralSuperiorIQR(transacciones);

        for (Transaccion tx : transacciones) {
            String motivo = evaluarReglas(tx, idsVistos, umbralOutlier);
            if (motivo == null) {
                idsVistos.add(tx.getIdTransaccion());
                resultado.agregarValida(tx);
            } else {
                resultado.agregarRechazada(tx, motivo);
            }
        }
        return resultado;
    }

    private String evaluarReglas(Transaccion tx, Set<String> idsVistos, double umbralOutlier) {
        if (esVacio(tx.getIdTransaccion()) || esVacio(tx.getFechaTransaccion())
                || esVacio(tx.getIdCliente()) || esVacio(tx.getNombreCliente())
                || esVacio(tx.getIdProducto()) || esVacio(tx.getProducto())) {
            return "Campo critico nulo o vacio";
        }

        if (idsVistos.contains(tx.getIdTransaccion())) {
            return "ID de transaccion duplicado";
        }

        if (!esFechaValida(tx.getFechaTransaccion())) {
            return "Fecha invalida o mal formateada";
        }

        Integer cantidad = parsearEntero(tx.getCantidadRaw());
        Double precio = parsearDouble(tx.getPrecioUnitarioRaw());
        Double monto = parsearDouble(tx.getMontoTotalRaw());

        if (cantidad == null || cantidad <= 0 || precio == null || precio <= 0) {
            return "Cantidad o precio unitario invalido";
        }

        if (monto == null || monto <= 0) {
            return "Monto negativo o cero";
        }

        if (umbralOutlier > 0 && monto > umbralOutlier) {
            return "Monto atipico (Outlier estadistico)";
        }

        return null;
    }

    /**
     * Calcula el límite superior usando Q3 + 8.0 * IQR sobre montos positivos
     * para detectar anomalías extremas sin generar falsos positivos en ventas
     * legítimas de hardware de alto valor (ej. múltiples laptops).
     */
    private double calcularUmbralSuperiorIQR(List<Transaccion> transacciones) {
        List<Double> montos = new ArrayList<>();
        for (Transaccion tx : transacciones) {
            Double m = parsearDouble(tx.getMontoTotalRaw());
            if (m != null && m > 0) {
                montos.add(m);
            }
        }
        if (montos.size() < 4) {
            return Double.MAX_VALUE;
        }
        Collections.sort(montos);
        double q1 = montos.get(montos.size() / 4);
        double q3 = montos.get((3 * montos.size()) / 4);
        double iqr = q3 - q1;
        return q3 + (8.0 * iqr);
    }

    private boolean esFechaValida(String fecha) {
        try {
            LocalDate.parse(fecha, DATE_FORMATTER);
            return true;
        } catch (DateTimeParseException e) {
            return false;
        }
    }

    private boolean esVacio(String s) {
        return s == null || s.trim().isEmpty();
    }

    private Integer parsearEntero(String s) {
        try {
            return Integer.parseInt(s.trim());
        } catch (Exception e) {
            return null;
        }
    }

    private Double parsearDouble(String s) {
        try {
            return Double.parseDouble(s.trim());
        } catch (Exception e) {
            return null;
        }
    }
}
