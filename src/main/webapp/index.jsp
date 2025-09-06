<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>Farmacia</title></head>
<body>
  <h2>Farmacia – JSP + JDBC</h2>
  <ul>
    <li><a href="meds?mode=stmt">Listado (Statement)</a></li>
    <li><a href="meds?mode=prep">Filtros (PreparedStatement)</a></li>
    <li><a href="meds?mode=call">Filtros (CallableStatement con SP)</a></li>
  </ul>
</body>
</html>