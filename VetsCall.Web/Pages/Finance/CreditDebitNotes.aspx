<%@ Page Title="Credit & Debit Notes" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true"
    CodeBehind="CreditDebitNotes.aspx.cs" Inherits="VetsCall.Web.Pages.Finance.CreditDebitNotes" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="vc-card"><h2>Credit &amp; Debit Notes Ledger</h2>
    <asp:GridView ID="gvNotes" runat="server" AutoGenerateColumns="true" CssClass="vc-table" /></div>
</asp:Content>