<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="VetsCall.Web.Login" %>
<!DOCTYPE html>
<html>
<head runat="server">
    <meta charset="utf-8" />
    <title>Sign In — Vets Call</title>
    <link href="~/Content/vetscall.css" rel="stylesheet" />
</head>
<body style="display:flex;align-items:center;justify-content:center;min-height:100vh;">
<form id="form1" runat="server" class="vc-card" style="width:100%;max-width:420px;padding:28px;">
    <h2 style="color:#4c1d95;font-size:22px;margin-bottom:4px;">Vets Call — Clinic Sign In</h2>
    <div class="vc-subtitle">Hospital / Clinic Staff &amp; Pet Owner Portal</div>
    <asp:Literal ID="litError" runat="server" />
    <div class="vc-field" style="margin-bottom:12px;">
        <label>Unique Clinic Code (e.g. VC-2026-1001)</label>
        <asp:TextBox ID="txtTenantCode" runat="server" CssClass="vc-input" placeholder="Enter your Clinic Code" />
    </div>
    <div class="vc-field" style="margin-bottom:12px;">
        <label>Username / Email</label>
        <asp:TextBox ID="txtUsername" runat="server" CssClass="vc-input" />
    </div>
    <div class="vc-field" style="margin-bottom:16px;">
        <label>Password</label>
        <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" CssClass="vc-input" />
    </div>
    <asp:Button ID="btnLogin" runat="server" Text="Sign In" CssClass="btn-primary" Width="100%" OnClick="btnLogin_Click" />
    <div style="margin-top:14px;text-align:center;font-size:12px;line-height:1.9;">
        New clinic? <a href="/Pages/SaaS/TenantSignup.aspx">Start 14-Day Free Trial</a><br />
        SaaS Platform Owner? <a href="/Pages/SaaS/AdminLogin.aspx" style="color:#0f172a;font-weight:600;">SaaS Admin Login</a>
    </div>
</form>
</body>
</html>