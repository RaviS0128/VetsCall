<%@ Page Title="Tally & QuickBooks Sync" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="AccountingSync.aspx.cs" Inherits="VetsCall.Web.Pages.Finance.AccountingSync" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card">
        <h2>Accounting Sync (Tally Prime XML &amp; QuickBooks Online)</h2>
        <div class="vc-grid-3" style="margin:14px 0;">
            <div class="vc-field"><label>From Date</label><asp:TextBox ID="txtFrom" runat="server" CssClass="vc-input" TextMode="Date" /></div>
            <div class="vc-field"><label>To Date</label><asp:TextBox ID="txtTo" runat="server" CssClass="vc-input" TextMode="Date" /></div>
            <div class="vc-field" style="display:flex;align-items:flex-end;">
                <asp:Button ID="btnPreview" runat="server" Text="Load Invoices" CssClass="btn-outline" OnClick="btnPreview_Click" />
            </div>
        </div>
        <div style="display:flex;gap:10px;margin-bottom:14px;flex-wrap:wrap;">
            <asp:Button ID="btnExportTally" runat="server" Text="Download Tally XML" CssClass="btn-primary" OnClick="btnExportTally_Click" />
            <asp:Button ID="btnPushTally" runat="server" Text="Push to Tally Server (localhost:9000)" CssClass="btn-outline" OnClick="btnPushTally_Click" />
            <asp:Button ID="btnExportQb" runat="server" Text="Download QuickBooks JSON" CssClass="btn-primary" OnClick="btnExportQb_Click" />
            <asp:Button ID="btnPushQb" runat="server" Text="Sync to QuickBooks Online" CssClass="btn-outline" OnClick="btnPushQb_Click" />
        </div>
        <asp:Literal ID="litStatus" runat="server" />
        <h3>Invoices Ready for Sync</h3>
        <asp:GridView ID="gvInvoices" runat="server" AutoGenerateColumns="true" CssClass="vc-table" />
        <h3 style="margin-top:18px;">Recent Sync Audit Log</h3>
        <asp:GridView ID="gvLogs" runat="server" AutoGenerateColumns="true" CssClass="vc-table" />
    </div>
</asp:Content>