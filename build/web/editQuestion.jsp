<%--
    Document   : editQuestion
    Created on : 24-Sept-2025, 11:40:15 am
    Author     : DEL
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*,Utils.DBUtil" %>
<%
    // Admin Role Check
    String roleCheck = (String) session.getAttribute("role");
    if (roleCheck == null || !"admin".equalsIgnoreCase(roleCheck)) {
        response.sendRedirect("index.jsp"); 
        return;
    }
    
    // --- Database Fetch Logic ---
    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;
    int questionId = 0;
    int examId = 0;
    String examTitle = "Loading Exam...";
    
    String idParam = request.getParameter("id");
    String examIdParam = request.getParameter("exam_id");

    if (idParam != null && examIdParam != null) {
        try {
            questionId = Integer.parseInt(idParam);
            examId = Integer.parseInt(examIdParam);
            
            con = DBUtil.getConnection();
            
            // 1. Fetch Question Data
            ps = con.prepareStatement("SELECT * FROM questions WHERE id=?");
            ps.setInt(1, questionId);
            rs = ps.executeQuery();
            
            if (!rs.next()) {
                response.sendRedirect("manageQuestions.jsp?exam_id=" + examId + "&message=QuestionNotFound");
                return;
            }
            
            // 2. Fetch Exam Title for header
            try (PreparedStatement psTitle = con.prepareStatement("SELECT title FROM exams WHERE id=?")) {
                psTitle.setInt(1, examId);
                try (ResultSet rsTitle = psTitle.executeQuery()) {
                    if (rsTitle.next()) {
                        examTitle = rsTitle.getString("title");
                    }
                }
            }
        } catch (NumberFormatException | SQLException e) {
            System.err.println("Error fetching question data: " + e.getMessage());
            response.sendRedirect("manageQuestions.jsp?exam_id=" + examId + "&message=ErrorFetching");
            return;
        } 
    } else {
        response.sendRedirect("manageExam.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
    <title>Edit Question #<%= questionId %> - Admin</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
    
    <style>
        :root {
            /* Color Palette - Consistent with Admin/Primary Theme */
            --admin-navbar-color: #2c3e50; 
            --primary-color: #007bff; 
            --update-color: #ffc107; /* Yellow/Orange for Update/Warning */
            --update-hover: #e0a800;
            --background-color: #f4f6f9; 
            --card-background: #ffffff; 
            --text-color: #343a40; 
            --shadow-color: rgba(0, 0, 0, 0.1);
        }

        body {
            font-family: 'Poppins', sans-serif;
            background-color: var(--background-color);
            margin: 0;
            padding: 0;
            color: var(--text-color);
        }

        /* --- Admin Header Bar --- */
        .navbar {
            background-color: var(--admin-navbar-color);
            color: white;
            padding: 15px 30px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.3);
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        
        .navbar a {
            color: white;
            text-decoration: none;
            margin-left: 20px;
            font-weight: 600;
            transition: color 0.3s;
        }
        .navbar h2 {
            margin: 0;
            font-size: 1.5rem;
            font-weight: 700;
        }

        /* --- Form Container --- */
        .form-container {
            max-width: 650px;
            margin: 50px auto;
            padding: 30px;
            background-color: var(--card-background);
            border-radius: 10px;
            box-shadow: 0 10px 30px var(--shadow-color);
            text-align: left;
        }

        h2 {
            color: var(--primary-color);
            font-weight: 700;
            font-size: 2rem;
            margin-bottom: 5px;
            text-align: center;
        }
        
        .subtitle {
            text-align: center;
            color: #6c757d;
            margin-bottom: 30px;
            font-weight: 400;
        }
        
        label {
            display: block;
            margin-bottom: 5px;
            margin-top: 15px;
            font-weight: 600;
            color: var(--text-color);
        }

        input[type=text], input[type=number] {
            width: 100%;
            padding: 12px 15px;
            margin-bottom: 10px;
            display: inline-block;
            border: 1px solid #ced4da;
            border-radius: 6px;
            box-sizing: border-box;
            transition: border-color 0.3s, box-shadow 0.3s;
            font-size: 1rem;
            font-family: 'Poppins', sans-serif;
        }
        
        input:focus {
            border-color: var(--primary-color);
            box-shadow: 0 0 0 0.2rem rgba(0, 123, 255, 0.25);
            outline: none;
        }

        /* --- Submit Button --- */
        input[type=submit] {
            width: 100%;
            padding: 12px;
            margin-top: 25px;
            background-color: var(--update-color);
            color: var(--text-color);
            border: none;
            border-radius: 6px;
            cursor: pointer;
            font-size: 1.1rem;
            font-weight: 700;
            transition: background-color 0.3s, transform 0.1s;
            box-shadow: 0 2px 5px rgba(0,0,0,0.1);
        }
        
        input[type=submit]:hover {
            background-color: var(--update-hover);
            transform: translateY(-1px);
        }
        
        .back-link {
            display: block;
            margin-top: 25px;
            text-align: center;
            color: var(--primary-color);
            text-decoration: none;
            font-weight: 600;
        }
        .back-link:hover {
            text-decoration: underline;
        }
    </style>
</head>
<body>
    <div class="navbar">
        <h2><i class="fas fa-question-circle" style="margin-right: 8px;"></i>Edit Question</h2>
        <div>
            <a href="admin.jsp">Dashboard</a>
            <a href="manageQuestions.jsp?exam_id=<%= examId %>"><i class="fas fa-arrow-left"></i> Back to Questions</a>
        </div>
    </div>

    <div class="form-container">
        <h2>Editing Question #<%= questionId %></h2>
        <p class="subtitle">For Exam: **<%= examTitle %>**</p>
        
        <form action="QuestionServlet" method="post">
            <input type="hidden" name="action" value="update"/>
            <input type="hidden" name="id" value="<%=rs.getInt("id")%>"/>
            <input type="hidden" name="exam_id" value="<%=examId%>"/>
            
            <label for="question">Question:</label>
            <input type="text" id="question" name="question" value="<%=rs.getString("question")%>" required/>

            <label for="option1">Option 1:</label>
            <input type="text" id="option1" name="option1" value="<%=rs.getString("option1")%>" required/>

            <label for="option2">Option 2:</label>
            <input type="text" id="option2" name="option2" value="<%=rs.getString("option2")%>" required/>

            <label for="option3">Option 3:</label>
            <input type="text" id="option3" name="option3" value="<%=rs.getString("option3")%>" required/>

            <label for="option4">Option 4:</label>
            <input type="text" id="option4" name="option4" value="<%=rs.getString("option4")%>" required/>

            <label for="correct_option">Correct Option (1-4):</label>
            <input type="number" id="correct_option" name="correct_option" min="1" max="4" value="<%=rs.getInt("correct_option")%>" required/>
            
            <input type="submit" value="Update Question"/>
        </form>
        
        <a href="manageQuestions.jsp?exam_id=<%= examId %>" class="back-link">
            <i class="fas fa-arrow-left"></i> Cancel and Go Back
        </a>
    </div>
</body>
</html>
<%
    // --- Safe Resource Closing ---
    try {
        if (rs != null) rs.close();
        if (ps != null) ps.close();
        if (con != null) con.close();
    } catch (SQLException ignore) {
        // Ignore closing errors
    }
%>