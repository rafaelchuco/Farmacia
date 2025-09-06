<%@ page import="java.util.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <title>Medicamentos</title>
  <style>
    table { border: 1px solid black; }
    td, th { border: 1px solid black; padding: 5px; }
  </style>
</head>
<body>
  <h2>Medicamentos (<%= request.getAttribute("mode") %>)</h2>

  <form method="get" action="meds">
    <input type="hidden" name="mode" value="<%= request.getAttribute("mode") %>">

    Especialidad:
    <select name="espec">
      <option value="0">-- todas --</option>
      <%
        List<Map<String,Object>> especialidades =
          (List<Map<String,Object>>) request.getAttribute("especialidades");
        if (especialidades != null)
          for (Map<String,Object> e : especialidades) {
      %>
        <option value="<%= e.get("CodEspec") %>"><%= e.get("descripcionEsp") %></option>
      <% } %>
    </select>

    Tipo:
    <select name="tipo">
      <option value="0">-- todos --</option>
      <%
        List<Map<String,Object>> tipos =
          (List<Map<String,Object>>) request.getAttribute("tipos");
        if (tipos != null)
          for (Map<String,Object> t : tipos) {
      %>
        <option value="<%= t.get("CodTipoMed") %>"><%= t.get("descripcion") %></option>
      <% } %>
    </select>

    <button type="submit">Filtrar</button>
  </form>

  <p>
    Cambiar modo:
    <a href="meds?mode=stmt">Statement</a> |
    <a href="meds?mode=prep">Prepared</a> |
    <a href="meds?mode=call">Callable (SP)</a>
  </p>

  <table>
    <tr>
      <th>ID</th><th>Descripción</th><th>Presentación</th><th>Marca</th>
      <th>Stock</th><th>Precio</th><th>Tipo</th><th>Espec</th>
    </tr>
    <%
      List<Map<String,Object>> meds =
        (List<Map<String,Object>>) request.getAttribute("meds");
      if (meds != null)
        for (Map<String,Object> m : meds) {
    %>
      <tr>
        <td><%= m.get("CodMedicamento") %></td>
        <td><%= m.get("descripcionMed") %></td>
        <td><%= m.get("Presentacion") %></td>
        <td><%= m.get("Marca") %></td>
        <td><%= m.get("stock") %></td>
        <td><%= m.get("precioVentaUni") %></td>
        <td><%= m.get("CodTipoMed") %></td>
        <td><%= m.get("CodEspec") %></td>
      </tr>
    <% } %>
  </table>

  <p><a href="index.jsp">&laquo; Volver</a></p>
</body>
</html>
