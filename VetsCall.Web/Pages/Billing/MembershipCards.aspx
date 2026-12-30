<%@ Page Title="Membership Cards" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="MembershipCards.aspx.cs" Inherits="VetsCall.Web.Pages.Billing.MembershipCards" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card"><h2>Membership Cards &amp; Balances</h2>
    <asp:GridView ID="gvCards" runat="server" AutoGenerateColumns="true" CssClass="vc-table" /></div>
</asp:Content>