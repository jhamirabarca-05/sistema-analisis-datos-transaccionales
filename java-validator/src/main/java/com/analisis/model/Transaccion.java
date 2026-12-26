package com.analisis.model;

/**
 * Representa una transacción comercial/financiera leída desde el dataset CSV.
 */
public class Transaccion {
    private String idTransaccion;
    private String fechaTransaccion;
    private String idCliente;
    private String nombreCliente;
    private String idSucursal;
    private String sucursal;
    private String idProducto;
    private String producto;
    private String categoria;
    private String cantidadRaw;
    private String precioUnitarioRaw;
    private String montoTotalRaw;
    private String metodoPago;
    private String estado;

    public Transaccion() {
    }

    public Transaccion(String idTransaccion, String fechaTransaccion, String idCliente,
                       String nombreCliente, String idSucursal, String sucursal,
                       String idProducto, String producto, String categoria,
                       String cantidadRaw, String precioUnitarioRaw, String montoTotalRaw,
                       String metodoPago, String estado) {
        this.idTransaccion = idTransaccion;
        this.fechaTransaccion = fechaTransaccion;
        this.idCliente = idCliente;
        this.nombreCliente = nombreCliente;
        this.idSucursal = idSucursal;
        this.sucursal = sucursal;
        this.idProducto = idProducto;
        this.producto = producto;
        this.categoria = categoria;
        this.cantidadRaw = cantidadRaw;
        this.precioUnitarioRaw = precioUnitarioRaw;
        this.montoTotalRaw = montoTotalRaw;
        this.metodoPago = metodoPago;
        this.estado = estado;
    }

    public String getIdTransaccion() { return idTransaccion; }
    public void setIdTransaccion(String idTransaccion) { this.idTransaccion = idTransaccion; }

    public String getFechaTransaccion() { return fechaTransaccion; }
    public void setFechaTransaccion(String fechaTransaccion) { this.fechaTransaccion = fechaTransaccion; }

    public String getIdCliente() { return idCliente; }
    public void setIdCliente(String idCliente) { this.idCliente = idCliente; }

    public String getNombreCliente() { return nombreCliente; }
    public void setNombreCliente(String nombreCliente) { this.nombreCliente = nombreCliente; }

    public String getIdSucursal() { return idSucursal; }
    public void setIdSucursal(String idSucursal) { this.idSucursal = idSucursal; }

    public String getSucursal() { return sucursal; }
    public void setSucursal(String sucursal) { this.sucursal = sucursal; }

    public String getIdProducto() { return idProducto; }
    public void setIdProducto(String idProducto) { this.idProducto = idProducto; }

    public String getProducto() { return producto; }
    public void setProducto(String producto) { this.producto = producto; }

    public String getCategoria() { return categoria; }
    public void setCategoria(String categoria) { this.categoria = categoria; }

    public String getCantidadRaw() { return cantidadRaw; }
    public void setCantidadRaw(String cantidadRaw) { this.cantidadRaw = cantidadRaw; }

    public String getPrecioUnitarioRaw() { return precioUnitarioRaw; }
    public void setPrecioUnitarioRaw(String precioUnitarioRaw) { this.precioUnitarioRaw = precioUnitarioRaw; }

    public String getMontoTotalRaw() { return montoTotalRaw; }
    public void setMontoTotalRaw(String montoTotalRaw) { this.montoTotalRaw = montoTotalRaw; }

    public String getMetodoPago() { return metodoPago; }
    public void setMetodoPago(String metodoPago) { this.metodoPago = metodoPago; }

    public String getEstado() { return estado; }
    public void setEstado(String estado) { this.estado = estado; }

    public String toCsvRow() {
        return String.join(",",
                safe(idTransaccion),
                safe(fechaTransaccion),
                safe(idCliente),
                safe(nombreCliente),
                safe(idSucursal),
                safe(sucursal),
                safe(idProducto),
                safe(producto),
                safe(categoria),
                safe(cantidadRaw),
                safe(precioUnitarioRaw),
                safe(montoTotalRaw),
                safe(metodoPago),
                safe(estado)
        );
    }

    private String safe(String value) {
        if (value == null) return "";
        if (value.contains(",") || value.contains("\"")) {
            return "\"" + value.replace("\"", "\"\"") + "\"";
        }
        return value;
    }
}
