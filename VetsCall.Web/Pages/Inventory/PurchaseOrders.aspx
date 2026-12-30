<%@ Page Title="Purchase Orders" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="PurchaseOrders.aspx.cs" Inherits="VetsCall.Web.Pages.Inventory.PurchaseOrders" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card"><h2>Purchase Orders (PO)</h2>
    <asp:GridView ID="gvPo" runat="server" AutoGenerateColumns="true" CssClass="vc-table" /></div>
</asp:Content>