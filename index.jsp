<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%
    String name = request.getParameter("name");
    boolean about = request.getParameter("about") != null;
    String message = "";

    if (name != null) {
        name = name.trim();
        if (name.isEmpty()) {
            message = "Error: please enter a name";
        } else {
            // Escape HTML so user input cannot inject code into the page
            name = name.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;");
            message = "Hello, " + name + "!";
        }
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>HIT DevOps Project</title>
</head>
<body>
    <h1 id="title">HIT DevOps Project</h1>

    <form action="index.jsp" method="get">
        <input type="text" id="name" name="name" placeholder="Enter your name">
        <button type="submit" id="submitBtn">Say Hello!!!</button>
    </form>

    <p id="message"><%= message %></p>

    <a id="aboutLink" href="index.jsp?about=1">About</a>
    <a id="HIT" href="https://www.hit.ac.il/">HIT</a>
    <% if (about) { %>
        <p id="aboutText">Built by our team for the DevOps course.</p>
    <% } %>
</body>
</html>