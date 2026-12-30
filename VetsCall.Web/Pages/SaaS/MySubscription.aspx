<%@ Page Title="My Clinic Subscription & Branches" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="MySubscription.aspx.cs" Inherits="VetsCall.Web.Pages.SaaS.MySubscription" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card">
        <div style="display:flex;justify-content:space-between;align-items:center;gap:16px;flex-wrap:wrap;">
            <div>
                <h2 style="margin:0 0 4px;">My Subscription, Clinic Profile &amp; Branches</h2>
                <div class="vc-subtitle">All data, branches, staff, and patients are strictly isolated under your Unique Clinic Code.</div>
            </div>
            <asp:Image ID="imgTenantLogo" runat="server" Visible="false" style="max-height:56px;max-width:140px;object-fit:contain;border:1px solid #e2e8f0;border-radius:8px;padding:4px;background:#fff;" />
        </div>
        <asp:Literal ID="litBanner" runat="server" />
        <asp:GridView ID="gvPlanDetails" runat="server" AutoGenerateColumns="true" CssClass="vc-table" />
    </div>

    <div class="vc-card">
        <h2>Add New Branch Clinic (Within Your Plan Limit)</h2>
        <asp:Literal ID="litBranchMsg" runat="server" />
        <div class="vc-form-grid">
            <div class="vc-field vc-col-2"><label>Branch Clinic Name *</label><asp:TextBox ID="txtBranchName" runat="server" CssClass="vc-input" placeholder="e.g. PawCare Branch - Pune" /></div>
            <div class="vc-field"><label>Phone</label><asp:TextBox ID="txtBranchPhone" runat="server" CssClass="vc-input" /></div>
            <div class="vc-field"><label>Email</label><asp:TextBox ID="txtBranchEmail" runat="server" CssClass="vc-input" /></div>
            <div class="vc-field vc-col-2"><label>Address</label><asp:TextBox ID="txtBranchAddress" runat="server" CssClass="vc-input" /></div>
            <div class="vc-field"><label>City</label><asp:TextBox ID="txtBranchCity" runat="server" CssClass="vc-input" /></div>
            <div class="vc-field"><label>State Name</label><asp:TextBox ID="txtBranchState" runat="server" CssClass="vc-input" Text="Maharashtra" /></div>
            <div class="vc-field"><label>GST State Code</label><asp:TextBox ID="txtBranchStateCode" runat="server" CssClass="vc-input" Text="27" /></div>
            <div class="vc-field"><label>Pincode</label><asp:TextBox ID="txtBranchZip" runat="server" CssClass="vc-input" /></div>
            <div class="vc-field"><label>GSTIN</label><asp:TextBox ID="txtBranchGstin" runat="server" CssClass="vc-input" /></div>
            <div class="vc-field"><label>Drug License No</label><asp:TextBox ID="txtBranchDrugLic" runat="server" CssClass="vc-input" /></div>
        </div>
        <div style="margin-top:14px;">
            <asp:Button ID="btnAddBranch" runat="server" Text="Add Branch Under My Clinic" CssClass="btn-primary" OnClick="btnAddBranch_Click" />
        </div>
        <h3 style="margin-top:18px;">My Branches (Isolated to This Tenant)</h3>
        <asp:GridView ID="gvBranches" runat="server" AutoGenerateColumns="true" CssClass="vc-table" />
    </div>

    <div class="vc-card">
        <h3>My Staff Accounts</h3>
        <asp:GridView ID="gvUsers" runat="server" AutoGenerateColumns="true" CssClass="vc-table" />
    </div>

    <div class="vc-card">
        <h3>SaaS Subscription Tax Invoices (18% GST)</h3>
        <asp:GridView ID="gvInvoices" runat="server" AutoGenerateColumns="true" CssClass="vc-table" />
    </div>
</asp:Content>