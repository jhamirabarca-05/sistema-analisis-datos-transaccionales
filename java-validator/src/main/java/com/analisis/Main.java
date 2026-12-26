package com.analisis;

import com.analisis.model.ResultadoValidacion;
import com.analisis.model.Transaccion;
import com.analisis.service.CsvReaderService;
import com.analisis.service.ValidadorTransacciones;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.List;
import java.util.Map;

/**
 * Punto de entrada del validador de integridad y consistencia transaccional.
 */
public class Main {

    public static void main(String[] args) {
        Path baseDir = resolverDirectorioBase();
        Path inputCsv = baseDir.resolve("data").resolve("raw").resolve("transacciones_raw.csv");
        Path outputClean = baseDir.resolve("data").resolve("processed").resolve("transacciones_limpias.csv");
        Path outputAnomalies = baseDir.resolve("data").resolve("processed").resolve("reporte_anomalias.csv");

        CsvReaderService csvService = new CsvReaderService();
        ValidadorTransacciones validador = new ValidadorTransacciones();

        try {
            System.out.println("=== VALIDADOR DE DATOS TRANSACCIONALES ===");
            System.out.println("Leyendo archivo: " + inputCsv.toAbsolutePath());

            List<Transaccion> transacciones = csvService.leerTransacciones(inputCsv);
            ResultadoValidacion resultado = validador.validar(transacciones);

            csvService.escribirTransaccionesLimpias(outputClean, resultado.getValidas());
            csvService.escribirReporteAnomalias(outputAnomalies, resultado.getRechazadas());

            System.out.println("\n--- Resumen de Validacion ---");
            System.out.println("Total registros procesados : " + resultado.getTotalProcesadas());
            System.out.println("Registros validos          : " + resultado.getValidas().size());
            System.out.println("Registros rechazados       : " + resultado.getRechazadas().size());

            System.out.println("\n--- Desglose de Anomalias ---");
            for (Map.Entry<String, Integer> entry : resultado.getConteoPorMotivo().entrySet()) {
                System.out.printf("  - %-38s : %d%n", entry.getKey(), entry.getValue());
            }

            System.out.println("\nArchivos generados:");
            System.out.println("  1) " + outputClean.toAbsolutePath());
            System.out.println("  2) " + outputAnomalies.toAbsolutePath());

        } catch (IOException e) {
            System.err.println("Error al procesar los archivos CSV: " + e.getMessage());
            System.exit(1);
        }
    }

    private static Path resolverDirectorioBase() {
        Path actual = Paths.get("").toAbsolutePath();
        if (Files.exists(actual.resolve("data").resolve("raw"))) {
            return actual;
        }
        if (actual.getParent() != null && Files.exists(actual.getParent().resolve("data").resolve("raw"))) {
            return actual.getParent();
        }
        return actual;
    }
}
