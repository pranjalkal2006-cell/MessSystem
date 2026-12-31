
<%@ page import="java.io.File" %>

<html>
<body>
<h2>Image Upload Check</h2>

<%
String path = application.getRealPath("/images");
out.println("<p>Images folder path: " + path + "</p>");

File folder = new File(path);
File[] files = folder.listFiles();

if (files != null) {
    for (int i = 0; i < files.length; i++) {
        out.println(files[i].getName() + "<br>");
    }
} else {
    out.println("Images folder not found.");
}
%>

</body>
</html>
