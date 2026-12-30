<%@ Page Title="Transfer Orders" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="TransferOrders.aspx.cs" Inherits="VetsCall.Web.Pages.Warehouse.TransferOrders" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card"><h2>Transfer Orders (TO)</h2>
    <asp:GridView ID="gvTo" runat="server" AutoGenerateColumns="true" CssClass="vc-table" /></div>
</asp:Content>