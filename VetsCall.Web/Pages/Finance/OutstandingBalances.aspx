<%@ Page Title="Outstanding Balances" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="OutstandingBalances.aspx.cs" Inherits="VetsCall.Web.Pages.Finance.OutstandingBalances" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card"><h2>Client Outstanding Balances (AR Ageing)</h2>
    <asp:GridView ID="gvAr" runat="server" AutoGenerateColumns="true" CssClass="vc-table" /></div>
</asp:Content>