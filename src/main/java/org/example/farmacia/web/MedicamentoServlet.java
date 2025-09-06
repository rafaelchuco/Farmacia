package org.example.farmacia.web;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import java.util.Map;
import java.util.Optional;

import org.example.farmacia.dao.MedicamentoDAO;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet(name = "MedicamentoServlet", urlPatterns = "/meds")
public class MedicamentoServlet extends HttpServlet {
    private final MedicamentoDAO dao = new MedicamentoDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String mode = Optional.ofNullable(req.getParameter("mode")).orElse("stmt"); // stmt | prep | call
        Integer espec = parseInt(req.getParameter("espec"));
        Integer tipo  = parseInt(req.getParameter("tipo"));

        try {
            // combos
            req.setAttribute("especialidades", dao.listarEspecialidades());
            req.setAttribute("tipos", dao.listarTipos());

            List<Map<String, Object>> meds;
            switch (mode) {
                case "prep" -> meds = dao.filtrar(espec, tipo);
                case "call" -> meds = dao.filtrarConSP(espec, tipo);
                default      -> meds = dao.listarTodos();
            }
            req.setAttribute("meds", meds);
            req.setAttribute("mode", mode);
            req.getRequestDispatcher("/medicamentos.jsp").forward(req, resp);
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }

    private Integer parseInt(String s) {
        try { return (s == null || s.isBlank()) ? null : Integer.parseInt(s); }
        catch (Exception e) { return null; }
    }
}
