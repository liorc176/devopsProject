<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="false" %>
<%@ page import="java.util.LinkedHashMap, java.util.Map, java.util.regex.Pattern" %>
<%!
    private static final Pattern NAME_PATTERN =
        Pattern.compile("^[a-zA-Z\\u05D0-\\u05EA][a-zA-Z\\u05D0-\\u05EA\\s'-]*$");
    private static final Pattern EMAIL_PATTERN =
        Pattern.compile("^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$");

    private static String escapeHtml(String value) {
        if (value == null) {
            return "";
        }
        return value.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;");
    }
%>
<%
    request.setCharacterEncoding("UTF-8");

    String rawName = request.getParameter("name");
    String rawEmail = request.getParameter("email");
    String rawAge = request.getParameter("age");
    String rawTerms = request.getParameter("terms");
    boolean about = request.getParameter("about") != null;

    boolean submitted = "1".equals(request.getParameter("submitted"))
                        || rawName != null
                        || rawEmail != null
                        || rawAge != null
                        || rawTerms != null;

    String name = rawName == null ? "" : rawName.trim();
    String email = rawEmail == null ? "" : rawEmail.trim();
    String age = rawAge == null ? "" : rawAge.trim();
    boolean agreed = "1".equals(rawTerms) || "on".equals(rawTerms);

    Map<String, String> fieldErrors = new LinkedHashMap<String, String>();
    String message = "";
    String status = "idle";
    int parsedAge = -1;
    boolean hasAge = !age.isEmpty();

    if (submitted) {
        // Name validation
        if (name.isEmpty()) {
            fieldErrors.put("name", "Name is required.");
        } else if (name.length() < 2) {
            fieldErrors.put("name", "Name must be at least 2 characters.");
        } else if (name.length() > 25) {
            fieldErrors.put("name", "Name must be at most 25 characters.");
        } else if (!NAME_PATTERN.matcher(name).matches()) {
            fieldErrors.put("name", "Name can contain only letters, spaces, hyphens, or apostrophes.");
        }

        // Email validation
        if (email.isEmpty()) {
            fieldErrors.put("email", "Email is required.");
        } else if (email.length() > 100 || !EMAIL_PATTERN.matcher(email).matches()) {
            fieldErrors.put("email", "Please enter a valid email address.");
        }

        // Optional age validation (checked only when provided)
        if (hasAge) {
            try {
                parsedAge = Integer.parseInt(age);
                if (parsedAge < 16 || parsedAge > 120) {
                    fieldErrors.put("age", "Age must be between 16 and 120.");
                }
            } catch (NumberFormatException e) {
                fieldErrors.put("age", "Age must be a whole number.");
            }
        }

        // Confirmation checkbox validation
        if (!agreed) {
            fieldErrors.put("terms", "You must confirm your details before submitting.");
        }

        if (fieldErrors.isEmpty()) {
            status = "success";
            message = "Hello, " + name + "!";
        } else {
            status = "error";
            message = "Error: please fix " + fieldErrors.size()
                    + (fieldErrors.size() == 1 ? " issue below." : " issues below.");
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>HIT DevOps Project</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background: #f4f6f9;
            color: #222;
            margin: 0;
            padding: 32px 16px;
        }
        .container {
            max-width: 480px;
            margin: 0 auto;
            background: #fff;
            padding: 24px 28px;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0, 0, 0, 0.08);
        }
        h1 { margin-top: 0; font-size: 24px; }
        .field { margin-bottom: 14px; }
        label { display: block; font-weight: bold; margin-bottom: 4px; font-size: 14px; }
        input[type="text"] {
            width: 100%;
            box-sizing: border-box;
            padding: 9px 10px;
            border: 1px solid #cbd5e1;
            border-radius: 6px;
            font-size: 14px;
        }
        .checkbox-row { display: flex; align-items: center; gap: 8px; margin-bottom: 16px; }
        .checkbox-row label { margin: 0; font-weight: normal; }
        button {
            padding: 10px 18px;
            background: #2563eb;
            color: #fff;
            border: none;
            border-radius: 6px;
            cursor: pointer;
            font-size: 14px;
        }
        button:hover { background: #1d4ed8; }
        .msg { font-weight: bold; margin: 16px 0 8px; }
        .msg.success { color: #166534; }
        .msg.error { color: #991b1b; }
        .card { padding: 12px 14px; border-radius: 6px; margin-top: 10px; font-size: 14px; }
        .card.success { background: #dcfce7; border: 1px solid #86efac; color: #14532d; }
        .card.error { background: #fee2e2; border: 1px solid #fca5a5; color: #7f1d1d; }
        .card ul { margin: 6px 0 0 18px; padding: 0; }
        .links { margin-top: 20px; display: flex; gap: 16px; font-size: 14px; }
        .links a { color: #2563eb; text-decoration: none; }
        .links a:hover { text-decoration: underline; }
        #aboutText { margin-top: 14px; padding: 10px 12px; background: #eff6ff; border-radius: 6px; font-size: 14px; }
    </style>
</head>
<body>
<div class="container">
    <h1 id="title">HIT DevOps Project</h1>

    <form id="userForm" action="index.jsp" method="get" novalidate>
        <input type="hidden" name="submitted" value="1">

        <div class="field">
            <label for="name">Name *</label>
            <input type="text" id="name" name="name" placeholder="Enter your name" value="<%= escapeHtml(name) %>">
        </div>

        <div class="field">
            <label for="email">Email *</label>
            <input type="text" id="email" name="email" placeholder="name@example.com" value="<%= escapeHtml(email) %>">
        </div>

        <div class="field">
            <label for="age">Age (optional, 16-120)</label>
            <input type="text" id="age" name="age" placeholder="Enter your age" value="<%= escapeHtml(age) %>">
        </div>

        <div class="checkbox-row">
            <input type="checkbox" id="terms" name="terms" value="1" <%= agreed ? "checked" : "" %>>
            <label for="terms">I confirm my details are correct *</label>
        </div>

        <button type="submit" id="submitBtn">Say Hello!!!</button>
    </form>

    <p id="message" class="msg <%= status %>" data-status="<%= status %>"><%= escapeHtml(message) %></p>

    <% if ("success".equals(status)) { %>
        <div id="resultCard" class="card success" data-status="success">
            <strong id="statusLabel">SUCCESS</strong>
            <p>Name: <span id="resName"><%= escapeHtml(name) %></span></p>
            <p>Email: <span id="resEmail"><%= escapeHtml(email) %></span></p>
            <p>Age: <span id="resAge"><%= hasAge ? String.valueOf(parsedAge) : "Not provided" %></span></p>
        </div>
    <% } else if ("error".equals(status)) { %>
        <div id="errorBox" class="card error" data-status="error">
            <strong id="statusLabel">ERROR (<span id="errorCount"><%= fieldErrors.size() %></span>)</strong>
            <ul id="errorList">
                <% for (Map.Entry<String, String> entry : fieldErrors.entrySet()) { %>
                    <li id="err-<%= entry.getKey() %>"><%= escapeHtml(entry.getValue()) %></li>
                <% } %>
            </ul>
        </div>
    <% } %>

    <div class="links">
        <a id="aboutLink" href="index.jsp?about=1">About</a>
        <a id="resetLink" href="index.jsp">Reset</a>
        <a id="HIT" href="https://www.hit.ac.il/">HIT</a>
    </div>

    <% if (about) { %>
        <p id="aboutText">Built by our team for the DevOps course.</p>
    <% } %>
</div>
</body>
</html>