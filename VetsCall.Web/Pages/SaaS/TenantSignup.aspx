<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="TenantSignup.aspx.cs" Inherits="VetsCall.Web.Pages.SaaS.TenantSignup" %>
<!DOCTYPE html>
<html>
<head runat="server">
    <meta charset="utf-8" />
    <title>Start 14-Day Free Trial - Vets Call SaaS</title>
    <link href="~/Content/vetscall.css" rel="stylesheet" />
</head>
<body style="padding:28px;background:#f8fafc;">
<form id="form1" runat="server" enctype="multipart/form-data" class="vc-card" style="max-width:860px;margin:0 auto;padding:28px;">
    <h2 style="color:#4c1d95;margin:0 0 4px;">Start Your 14-Day Free Trial — Vets Call SaaS</h2>
    <div class="vc-subtitle">Register your veterinary hospital or clinic below. Your entry is saved with a <strong>Unique Clinic Code</strong>, instant multi-branch workspace, and auto-generated login credentials.</div>
    <asp:Literal ID="litStatus" runat="server" />

    <asp:Panel ID="pnlCredentials" runat="server" Visible="false" style="background:#f5f3ff;border:2px solid #7c3aed;border-radius:10px;padding:18px;margin:16px 0;">
        <div style="display:flex;justify-content:space-between;align-items:center;gap:16px;flex-wrap:wrap;">
            <div>
                <h3 style="margin:0 0 6px;color:#4c1d95;">Your 14-Day Trial Workspace Is Ready!</h3>
                <div style="font-size:13px;line-height:1.8;">
                    <strong>Unique Clinic Code:</strong> <span class="font-mono" style="font-size:15px;font-weight:700;color:#4c1d95;"><asp:Literal ID="litIssuedCode" runat="server" /></span><br />
                    <strong>Login Username:</strong> <span class="font-mono"><asp:Literal ID="litIssuedUser" runat="server" /></span><br />
                    <strong>Login Password:</strong> <span class="font-mono"><asp:Literal ID="litIssuedPass" runat="server" /></span><br />
                    <strong>Valid Until:</strong> <asp:Literal ID="litIssuedExpiry" runat="server" />
                </div>
                <div style="margin-top:10px;display:flex;gap:10px;" class="no-print">
                    <a href="/Login.aspx" class="btn-primary">Sign In to Your Clinic Now</a>
                    <button type="button" onclick="window.print()" class="btn-secondary">Print Credentials</button>
                </div>
            </div>
            <asp:Image ID="imgIssuedLogo" runat="server" Visible="false" style="max-height:72px;max-width:140px;object-fit:contain;border:1px solid #ddd;border-radius:8px;background:#fff;padding:6px;" />
        </div>
    </asp:Panel>

    <div class="vc-form-grid" style="margin-top:16px;">
        <div class="vc-field vc-col-2"><label>Hospital / Clinic Name *</label><asp:TextBox ID="txtClinicName" runat="server" CssClass="vc-input" /></div>
        <div class="vc-field"><label>Owner / Contact Person *</label><asp:TextBox ID="txtOwnerName" runat="server" CssClass="vc-input" /></div>
        <div class="vc-field"><label>Mobile / Contact Phone *</label><asp:TextBox ID="txtOwnerPhone" runat="server" CssClass="vc-input" /></div>
        <div class="vc-field vc-col-2"><label>Email Address *</label><asp:TextBox ID="txtOwnerEmail" runat="server" CssClass="vc-input" /></div>
        <div class="vc-field vc-col-2"><label>Hospital Logo (PNG/JPG/WEBP, max 2 MB)</label><asp:FileUpload ID="fuLogo" runat="server" CssClass="vc-input" /></div>
        <div class="vc-field vc-col-2"><label>Full Address</label><asp:TextBox ID="txtAddress" runat="server" CssClass="vc-input" /></div>
        <div class="vc-field"><label>City</label><asp:TextBox ID="txtCity" runat="server" CssClass="vc-input" /></div>
        <div class="vc-field"><label>State Name</label><asp:TextBox ID="txtStateName" runat="server" CssClass="vc-input" Text="Maharashtra" /></div>
        <div class="vc-field"><label>GST State Code</label><asp:TextBox ID="txtStateCode" runat="server" CssClass="vc-input" Text="27" /></div>
        <div class="vc-field"><label>Pincode</label><asp:TextBox ID="txtZipCode" runat="server" CssClass="vc-input" /></div>
        <div class="vc-field"><label>GSTIN (Optional)</label><asp:TextBox ID="txtGstin" runat="server" CssClass="vc-input" /></div>
        <div class="vc-field"><label>Drug License No (Optional)</label><asp:TextBox ID="txtDrugLicense" runat="server" CssClass="vc-input" /></div>
        <div class="vc-field"><label>Select Plan (14-Day Trial)</label><asp:DropDownList ID="ddlPlan" runat="server" CssClass="vc-select" /></div>
        <div class="vc-field"><label>Preferred Username (Blank = Auto)</label><asp:TextBox ID="txtAdminUser" runat="server" CssClass="vc-input" placeholder="Auto-generated if blank" /></div>
        <div class="vc-field"><label>Password (Blank = Auto)</label><asp:TextBox ID="txtAdminPass" runat="server" CssClass="vc-input" TextMode="Password" placeholder="Auto-generated if blank" /></div>
    </div>
    <div style="margin-top:20px;display:flex;gap:12px;align-items:center;flex-wrap:wrap;" class="no-print">
        <asp:Button ID="btnSignup" runat="server" Text="Register &amp; Get Instant Login Details" CssClass="btn-primary" OnClick="btnSignup_Click" />
        <a href="/Login.aspx" class="btn-secondary">Back to Clinic Sign In</a>
    </div>
</form>
</body>
</html>