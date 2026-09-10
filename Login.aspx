<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="Avocate.Login" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <meta charset="utf-8" />
    <title>Sign In - Nexa Advocate ERP</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    
    <!-- Google Fonts: Plus Jakarta Sans for UI, Playfair Display for Legal Authority -->
    <link href="https://fonts.googleapis.com/css2?family=Playfair+Display:wght@600;700&family=Plus+Jakarta+Sans:wght@400;500;600;700&display=swap" rel="stylesheet" />
    
    <!-- Custom CSS -->
    <style>
        :root {
            --brand-blue-dark: #0A2A5C;   /* Deep Navy Blue from Logo */
            --brand-blue-light: #1E63B5;  /* Lighter Blue from Logo */
            --brand-orange: #F57C00;      /* Orange from Logo */
            --brand-orange-hover: #E65100;
            --text-dark: #1E293B;
            --text-muted: #64748B;
            --border-color: #E2E8F0;
        }

        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
            font-family: 'Plus Jakarta Sans', sans-serif;
        }

        body, html {
            height: 100%;
            background-color: #F8FAFC;
        }

        .login-wrapper {
            display: flex;
            height: 100vh;
            width: 100vw;
        }

        /* Left Branding Section */
        .login-brand-side {
            flex: 1;
            /* Law Library / Courthouse background image with Blue Overlay */
            background: linear-gradient(135deg, rgba(10, 42, 92, 0.95) 0%, rgba(30, 99, 181, 0.85) 100%), 
                        url('https://images.unsplash.com/photo-1589829545856-d10d557cf95f?q=80&w=2070&auto=format&fit=crop') center/cover no-repeat;
            color: #ffffff;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            padding: 60px;
            position: relative;
            overflow: hidden;
        }

        /* Subtle legal scale watermark */
        .login-brand-side::before {
            content: '⚖️';
            position: absolute;
            font-size: 400px;
            opacity: 0.05;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            pointer-events: none;
        }

        .brand-logo h1 {
            font-family: 'Playfair Display', serif;
            font-size: 32px;
            font-weight: 700;
            letter-spacing: -0.5px;
            color: #ffffff;
        }

        .brand-logo h1 span {
            color: var(--brand-orange);
        }

        .brand-content h2 {
            font-family: 'Playfair Display', serif;
            font-size: 42px;
            font-weight: 700;
            line-height: 1.2;
            margin-bottom: 20px;
            color: #ffffff;
        }

        .brand-content p {
            color: #CBD5E1;
            font-size: 16px;
            line-height: 1.7;
            max-width: 450px;
            border-left: 4px solid var(--brand-orange);
            padding-left: 15px;
        }

        .brand-footer {
            color: #94A3B8;
            font-size: 14px;
            font-weight: 500;
        }

        /* Right Form Section */
        .login-form-side {
            flex: 1;
            display: flex;
            align-items: center;
            justify-content: center;
            background: #ffffff;
            padding: 40px;
            position: relative;
        }

        .login-card {
            width: 100%;
            max-width: 400px;
        }

        .form-header {
            margin-bottom: 35px;
        }

        .form-header h3 {
            font-family: 'Playfair Display', serif;
            font-size: 28px;
            font-weight: 700;
            color: var(--brand-blue-dark);
            margin-bottom: 8px;
        }

        .form-header p {
            color: var(--text-muted);
            font-size: 14px;
        }

        .form-group {
            margin-bottom: 22px;
        }

        .form-group label {
            display: block;
            margin-bottom: 8px;
            color: var(--text-dark);
            font-size: 13px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .form-control {
            width: 100%;
            padding: 14px 16px;
            border: 1.5px solid var(--border-color);
            border-radius: 10px;
            font-size: 14px;
            color: var(--text-dark);
            transition: all 0.3s ease;
            background: #F8FAFC;
        }

        .form-control:focus {
            border-color: var(--brand-blue-light);
            outline: none;
            background: #ffffff;
            box-shadow: 0 0 0 4px rgba(30, 99, 181, 0.15);
        }

        .form-actions {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 25px;
            font-size: 14px;
        }

        .remember-me {
            display: flex;
            align-items: center;
            gap: 8px;
            color: var(--text-muted);
            cursor: pointer;
        }

        .forgot-pass {
            color: var(--brand-blue-light);
            text-decoration: none;
            font-weight: 600;
            transition: color 0.3s ease;
        }

        .forgot-pass:hover {
            color: var(--brand-orange);
        }

        .btn-submit {
            width: 100%;
            padding: 15px;
            background: var(--brand-orange);
            border: none;
            border-radius: 10px;
            color: white;
            font-size: 15px;
            font-weight: 700;
            cursor: pointer;
            transition: background 0.3s ease, transform 0.1s ease, box-shadow 0.3s ease;
            box-shadow: 0 4px 6px -1px rgba(245, 124, 0, 0.2);
        }

        .btn-submit:hover {
            background: var(--brand-orange-hover);
            box-shadow: 0 10px 15px -3px rgba(245, 124, 0, 0.3);
        }

        .btn-submit:active {
            transform: scale(0.98);
        }

        .alert-message {
            background-color: #FEF2F2;
            border-left: 4px solid #DC2626;
            color: #991B1B;
            padding: 12px 16px;
            border-radius: 6px;
            font-size: 13px;
            margin-bottom: 20px;
        }

        /* Powered by Footer */
        .powered-by {
            text-align: center;
            margin-top: 40px;
            font-size: 12px;
            color: #94A3B8;
            letter-spacing: 0.5px;
        }

        .powered-by strong {
            color: var(--brand-blue-dark);
        }

        /* Responsive Design */
        @media (max-width: 900px) {
            .login-brand-side {
                display: none;
            }
            .login-form-side {
                padding: 20px;
            }
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div class="login-wrapper">
            <!-- Left Side: Branding / Visuals -->
            <div class="login-brand-side">
                <div class="brand-logo">
                    <h1>Nexa <span>Advocate</span> ERP</h1>
                </div>
                <div class="brand-content">
                    <h2>Manage your practice with precision.</h2>
                    <p>Streamline your legal workflows, client management, case files, and firm operations securely on one unified platform.</p>
                </div>
                <div class="brand-footer">
                    &copy; 2026 Tech Defenders BD. All rights reserved.
                </div>
            </div>

            <!-- Right Side: Login Form -->
            <div class="login-form-side">
                <div class="login-card">
                    <div class="form-header">
                        <h3>Welcome Back, Counselor</h3>
                        <p>Please enter your credentials to access your account.</p>
                    </div>

                    <!-- Error Alert Panel -->
                    <asp:Panel ID="pnlError" runat="server" CssClass="alert-message" Visible="false">
                        <asp:Label ID="lblError" runat="server" Text="Invalid username or password. Please try again."></asp:Label>
                    </asp:Panel>

                    <div class="form-group">
                        <label for="txtUsername">Username or Email</label>
                        <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control" placeholder="name@example.com"></asp:TextBox>
                    </div>

                    <div class="form-group">
                        <label for="txtPassword">Password</label>
                        <asp:TextBox ID="txtPassword" runat="server" CssClass="form-control" TextMode="Password" placeholder="••••••••"></asp:TextBox>
                    </div>

                    <div class="form-actions">
                        <label class="remember-me">
                            <asp:CheckBox ID="chkRemember" runat="server" /> Remember me
                        </label>
                        <a href="#" class="forgot-pass">Forgot password?</a>
                    </div>

                    <div class="form-group">
                        <asp:Button ID="btnLogin" runat="server" Text="Sign In" CssClass="btn-submit" OnClick="btnLogin_Click" />
                    </div>

                    <!-- TechDefenderSbd Branding Footer -->
                    <div class="powered-by">
                        Powered by <strong>TechDefender SBD</strong>
                    </div>
                </div>
            </div>
        </div>
    </form>
</body>
</html>