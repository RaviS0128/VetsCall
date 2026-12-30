<%@ Page Title="Cart Staging" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="CartStaging.aspx.cs" Inherits="VetsCall.Web.Pages.Billing.CartStaging" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card"><h2>Staged Items in Cart (Ready to Invoice)</h2>
    <asp:GridView ID="gvCart" runat="server" AutoGenerateColumns="true" CssClass="vc-table" /></div>
</asp:Content>