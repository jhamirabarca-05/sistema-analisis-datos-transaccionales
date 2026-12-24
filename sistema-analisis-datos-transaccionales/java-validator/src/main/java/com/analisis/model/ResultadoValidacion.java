package com.analisis.model;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * Encapsula el resultado del proceso de validación: registros válidos,
 * registros rechazados con su motivo y conteo resumido por tipo de anomalía.
 */
public class ResultadoValidacion {

    public static class RegistroRechazado {
        private final Transaccion transaccion;
        private final String motivoRechazo;

        public RegistroRechazado(Transaccion transaccion, String motivoRechazo) {
            this.transaccion = transaccion;
            this.motivoRechazo = motivoRechazo;
        }

        public Transaccion getTransaccion() {
            return transaccion;
        }

        public String getMotivoRechazo() {
            return motivoRechazo;
        }
    }

    private final List<Transaccion> validas = new ArrayList<>();
    private final List<RegistroRechazado> rechazadas = new ArrayList<>();
    private final Map<String, Integer> conteoPorMotivo = new LinkedHashMap<>();

    public void agregarValida(Transaccion tx) {
        validas.add(tx);
    }

    public void agregarRechazada(Transaccion tx, String motivo) {
        rechazadas.add(new RegistroRechazado(tx, motivo));
        conteoPorMotivo.merge(motivo, 1, Integer::sum);
    }

    public List<Transaccion> getValidas() {
        return validas;
    }

    public List<RegistroRechazado> getRechazadas() {
        return rechazadas;
    }

    public Map<String, Integer> getConteoPorMotivo() {
        return conteoPorMotivo;
    }

    public int getTotalProcesadas() {
        return validas.size() + rechazadas.size();
    }
}
