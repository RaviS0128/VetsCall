<%@ Page Title="Staff & Login Accounts" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="StaffManagement.aspx.cs" Inherits="VetsCall.Web.Pages.Admin.StaffManagement" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card">
        <h2>Add Staff Member &amp; Generate Login Credentials</h2>
        <div class="vc-subtitle">Create logins for Clinic Owner, Doctor, Receptionist, Technician, or Pharmacist strictly under your Clinic Code. Staff sign in at <code>/Login.aspx</code> with your Clinic Code + Username + Password.</div>
        <asp:Literal ID="litStatus" runat="server" />

        <asp:Panel ID="pnlStaffCred" runat="server" Visible="false" style="background:#f5f3ff;border:2px solid #7c3aed;border-radius:10px;padding:14px;margin:12px 0;">
            <strong style="color:#4c1d95;">Staff Login Created — Share These Details Securely:</strong><br />
            <span style="font-size:13px;line-height:1.8;">
                <strong>Clinic Code:</strong> <span class="font-mono"><asp:Literal ID="litCredClinicCode" runat="server" /></span> |
                <strong>Role:</strong> <asp:Literal ID="litCredRole" runat="server" /><br />
                <strong>Username:</strong> <span class="font-mono"><asp:Literal ID="litCredUser" runat="server" /></span> |
                <strong>Temporary Password:</strong> <span class="font-mono"><asp:Literal ID="litCredPass" runat="server" /></span><br />
                <strong>Login URL:</strong> <span class="font-mono">/Login.aspx</span>
            </span>
        </asp:Panel>

        <div class="vc-form-grid">
            <div class="vc-field"><label>Full Name *</label><asp:TextBox ID="txtFullName" runat="server" CssClass="vc-input" placeholder="e.g. Dr. Neha Verma" /></div>
            <div class="vc-field"><label>Role *</label><asp:DropDownList ID="ddlRole" runat="server" CssClass="vc-select" /></div>
            <div class="vc-field"><label>Default Branch Clinic *</label><asp:DropDownList ID="ddlBranch" runat="server" CssClass="vc-select" /></div>
            <div class="vc-field"><label>Designation</label><asp:TextBox ID="txtDesignation" runat="server" CssClass="vc-input" placeholder="e.g. Senior Vet / Lab Tech" /></div>
            <div class="vc-field"><label>Email *</label><asp:TextBox ID="txtEmail" runat="server" TextMode="Email" CssClass="vc-input" /></div>
            <div class="vc-field"><label>Phone</label><asp:TextBox ID="txtPhone" runat="server" CssClass="vc-input" /></div>
            <div class="vc-field"><label>Username * (Login ID)</label><asp:TextBox ID="txtUsername" runat="server" CssClass="vc-input" placeholder="e.g. neha_vet" /></div>
            <div class="vc-field"><label>Password (Blank = Auto-Generate)</label><asp:TextBox ID="txtPassword" runat="server" TextMode="Password" CssClass="vc-input" placeholder="Leave blank to auto-generate" /></div>
            <div class="vc-field"><label>License / Reg No (Optional)</label><asp:TextBox ID="txtLicense" runat="server" CssClass="vc-input" /></div>
            <div class="vc-field" style="display:flex;align-items:center;gap:14px;padding-top:16px;">
                <asp:CheckBox ID="chkIsDoctor" runat="server" Text="Doctor" />
                <asp:CheckBox ID="chkIsPharmacist" runat="server" Text="Pharmacist" />
            </div>
        </div>
        <div style="margin-top:14px;">
            <asp:Button ID="btnCreateStaff" runat="server" Text="+ Create Staff Login" CssClass="btn-primary" OnClick="btnCreateStaff_Click" />
        </div>
    </div>

    <div class="vc-card">
        <h2>My Hospital Staff &amp; Doctors Directory (Tenant-Isolated)</h2>
        <asp:GridView ID="gvStaff" runat="server" AutoGenerateColumns="true" CssClass="vc-table" />
    </div>
</asp:Content>