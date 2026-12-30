<%@ Page Title="Stock Master" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="StockMaster.aspx.cs" Inherits="VetsCall.Web.Pages.Inventory.StockMaster" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card"><h2>Stock Batches (FIFO On-Hand Inventory)</h2>
    <asp:GridView ID="gvStock" runat="server" AutoGenerateColumns="true" CssClass="vc-table" /></div>
</asp:Content>