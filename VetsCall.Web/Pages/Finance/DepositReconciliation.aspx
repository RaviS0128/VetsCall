<%@ Page Title="Deposit Reconciliation" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="DepositReconciliation.aspx.cs" Inherits="VetsCall.Web.Pages.Finance.DepositReconciliation" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card"><h2>Daily Shift Deposit Reconciliation</h2>
    <asp:GridView ID="gvShift" runat="server" AutoGenerateColumns="true" CssClass="vc-table" /></div>
</asp:Content>