
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login | MessSystem</title>

    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Segoe UI', Arial, sans-serif;
        }

        body {
            min-height: 100vh;
            background: #fff9ed;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 25px;
        }

        .login-container {
            width: 100%;
            max-width: 1050px;
            min-height: 600px;
            display: flex;
            background: white;
            border-radius: 22px;
            overflow: hidden;
            box-shadow: 0 15px 45px rgba(75, 45, 20, 0.12);
        }

        .left-panel {
            width: 48%;
            background: linear-gradient(145deg, #ffcc45, #ffad32);
            padding: 55px 45px;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            color: #54251c;
        }

        .brand {
            font-size: 27px;
            font-weight: 800;
            letter-spacing: -1px;
        }

        .brand span {
            color: #c62828;
        }

        .welcome-text {
            margin-top: 65px;
        }

        .welcome-text h1 {
            font-size: 39px;
            line-height: 1.2;
            margin-bottom: 18px;
        }

        .welcome-text p {
            font-size: 16px;
            line-height: 1.8;
            max-width: 350px;
        }

        .food-illustration {
            text-align: center;
            font-size: 125px;
            margin: 25px 0;
        }

        .left-footer {
            font-size: 13px;
            opacity: 0.8;
        }

        .right-panel {
            width: 52%;
            padding: 65px 65px;
            display: flex;
            flex-direction: column;
            justify-content: center;
        }

        .right-panel h2 {
            font-size: 31px;
            color: #292323;
            margin-bottom: 10px;
        }

        .subtitle {
            color: #888;
            font-size: 14px;
            margin-bottom: 32px;
        }

        .role-label {
            font-size: 14px;
            font-weight: 700;
            color: #444;
            margin-bottom: 12px;
        }

        .role-options {
            display: flex;
            gap: 12px;
            margin-bottom: 28px;
        }

        .role-option {
            flex: 1;
            padding: 14px 10px;
            border: 1.5px solid #e7e1d9;
            border-radius: 10px;
            background: white;
            cursor: pointer;
            color: #555;
            font-size: 14px;
            font-weight: 600;
            transition: 0.25s;
        }

        .role-option:hover {
            border-color: #d83232;
        }

        .role-option.active {
            border-color: #d83232;
            background: #fff1ed;
            color: #c62828;
        }

        .field {
            margin-bottom: 20px;
        }

        .field label {
            display: block;
            color: #444;
            font-size: 14px;
            font-weight: 600;
            margin-bottom: 9px;
        }

        .field input {
            width: 100%;
            padding: 15px;
            border: 1px solid #ddd;
            border-radius: 9px;
            font-size: 14px;
            outline: none;
            transition: 0.2s;
        }

        .field input:focus {
            border-color: #d83232;
            box-shadow: 0 0 0 3px rgba(216, 50, 50, 0.08);
        }

        .login-btn {
            width: 100%;
            padding: 15px;
            background: #c62828;
            color: white;
            border: none;
            border-radius: 9px;
            font-size: 16px;
            font-weight: 700;
            cursor: pointer;
            margin-top: 8px;
            transition: 0.25s;
        }

        .login-btn:hover {
            background: #a91f1f;
            transform: translateY(-1px);
        }

        .bottom-text {
            text-align: center;
            color: #888;
            font-size: 13px;
            margin-top: 25px;
        }

        .bottom-text span {
            color: #c62828;
            font-weight: 700;
        }

        @media (max-width: 750px) {
            .login-container {
                flex-direction: column;
            }

            .left-panel, .right-panel {
                width: 100%;
            }

            .left-panel {
                padding: 30px;
            }

            .welcome-text {
                margin-top: 35px;
            }

            .welcome-text h1 {
                font-size: 30px;
            }

            .food-illustration {
                font-size: 75px;
                margin: 10px 0;
            }

            .right-panel {
                padding: 40px 28px;
            }
        }
        
        .password-wrapper {
    position: relative;
}

.password-wrapper input {
    padding-right: 45px;
}

.eye-icon {
    position: absolute;
    right: 15px;
    top: 50%;
    transform: translateY(-50%);
    cursor: pointer;
    font-size: 18px;
    color: #777;
}

.register-link {
    text-align: center;
    margin-top: 18px;
    font-size: 14px;
    color: #666;
}

.register-link a {
    color: #e87516;
    font-weight: 600;
    text-decoration: none;
    margin-left: 4px;
}

.register-link a:hover {
    text-decoration: underline;
}
    </style>
</head>

<body>

<div class="login-container">

    <div class="left-panel">

        <div class="brand">Mess<span>System.</span></div>

        <div class="welcome-text">
            <h1>Good Food.<br>Less Waiting.</h1>
            <p>
                Your campus meals, just a few clicks away.
                Pre-order your favourite food and enjoy a
                hassle-free mess experience.
            </p>
        </div>

        <div class="food-illustration">🍽️</div>

        <div class="left-footer">
            © 2026 MessSystem. All rights reserved.
        </div>

    </div>

    <div class="right-panel">

        <h2>Welcome Back!</h2>
        <p class="subtitle">Login to continue to your account.</p>
        <%
    if ("1".equals(request.getParameter("registered"))) {
%>
    <p style="color:green; margin-bottom:15px;">
        Account created successfully! Please login.
    </p>
<%
    } else if ("1".equals(request.getParameter("error"))) {
%>
    <p style="color:#c62828; margin-bottom:15px;">
        Invalid email or password. Please try again.
    </p>
<%
    }
%>

        <form action="<%= request.getContextPath() %>/LoginServlet"
              method="post">

            <div class="role-label">Choose your account</div>

            <div class="role-options">

                <button type="button"
                        class="role-option active"
                        id="studentBtn"
                        onclick="selectRole('student')">
                    🎓 Student
                </button>

                <button type="button"
                        class="role-option"
                        id="adminBtn"
                        onclick="selectRole('admin')">
                    🛡️ Admin
                </button>

            </div>

            <input type="hidden" name="role"
                   id="selectedRole" value="student">

            <div class="field">
                <label>Email Address</label>
                <input type="email"
                       name="email"
                       placeholder="Enter your email address"
                       required>
            </div>

            <div class="field">
    <label>Password</label>

    <div class="password-wrapper">
        <input type="password"
               name="password"
               id="password"
               placeholder="Enter your password"
               required>

        <span class="eye-icon" onclick="togglePassword()">
            👁
        </span>
    </div>
</div>

            <button type="submit" class="login-btn">
                Login to Account →
            </button>

        </form>
              
              <div class="register-link">
    Don't have an account?
    <a href="<%= request.getContextPath() %>/register.jsp">
        Register Now
    </a>
</div>

        <div class="bottom-text">
            Secure access for <span>Students & Administrators</span>
        </div>

    </div>

</div>

<script>
    function selectRole(role) {

        document.getElementById("selectedRole").value = role;

        document.getElementById("studentBtn").classList.remove("active");
        document.getElementById("adminBtn").classList.remove("active");

        if (role === "student") {
            document.getElementById("studentBtn").classList.add("active");
        } else {
            document.getElementById("adminBtn").classList.add("active");
        }
    }
    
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
