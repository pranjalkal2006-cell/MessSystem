
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Student Registration | MessSystem</title>

    <style>
        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
            font-family: 'Segoe UI', Arial, sans-serif;
        }

        body {
            min-height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
            padding: 30px;
            background: #fff8f0;
        }

        .container {
            width: 100%;
            max-width: 1000px;
            min-height: 570px;
            display: flex;
            background: white;
            border-radius: 20px;
            overflow: hidden;
            box-shadow: 0 12px 40px rgba(90, 50, 10, 0.12);
        }

        .left-panel {
            width: 42%;
            background: linear-gradient(145deg, #ffb52e, #f47b20);
            padding: 55px 40px;
            display: flex;
            flex-direction: column;
            justify-content: center;
            color: white;
        }

        .brand {
            font-size: 32px;
            font-weight: 800;
            margin-bottom: 12px;
        }

        .tagline {
            font-size: 27px;
            font-weight: 700;
            line-height: 1.35;
            margin-bottom: 18px;
        }

        .description {
            font-size: 15px;
            line-height: 1.8;
            opacity: 0.95;
        }

        .food-icon {
            font-size: 75px;
            margin-top: 35px;
        }

        .copyright {
            margin-top: 45px;
            font-size: 12px;
            opacity: 0.85;
        }

        .right-panel {
            width: 58%;
            padding: 55px 65px;
            display: flex;
            flex-direction: column;
            justify-content: center;
        }

        h1 {
            color: #292929;
            font-size: 30px;
            margin-bottom: 9px;
        }

        .subtitle {
            color: #888;
            font-size: 14px;
            margin-bottom: 28px;
        }

        .error {
            background: #fff0ed;
            border: 1px solid #ffd0c8;
            color: #c0392b;
            padding: 12px;
            border-radius: 8px;
            font-size: 13px;
            margin-bottom: 17px;
        }

        .success-note {
            background: #eaf8ef;
            color: #217744;
            padding: 12px;
            border-radius: 8px;
            font-size: 13px;
            margin-bottom: 17px;
        }

        .form-group {
            margin-bottom: 19px;
        }

        label {
            display: block;
            color: #333;
            font-size: 14px;
            font-weight: 600;
            margin-bottom: 8px;
        }

        input {
            width: 100%;
            padding: 14px 15px;
            border: 1px solid #ddd;
            border-radius: 9px;
            font-size: 14px;
            outline: none;
            transition: 0.2s;
        }

        input:focus {
            border-color: #f28c28;
            box-shadow: 0 0 0 3px rgba(242, 140, 40, 0.12);
        }

        .password-wrapper {
            position: relative;
        }

        .password-wrapper input {
            padding-right: 48px;
        }

        .toggle-password {
            position: absolute;
            right: 14px;
            top: 50%;
            transform: translateY(-50%);
            cursor: pointer;
            color: #777;
            font-size: 18px;
            user-select: none;
        }

        .create-btn {
            width: 100%;
            padding: 15px;
            background: linear-gradient(90deg, #f59e0b, #ed7620);
            border: none;
            border-radius: 9px;
            color: white;
            font-size: 15px;
            font-weight: 700;
            cursor: pointer;
            margin-top: 8px;
            transition: 0.2s;
        }

        .create-btn:hover {
            background: linear-gradient(90deg, #e58a08, #d95e12);
            transform: translateY(-1px);
        }

        .login-link {
            text-align: center;
            margin-top: 23px;
            font-size: 14px;
            color: #777;
        }

        .login-link a {
            color: #e87516;
            font-weight: 700;
            text-decoration: none;
        }

        .login-link a:hover {
            text-decoration: underline;
        }

        .secure-note {
            text-align: center;
            color: #999;
            font-size: 12px;
            margin-top: 28px;
        }

        @media (max-width: 700px) {
            body {
                padding: 15px;
            }

            .container {
                flex-direction: column;
            }

            .left-panel, .right-panel {
                width: 100%;
                padding: 35px 25px;
            }

            .left-panel {
                min-height: 220px;
            }

            .tagline {
                font-size: 23px;
            }

            .food-icon, .copyright {
                display: none;
            }
        }
    </style>
</head>

<body>

<div class="container">

    <div class="left-panel">
        <div class="brand">MessSystem.</div>

        <div class="tagline">
            Good Food.<br>
            Less Waiting.
        </div>

        <div class="description">
            Join your campus mess community.
            Pre-order your favourite meals and
            enjoy a simple, convenient dining experience.
        </div>

        <div class="food-icon">🍽️</div>

        <div class="copyright">
            © 2026 MessSystem. All rights reserved.
        </div>
    </div>

    <div class="right-panel">

        <h1>Create Account</h1>

        <p class="subtitle">
            Create your student account to pre-order meals.
        </p>

        <% if ("1".equals(request.getParameter("error"))) { %>
            <div class="error">
                Registration failed. Please check your details and try again.
            </div>
        <% } %>

        <% if ("exists".equals(request.getParameter("error"))) { %>
            <div class="error">
                This email is already registered. Please login instead.
            </div>
        <% } %>

        <form action="<%= request.getContextPath() %>/register"
              method="post">

            <div class="form-group">
                <label for="name">Full Name</label>
                <input type="text"
                       id="name"
                       name="name"
                       placeholder="Enter your full name"
                       maxlength="50"
                       required>
            </div>

            <div class="form-group">
                <label for="email">Email Address</label>
                <input type="email"
                       id="email"
                       name="email"
                       placeholder="Enter your email address"
                       maxlength="50"
                       required>
            </div>

            <div class="form-group">
                <label for="password">Create Password</label>

                <div class="password-wrapper">
                    <input type="password"
                           id="password"
                           name="password"
                           placeholder="Minimum 8 characters"
                           minlength="8"
                           maxlength="72"
                           required>

                    <span class="toggle-password"
                          onclick="togglePassword()">👁</span>
                </div>
            </div>

            <button type="submit" class="create-btn">
                Create Account →
            </button>

        </form>

        <div class="login-link">
            Already registered?
            <a href="<%= request.getContextPath() %>/login.jsp">
                Student Login
            </a>
        </div>

        <div class="secure-note">
            🔒 Secure registration for MessSystem students
        </div>

    </div>

</div>

<script>
    function togglePassword() {
        var password = document.getElementById("password");

        if (password.type === "password") {
            password.type = "text";
        } else {
            password.type = "password";
        }
    }
</script>

</body>
</html>
