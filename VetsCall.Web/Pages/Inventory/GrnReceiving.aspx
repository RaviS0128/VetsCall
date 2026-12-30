<%@ Page Title="GRN Receiving" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="GrnReceiving.aspx.cs" Inherits="VetsCall.Web.Pages.Inventory.GrnReceiving" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card"><h2>GRN Batch Receiving</h2>
    <asp:Literal ID="litStatus" runat="server" />
    <div class="vc-grid-4">
        <div><label>Item ID</label><asp:TextBox ID="txtItemId" runat="server" CssClass="vc-input" /></div>
        <div><label>Batch / Lot</label><asp:TextBox ID="txtBatch" runat="server" CssClass="vc-input" /></div>
        <div><label>Expiry Date</label><asp:TextBox ID="txtExp" runat="server" TextMode="Date" CssClass="vc-input" /></div>
        <div><label>Qty</label><asp:TextBox ID="txtQty" runat="server" CssClass="vc-input" Text="10" /></div>
    </div>
    <div style="margin-top:10px;"><asp:Button ID="btnReceive" runat="server" Text="Receive into FIFO Stock" CssClass="btn-primary" OnClick="btnReceive_Click" /></div></div>
</asp:Content>