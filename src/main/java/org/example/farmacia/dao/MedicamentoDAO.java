package org.example.farmacia.dao;

import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Types;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import org.example.farmacia.db.DB;

public class MedicamentoDAO {

    private List<Map<String, Object>> map(ResultSet rs) throws SQLException {
        List<Map<String, Object>> out = new ArrayList<>();
        while (rs.next()) {
            Map<String, Object> row = new LinkedHashMap<>();
            row.put("CodMedicamento", rs.getInt("CodMedicamento"));
            row.put("descripcionMed", rs.getString("descripcionMed"));
            row.put("Presentacion", rs.getString("Presentacion"));
            row.put("Marca", rs.getString("Marca"));
            row.put("stock", rs.getInt("stock"));
            row.put("precioVentaUni", rs.getBigDecimal("precioVentaUni"));
            row.put("CodTipoMed", rs.getInt("CodTipoMed"));
            row.put("CodEspec", rs.getInt("CodEspec"));
            out.add(row);
        }
        return out;
    }

    /** 1) Statement: listado total */
    public List<Map<String, Object>> listarTodos() throws SQLException {
        String sql = """
            SELECT CodMedicamento, descripcionMed, Presentacion, Marca, stock,
                   precioVentaUni, CodTipoMed, CodEspec
            FROM Medicamento
            ORDER BY descripcionMed
        """;
        try (Connection con = DB.getConnection();
             Statement st = con.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            return map(rs);
        }
    }

    /** 2) PreparedStatement: filtros por especialidad y/o tipo */
    public List<Map<String, Object>> filtrar(Integer codEspec, Integer codTipo) throws SQLException {
        StringBuilder sb = new StringBuilder("""
            SELECT CodMedicamento, descripcionMed, Presentacion, Marca, stock,
                   precioVentaUni, CodTipoMed, CodEspec
            FROM Medicamento WHERE 1=1
        """);
        List<Object> params = new ArrayList<>();
        if (codEspec != null && codEspec > 0) { sb.append(" AND CodEspec = ?"); params.add(codEspec); }
        if (codTipo  != null && codTipo  > 0) { sb.append(" AND CodTipoMed = ?"); params.add(codTipo); }
        sb.append(" ORDER BY descripcionMed");

        try (Connection con = DB.getConnection();
             PreparedStatement ps = con.prepareStatement(sb.toString())) {
            for (int i = 0; i < params.size(); i++) ps.setObject(i + 1, params.get(i));
            try (ResultSet rs = ps.executeQuery()) { return map(rs); }
        }
    }

    /** 3) CallableStatement: mismo filtro pero con SP */
    public List<Map<String, Object>> filtrarConSP(Integer codEspec, Integer codTipo) throws SQLException {
        String call = "{CALL sp_filtrar_medicamentos(?, ?)}";
        try (Connection con = DB.getConnection();
             CallableStatement cs = con.prepareCall(call)) {
            if (codEspec == null || codEspec == 0) cs.setNull(1, Types.INTEGER); else cs.setInt(1, codEspec);
            if (codTipo  == null || codTipo  == 0) cs.setNull(2, Types.INTEGER); else cs.setInt(2, codTipo);
            try (ResultSet rs = cs.executeQuery()) { return map(rs); }
        }
    }

    // Catálogos para combos:
    public List<Map<String, Object>> listarEspecialidades() throws SQLException {
        String sql = "SELECT CodEspec, descripcionEsp FROM Especialidad ORDER BY descripcionEsp";
        try (Connection con = DB.getConnection();
             Statement st = con.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            List<Map<String, Object>> out = new ArrayList<>();
            while (rs.next()) {
                Map<String, Object> m = new LinkedHashMap<>();
                m.put("CodEspec", rs.getInt(1));
                m.put("descripcionEsp", rs.getString(2));
                out.add(m);
            }
            return out;
        }
    }

    public List<Map<String, Object>> listarTipos() throws SQLException {
        String sql = "SELECT CodTipoMed, descripcion FROM TipoMedic ORDER BY descripcion";
        try (Connection con = DB.getConnection();
             Statement st = con.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            List<Map<String, Object>> out = new ArrayList<>();
            while (rs.next()) {
                Map<String, Object> m = new LinkedHashMap<>();
                m.put("CodTipoMed", rs.getInt(1));
                m.put("descripcion", rs.getString(2));
                out.add(m);
            }
            return out;
        }
    }
}
