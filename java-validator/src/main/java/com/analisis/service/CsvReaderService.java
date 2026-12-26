package com.analisis.service;

import com.analisis.model.ResultadoValidacion;
import com.analisis.model.Transaccion;

import java.io.BufferedReader;
import java.io.BufferedWriter;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;

/**
 * Servicio encargado de la lectura del CSV crudo y escritura de los CSV procesados.
 */
public class CsvReaderService {

    private static final String HEADER =
            "id_transaccion,fecha_transaccion,id_cliente,nombre_cliente," +
            "id_sucursal,sucursal,id_producto,producto,categoria," +
            "cantidad,precio_unitario,monto_total,metodo_pago,estado";

    public List<Transaccion> leerTransacciones(Path rutaCsv) throws IOException {
        List<Transaccion> lista = new ArrayList<>();

        try (BufferedReader br = Files.newBufferedReader(rutaCsv, StandardCharsets.UTF_8)) {
            String linea = br.readLine(); // Omitir cabecera
            if (linea == null) {
                return lista;
            }

            while ((linea = br.readLine()) != null) {
                if (linea.trim().isEmpty()) {
                    continue;
                }
                String[] cols = linea.split(",", -1);
                if (cols.length < 14) {
                    continue;
                }
                Transaccion tx = new Transaccion(
                        cols[0].trim(),
                        cols[1].trim(),
                        cols[2].trim(),
                        cols[3].trim(),
                        cols[4].trim(),
                        cols[5].trim(),
                        cols[6].trim(),
                        cols[7].trim(),
                        cols[8].trim(),
                        cols[9].trim(),
                        cols[10].trim(),
                        cols[11].trim(),
                        cols[12].trim(),
                        cols[13].trim()
                );
                lista.add(tx);
            }
        }
        return lista;
    }

    public void escribirTransaccionesLimpias(Path rutaSalida, List<Transaccion> validas) throws IOException {
        Files.createDirectories(rutaSalida.getParent());
        try (BufferedWriter bw = Files.newBufferedWriter(rutaSalida, StandardCharsets.UTF_8)) {
            bw.write(HEADER);
            bw.newLine();
            for (Transaccion tx : validas) {
                bw.write(tx.toCsvRow());
                bw.newLine();
            }
        }
    }

    public void escribirReporteAnomalias(Path rutaSalida, List<ResultadoValidacion.RegistroRechazado> rechazadas)
            throws IOException {
        Files.createDirectories(rutaSalida.getParent());
        try (BufferedWriter bw = Files.newBufferedWriter(rutaSalida, StandardCharsets.UTF_8)) {
            bw.write(HEADER + ",motivo_rechazo");
            bw.newLine();
            for (ResultadoValidacion.RegistroRechazado item : rechazadas) {
                bw.write(item.getTransaccion().toCsvRow() + "," + item.getMotivoRechazo());
                bw.newLine();
            }
        }
    }
}
