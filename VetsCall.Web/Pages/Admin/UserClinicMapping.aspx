<%@ Page Title="User Clinic Mapping" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="UserClinicMapping.aspx.cs" Inherits="VetsCall.Web.Pages.Admin.UserClinicMapping" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card">
        <h2>Grant Staff Access to Branch Clinic</h2>
        <div class="vc-subtitle">Give a Doctor, Technician, Pharmacist, or Receptionist access to switch between multiple branches of your hospital.</div>
        <asp:Literal ID="litStatus" runat="server" />
        <div style="display:flex;gap:10px;align-items:flex-end;flex-wrap:wrap;">
            <div class="vc-field"><label>Select Staff Member</label><asp:DropDownList ID="ddlUser" runat="server" CssClass="vc-select" Width="260" /></div>
            <div class="vc-field"><label>Select Branch Clinic</label><asp:DropDownList ID="ddlBranch" runat="server" CssClass="vc-select" Width="260" /></div>
            <asp:Button ID="btnGrantAccess" runat="server" Text="+ Grant Branch Access" CssClass="btn-primary" OnClick="btnGrantAccess_Click" />
        </div>
    </div>
    <div class="vc-card">
        <h2>Multi-Clinic Staff Access Mapping (My Hospital Only)</h2>
        <asp:GridView ID="gvMap" runat="server" AutoGenerateColumns="true" CssClass="vc-table" />
    </div>
</asp:Content>