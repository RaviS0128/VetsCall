<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="AdminLogin.aspx.cs" Inherits="VetsCall.Web.Pages.SaaS.AdminLogin" %>
<!DOCTYPE html>
<html>
<head runat="server">
    <meta charset="utf-8" />
    <title>SaaS Platform Admin Sign In - Vets Call</title>
    <link href="~/Content/vetscall.css" rel="stylesheet" />
</head>
<body style="display:flex;align-items:center;justify-content:center;min-height:100vh;background:#0f172a;">
<form id="form1" runat="server" class="vc-card" style="width:100%;max-width:420px;padding:30px;border:1px solid #334155;">
    <div style="font-size:11px;font-weight:700;letter-spacing:1px;text-transform:uppercase;color:#6d28d9;margin-bottom:4px;">Platform Control Portal</div>
    <h2 style="color:#0f172a;font-size:22px;margin:0 0 4px;">Vets Call SaaS Admin</h2>
    <div class="vc-subtitle">Separate sign-in for SaaS Platform Owner to register hospitals, trials &amp; licenses.</div>
    <asp:Literal ID="litError" runat="server" />
    <div class="vc-field" style="margin-bottom:12px;">
        <label>SaaS Admin Username</label>
        <asp:TextBox ID="txtUsername" runat="server" CssClass="vc-input" placeholder="saasadmin" />
    </div>
    <div class="vc-field" style="margin-bottom:16px;">
        <label>Password</label>
        <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" CssClass="vc-input" />
    </div>
    <asp:Button ID="btnAdminLogin" runat="server" Text="Sign In to SaaS Admin Console" CssClass="btn-primary" Width="100%" OnClick="btnAdminLogin_Click" />
    <div style="margin-top:16px;text-align:center;font-size:12px;color:#64748b;">
        Hospital / Clinic user? <a href="/Login.aspx">Go to Clinic Login</a>
    </div>
</form>
</body>
</html>